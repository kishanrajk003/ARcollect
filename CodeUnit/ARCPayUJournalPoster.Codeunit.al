codeunit 50201 "ARC PayU Journal Poster"
{
    // Stages Ready PayU events as Cash Receipt Journal lines. Finance reviews and posts the journal.
    // Run with Codeunit.Run for one event, so an error is caught and the event goes to Needs Review.
    TableNo = "ARC PayU Event";

    trigger OnRun()
    begin
        StageOne(Rec);
    end;

    // Returns how many events were staged. Events that fail move to Needs Review with the reason.
    procedure StageEvents(var PayUEvent: Record "ARC PayU Event"): Integer
    var
        Work: Record "ARC PayU Event";
        EntryNos: List of [Integer];
        EntryNo: Integer;
        Staged: Integer;
    begin
        CheckSetup();

        PayUEvent.SetRange(Status, PayUEvent.Status::Ready);
        if PayUEvent.FindSet() then
            repeat
                EntryNos.Add(PayUEvent."Entry No.");
            until PayUEvent.Next() = 0;

        foreach EntryNo in EntryNos do begin
            Work.Get(EntryNo);
            Commit();
            if Codeunit.Run(Codeunit::"ARC PayU Journal Poster", Work) then
                Staged += 1
            else
                MarkNeedsReview(EntryNo, GetLastErrorText());
        end;

        exit(Staged);
    end;

    // Posted if the receipt now exists in the ledger. Back to Ready if the journal line was deleted.
    procedure RefreshStatuses()
    var
        PayUEvent: Record "ARC PayU Event";
        GenJnlLine: Record "Gen. Journal Line";
        CustLedgerEntry: Record "Cust. Ledger Entry";
        EntryNos: List of [Integer];
        EntryNo: Integer;
        LineStillThere: Boolean;
    begin
        PayUEvent.SetRange(Status, PayUEvent.Status::"In Journal");
        if PayUEvent.FindSet() then
            repeat
                EntryNos.Add(PayUEvent."Entry No.");
            until PayUEvent.Next() = 0;

        foreach EntryNo in EntryNos do begin
            PayUEvent.Get(EntryNo);

            LineStillThere := GenJnlLine.Get(PayUEvent."Journal Template Name", PayUEvent."Journal Batch Name", PayUEvent."Journal Line No.");
            if LineStillThere then
                LineStillThere := GenJnlLine."Document No." = PayUEvent."Journal Document No.";

            if not LineStillThere then begin
                CustLedgerEntry.Reset();
                CustLedgerEntry.SetRange("Document Type", CustLedgerEntry."Document Type"::Payment);
                CustLedgerEntry.SetRange("Document No.", PayUEvent."Journal Document No.");
                CustLedgerEntry.SetRange("External Document No.", CopyStr(PayUEvent."Provider Transaction ID", 1, MaxStrLen(CustLedgerEntry."External Document No.")));

                if not CustLedgerEntry.IsEmpty() then
                    PayUEvent.Status := PayUEvent.Status::Posted
                else begin
                    PayUEvent.Status := PayUEvent.Status::Ready;
                    PayUEvent."Review Reason" := 'The journal line was removed before posting. You can send this event to the journal again.';
                    PayUEvent."Journal Template Name" := '';
                    PayUEvent."Journal Batch Name" := '';
                    PayUEvent."Journal Line No." := 0;
                    PayUEvent."Journal Document No." := '';
                end;
                PayUEvent.Modify();
            end;
        end;
    end;

    local procedure StageOne(var PayUEvent: Record "ARC PayU Event")
    var
        ARCSetup: Record "ARC Setup";
        CustLedgerEntry: Record "Cust. Ledger Entry";
        OtherEvent: Record "ARC PayU Event";
        GenJnlBatch: Record "Gen. Journal Batch";
        GenJnlLine: Record "Gen. Journal Line";
        Remaining: Decimal;
        AlreadyStaged: Decimal;
        LineNo: Integer;
        DocumentNo: Code[20];
        PostingDate: Date;
    begin
        if PayUEvent.Status <> PayUEvent.Status::Ready then
            Error('Only events that are ready to post can be sent to the journal.');

        ARCSetup.Get();

        // Re-read the invoice. The balance may have changed since the event was checked.
        if not CustLedgerEntry.Get(PayUEvent."Cust. Ledger Entry No.") then
            Error('Customer ledger entry %1 could not be found.', PayUEvent."Cust. Ledger Entry No.");
        if (CustLedgerEntry."Document Type" <> CustLedgerEntry."Document Type"::Invoice) or not CustLedgerEntry.Open then
            Error('Invoice %1 is no longer open.', CustLedgerEntry."Document No.");
        CustLedgerEntry.CalcFields("Remaining Amt. (LCY)");
        Remaining := CustLedgerEntry."Remaining Amt. (LCY)";

        // Other events for the same invoice that are already waiting in the journal.
        OtherEvent.SetRange("Cust. Ledger Entry No.", PayUEvent."Cust. Ledger Entry No.");
        OtherEvent.SetRange(Status, OtherEvent.Status::"In Journal");
        OtherEvent.SetFilter("Entry No.", '<>%1', PayUEvent."Entry No.");
        OtherEvent.CalcSums(Amount);
        AlreadyStaged := OtherEvent.Amount;

        if PayUEvent.Amount > Remaining - AlreadyStaged + 0.005 then
            Error('Amount %1 is more than the balance left on invoice %2 (%3 outstanding, %4 already waiting in the journal).',
                Format(PayUEvent.Amount, 0, '<Precision,2:2><Standard Format,0>'), CustLedgerEntry."Document No.",
                Format(Remaining, 0, '<Precision,2:2><Standard Format,0>'), Format(AlreadyStaged, 0, '<Precision,2:2><Standard Format,0>'));

        GenJnlBatch.Get(ARCSetup."Cash Receipt Template", ARCSetup."Cash Receipt Batch");

        // A payment cannot be dated before the invoice it is applied to.
        PostingDate := Today();
        if CustLedgerEntry."Posting Date" > PostingDate then
            PostingDate := CustLedgerEntry."Posting Date";

        GenJnlLine.SetRange("Journal Template Name", ARCSetup."Cash Receipt Template");
        GenJnlLine.SetRange("Journal Batch Name", ARCSetup."Cash Receipt Batch");
        if GenJnlLine.FindLast() then
            LineNo := GenJnlLine."Line No." + 10000
        else
            LineNo := 10000;
        GenJnlLine.Reset();

        DocumentNo := GetDocumentNo(GenJnlBatch, PayUEvent, PostingDate);

        GenJnlLine.Init();
        GenJnlLine."Journal Template Name" := ARCSetup."Cash Receipt Template";
        GenJnlLine."Journal Batch Name" := ARCSetup."Cash Receipt Batch";
        GenJnlLine."Line No." := LineNo;
        GenJnlLine.Insert(true);

        GenJnlLine.Validate("Posting Date", PostingDate);
        GenJnlLine.Validate("Document Type", GenJnlLine."Document Type"::Payment);
        GenJnlLine."Document No." := DocumentNo;
        GenJnlLine."External Document No." := CopyStr(PayUEvent."Provider Transaction ID", 1, MaxStrLen(GenJnlLine."External Document No."));
        GenJnlLine.Validate("Account Type", GenJnlLine."Account Type"::Customer);
        GenJnlLine.Validate("Account No.", CustLedgerEntry."Customer No.");
        GenJnlLine.Validate(Amount, -PayUEvent.Amount);
        GenJnlLine.Validate("Bal. Account Type", GenJnlLine."Bal. Account Type"::"G/L Account");
        GenJnlLine.Validate("Bal. Account No.", ARCSetup."Clearing Account No.");
        GenJnlLine.Validate("Applies-to Doc. Type", GenJnlLine."Applies-to Doc. Type"::Invoice);
        GenJnlLine.Validate("Applies-to Doc. No.", CustLedgerEntry."Document No.");
        GenJnlLine.Description := CopyStr('PayU ' + PayUEvent."Merchant Reference", 1, MaxStrLen(GenJnlLine.Description));
        GenJnlLine.Modify(true);

        PayUEvent."Journal Template Name" := GenJnlLine."Journal Template Name";
        PayUEvent."Journal Batch Name" := GenJnlLine."Journal Batch Name";
        PayUEvent."Journal Line No." := GenJnlLine."Line No.";
        PayUEvent."Journal Document No." := DocumentNo;
        PayUEvent."Review Reason" := '';
        PayUEvent.Status := PayUEvent.Status::"In Journal";
        PayUEvent.Modify();
    end;

    local procedure GetDocumentNo(GenJnlBatch: Record "Gen. Journal Batch"; PayUEvent: Record "ARC PayU Event"; PostingDate: Date): Code[20]
    var
        NoSeries: Codeunit "No. Series";
    begin
        if GenJnlBatch."No. Series" <> '' then
            exit(NoSeries.GetNextNo(GenJnlBatch."No. Series", PostingDate));

        exit(CopyStr('PAYU' + Format(PayUEvent."Entry No.", 0, 9), 1, 20));
    end;

    local procedure CheckSetup()
    var
        ARCSetup: Record "ARC Setup";
    begin
        if not ARCSetup.Get() then
            Error('ARCollect Setup is missing.');
        if ARCSetup."Clearing Account No." = '' then
            Error('Select the PayU Clearing Account in ARCollect Setup first.');
        if ARCSetup."Cash Receipt Template" = '' then
            Error('Select the Cash Receipt Journal Template in ARCollect Setup first.');
        if ARCSetup."Cash Receipt Batch" = '' then
            Error('Select the Cash Receipt Journal Batch in ARCollect Setup first.');
    end;

    local procedure MarkNeedsReview(EntryNo: Integer; Reason: Text)
    var
        PayUEvent: Record "ARC PayU Event";
    begin
        if not PayUEvent.Get(EntryNo) then
            exit;
        PayUEvent.Status := PayUEvent.Status::"Needs Review";
        PayUEvent."Review Reason" := CopyStr('Could not create the journal line: ' + Reason, 1, MaxStrLen(PayUEvent."Review Reason"));
        PayUEvent.Modify();
    end;
}