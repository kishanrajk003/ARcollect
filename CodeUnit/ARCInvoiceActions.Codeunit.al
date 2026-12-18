codeunit 50185 "ARC Invoice Actions"
{
    // Shared logic behind the ARCollect actions on Posted Sales Invoices and Customer Ledger Entries.

    procedure SendReminder(CustLedgerEntryNo: Integer)
    var
        CollectionEntry: Record "ARC Collection Entry";
        ReminderMgt: Codeunit "ARC Reminder Management";
        PreviewPage: Page "ARC Reminder Preview";
        SentCount: Integer;
    begin
        if not GetEntry(CustLedgerEntryNo, CollectionEntry) then
            exit;

        PreviewPage.Setup(CollectionEntry."Entry No.", true);
        PreviewPage.RunModal();
        if not PreviewPage.SendConfirmed() then
            exit;

        if not PreviewPage.AnyWillSend() then begin
            Message('Nothing was sent for invoice %1. The preview shows the reason for each channel.', CollectionEntry."Document No.");
            exit;
        end;

        SentCount := ReminderMgt.RunForEntry(CollectionEntry."Entry No.");
        Message('%1 reminder(s) sent for invoice %2. Open Reminder History to see the details.', SentCount, CollectionEntry."Document No.");
    end;

    procedure AddFollowUp(CustLedgerEntryNo: Integer; FollowUpType: Enum "ARC Follow-up Type")
    var
        CollectionEntry: Record "ARC Collection Entry";
        FollowUpMgt: Codeunit "ARC Follow-up Management";
    begin
        if not GetEntry(CustLedgerEntryNo, CollectionEntry) then
            exit;

        FollowUpMgt.AddFollowUp(CollectionEntry, FollowUpType);
    end;

    procedure ReleaseHold(CustLedgerEntryNo: Integer)
    var
        CollectionEntry: Record "ARC Collection Entry";
        FollowUpMgt: Codeunit "ARC Follow-up Management";
    begin
        if not GetEntry(CustLedgerEntryNo, CollectionEntry) then
            exit;

        FollowUpMgt.ReleaseHold(CollectionEntry);
    end;

    procedure ShowReminderHistory(CustLedgerEntryNo: Integer)
    var
        Dispatch: Record "ARC Reminder Dispatch";
    begin
        if CustLedgerEntryNo = 0 then begin
            Message('This document has no customer ledger entry, so it has no reminder history.');
            exit;
        end;

        Dispatch.SetRange("Cust. Ledger Entry No.", CustLedgerEntryNo);
        Page.Run(Page::"ARC Reminder Dispatches", Dispatch);
    end;

    procedure ShowFollowUpLog(CustLedgerEntryNo: Integer)
    var
        FollowUpLog: Record "ARC Follow-up Log";
    begin
        if CustLedgerEntryNo = 0 then begin
            Message('This document has no customer ledger entry, so it has no follow-up history.');
            exit;
        end;

        FollowUpLog.SetRange("Cust. Ledger Entry No.", CustLedgerEntryNo);
        Page.Run(Page::"ARC Follow-up Log", FollowUpLog);
    end;

    procedure ShowQueueEntry(CustLedgerEntryNo: Integer)
    var
        CollectionEntry: Record "ARC Collection Entry";
    begin
        if not GetEntry(CustLedgerEntryNo, CollectionEntry) then
            exit;

        CollectionEntry.Reset();
        CollectionEntry.SetRange("Cust. Ledger Entry No.", CustLedgerEntryNo);
        Page.Run(Page::"ARC Collections Queue", CollectionEntry);
    end;

    local procedure GetEntry(CustLedgerEntryNo: Integer; var CollectionEntry: Record "ARC Collection Entry"): Boolean
    var
        QueueMgt: Codeunit "ARC Queue Management";
    begin
        if CustLedgerEntryNo = 0 then begin
            Message('This document has no customer ledger entry, so it cannot be followed up.');
            exit(false);
        end;

        if not QueueMgt.GetOrCreateEntry(CustLedgerEntryNo, CollectionEntry) then begin
            Message('Only open sales invoices can be followed up. This one is already paid, or it is not an invoice.');
            exit(false);
        end;
        Commit();
        exit(true);
    end;
}