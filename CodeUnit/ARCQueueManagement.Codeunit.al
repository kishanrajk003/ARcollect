codeunit 50150 "ARC Queue Management"
{
    // Keeps the collections queue in step with open customer invoices.

    procedure RefreshQueue()
    begin
        AddNewInvoices();
        CloseSettledEntries();
        UpdateAgeing();
    end;

    // Finds the queue row for one invoice, or creates it. Reopens a closed row if the invoice is open again.
    procedure GetOrCreateEntry(CustLedgerEntryNo: Integer; var CollectionEntry: Record "ARC Collection Entry"): Boolean
    var
        CustLedgerEntry: Record "Cust. Ledger Entry";
        LastEntry: Record "ARC Collection Entry";
    begin
        if not CustLedgerEntry.Get(CustLedgerEntryNo) then
            exit(false);
        if CustLedgerEntry."Document Type" <> CustLedgerEntry."Document Type"::Invoice then
            exit(false);

        CollectionEntry.Reset();
        CollectionEntry.SetRange("Cust. Ledger Entry No.", CustLedgerEntryNo);
        if CollectionEntry.FindFirst() then begin
            CollectionEntry.Reset();
            if (CollectionEntry.Status = CollectionEntry.Status::Closed) and CustLedgerEntry.Open then
                ReopenEntry(CollectionEntry, CustLedgerEntry);
            exit(CustLedgerEntry.Open);
        end;

        if not CustLedgerEntry.Open then
            exit(false);

        CollectionEntry.Reset();
        LastEntry.Reset();
        CollectionEntry.Init();
        if LastEntry.FindLast() then
            CollectionEntry."Entry No." := LastEntry."Entry No." + 1
        else
            CollectionEntry."Entry No." := 1;
        CollectionEntry."Cust. Ledger Entry No." := CustLedgerEntry."Entry No.";
        CollectionEntry."Customer No." := CustLedgerEntry."Customer No.";
        CollectionEntry."Document No." := CustLedgerEntry."Document No.";
        CollectionEntry."Due Date" := CustLedgerEntry."Due Date";
        CollectionEntry.Status := CollectionEntry.Status::Open;
        CollectionEntry.UpdateAgeing();
        CollectionEntry.Insert(true);
        exit(true);
    end;

    local procedure AddNewInvoices()
    var
        CustLedgerEntry: Record "Cust. Ledger Entry";
        CollectionEntry: Record "ARC Collection Entry";
        NextEntryNo: Integer;
    begin
        CollectionEntry.Reset();
        if CollectionEntry.FindLast() then
            NextEntryNo := CollectionEntry."Entry No." + 1
        else
            NextEntryNo := 1;

        CustLedgerEntry.SetRange(Open, true);
        CustLedgerEntry.SetRange("Document Type", CustLedgerEntry."Document Type"::Invoice);
        if CustLedgerEntry.FindSet() then
            repeat
                CollectionEntry.Reset();
                CollectionEntry.SetRange("Cust. Ledger Entry No.", CustLedgerEntry."Entry No.");
                if CollectionEntry.FindFirst() then begin
                    // The invoice is open but its queue row was closed earlier,
                    // for example because the payment was later reversed or unapplied.
                    if CollectionEntry.Status = CollectionEntry.Status::Closed then
                        ReopenEntry(CollectionEntry, CustLedgerEntry);
                end else begin
                    CollectionEntry.Reset();
                    CollectionEntry.Init();
                    CollectionEntry."Entry No." := NextEntryNo;
                    CollectionEntry."Cust. Ledger Entry No." := CustLedgerEntry."Entry No.";
                    CollectionEntry."Customer No." := CustLedgerEntry."Customer No.";
                    CollectionEntry."Document No." := CustLedgerEntry."Document No.";
                    CollectionEntry."Due Date" := CustLedgerEntry."Due Date";
                    CollectionEntry.Status := CollectionEntry.Status::Open;
                    CollectionEntry.UpdateAgeing();
                    CollectionEntry.Insert(true);
                    NextEntryNo += 1;
                end;
            until CustLedgerEntry.Next() = 0;
    end;

    local procedure ReopenEntry(var CollectionEntry: Record "ARC Collection Entry"; CustLedgerEntry: Record "Cust. Ledger Entry")
    var
        FollowUpMgt: Codeunit "ARC Follow-up Management";
    begin
        CollectionEntry.Status := CollectionEntry.Status::Open;
        // Holds from before the payment no longer apply.
        CollectionEntry."Hold Type" := CollectionEntry."Hold Type"::None;
        CollectionEntry."Hold Until" := 0D;
        CollectionEntry."Due Date" := CustLedgerEntry."Due Date";
        CollectionEntry.UpdateAgeing();
        CollectionEntry.Modify();

        FollowUpMgt.LogSystemNote(CollectionEntry, 'Invoice reopened',
            'The invoice is open again, for example because a payment was reversed or unapplied. Earlier holds were cleared.');
    end;

    local procedure CloseSettledEntries()
    var
        CustLedgerEntry: Record "Cust. Ledger Entry";
        CollectionEntry: Record "ARC Collection Entry";
    begin
        CollectionEntry.SetFilter(Status, '<>%1', CollectionEntry.Status::Closed);
        if CollectionEntry.FindSet(true) then
            repeat
                if not CustLedgerEntry.Get(CollectionEntry."Cust. Ledger Entry No.") or not CustLedgerEntry.Open then begin
                    CollectionEntry.Status := CollectionEntry.Status::Closed;
                    CollectionEntry.Modify(true);
                end;
            until CollectionEntry.Next() = 0;
    end;

    // Recalculates days overdue and the ageing bucket. Runs on every refresh,
    // so the daily reminder job keeps it current too.
    local procedure UpdateAgeing()
    var
        CollectionEntry: Record "ARC Collection Entry";
        OldDays: Integer;
        OldBucket: Enum "ARC Ageing Bucket";
    begin
        CollectionEntry.SetFilter(Status, '<>%1', CollectionEntry.Status::Closed);
        if CollectionEntry.FindSet(true) then
            repeat
                OldDays := CollectionEntry."Days Overdue";
                OldBucket := CollectionEntry."Ageing Bucket";
                CollectionEntry.UpdateAgeing();
                if (CollectionEntry."Days Overdue" <> OldDays) or (CollectionEntry."Ageing Bucket" <> OldBucket) then
                    CollectionEntry.Modify();
            until CollectionEntry.Next() = 0;
    end;
}