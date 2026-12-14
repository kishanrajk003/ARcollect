pageextension 50188 "ARC Posted Sales Invoice" extends "Posted Sales Invoice"
{
    actions
    {
        addlast(Processing)
        {
            group(ARCollectActions)
            {
                Caption = 'ARCollect';
                Image = Reminder;

                action(ARCSendReminder)
                {
                    ApplicationArea = All;
                    Caption = 'Send Reminder Now';
                    Image = SendMail;
                    Enabled = ARCIsOpenInvoice;
                    ToolTip = 'Sends any reminders that are due for this invoice.';

                    trigger OnAction()
                    var
                        InvoiceActions: Codeunit "ARC Invoice Actions";
                    begin
                        InvoiceActions.SendReminder(ARCLedgerEntryNo);
                    end;
                }
                action(ARCAddPromise)
                {
                    ApplicationArea = All;
                    Caption = 'Add Promise to Pay';
                    Image = Calendar;
                    Enabled = ARCIsOpenInvoice;
                    ToolTip = 'Record a payment promise. Reminders pause until the promised date.';

                    trigger OnAction()
                    var
                        InvoiceActions: Codeunit "ARC Invoice Actions";
                    begin
                        InvoiceActions.AddFollowUp(ARCLedgerEntryNo, Enum::"ARC Follow-up Type"::Promise);
                    end;
                }
                action(ARCLogDispute)
                {
                    ApplicationArea = All;
                    Caption = 'Log Dispute';
                    Image = Warning;
                    Enabled = ARCIsOpenInvoice;
                    ToolTip = 'Record a dispute. Reminders stop until you release the hold.';

                    trigger OnAction()
                    var
                        InvoiceActions: Codeunit "ARC Invoice Actions";
                    begin
                        InvoiceActions.AddFollowUp(ARCLedgerEntryNo, Enum::"ARC Follow-up Type"::Dispute);
                    end;
                }
                action(ARCScheduleCallback)
                {
                    ApplicationArea = All;
                    Caption = 'Schedule Callback';
                    Image = Reminder;
                    Enabled = ARCIsOpenInvoice;
                    ToolTip = 'Record a callback request and set the next action date.';

                    trigger OnAction()
                    var
                        InvoiceActions: Codeunit "ARC Invoice Actions";
                    begin
                        InvoiceActions.AddFollowUp(ARCLedgerEntryNo, Enum::"ARC Follow-up Type"::Callback);
                    end;
                }
                action(ARCAddNote)
                {
                    ApplicationArea = All;
                    Caption = 'Add Note';
                    Image = Note;
                    Enabled = ARCIsOpenInvoice;
                    ToolTip = 'Add a note to the follow-up log without changing anything else.';

                    trigger OnAction()
                    var
                        InvoiceActions: Codeunit "ARC Invoice Actions";
                    begin
                        InvoiceActions.AddFollowUp(ARCLedgerEntryNo, Enum::"ARC Follow-up Type"::Note);
                    end;
                }
                action(ARCReleaseHold)
                {
                    ApplicationArea = All;
                    Caption = 'Release Hold';
                    Image = ReleaseDoc;
                    Enabled = ARCIsOpenInvoice;
                    ToolTip = 'Clear the hold on this invoice so reminders resume.';

                    trigger OnAction()
                    var
                        InvoiceActions: Codeunit "ARC Invoice Actions";
                    begin
                        InvoiceActions.ReleaseHold(ARCLedgerEntryNo);
                    end;
                }
                action(ARCReminderHistory)
                {
                    ApplicationArea = All;
                    Caption = 'Reminder History';
                    Image = History;
                    Enabled = ARCHasLedgerEntry;
                    ToolTip = 'See the reminders sent, skipped or failed for this invoice.';

                    trigger OnAction()
                    var
                        InvoiceActions: Codeunit "ARC Invoice Actions";
                    begin
                        InvoiceActions.ShowReminderHistory(ARCLedgerEntryNo);
                    end;
                }
                action(ARCFollowUpHistory)
                {
                    ApplicationArea = All;
                    Caption = 'Follow-up History';
                    Image = Log;
                    Enabled = ARCHasLedgerEntry;
                    ToolTip = 'See everything logged for this invoice.';

                    trigger OnAction()
                    var
                        InvoiceActions: Codeunit "ARC Invoice Actions";
                    begin
                        InvoiceActions.ShowFollowUpLog(ARCLedgerEntryNo);
                    end;
                }
                action(ARCOpenQueue)
                {
                    ApplicationArea = All;
                    Caption = 'Open in Collections Queue';
                    Image = ShowList;
                    Enabled = ARCIsOpenInvoice;
                    ToolTip = 'Open this invoice in the collections queue.';

                    trigger OnAction()
                    var
                        InvoiceActions: Codeunit "ARC Invoice Actions";
                    begin
                        InvoiceActions.ShowQueueEntry(ARCLedgerEntryNo);
                    end;
                }
            }
        }
    }

    var
        ARCLedgerEntryNo: Integer;
        ARCHasLedgerEntry: Boolean;
        ARCIsOpenInvoice: Boolean;

    trigger OnAfterGetCurrRecord()
    var
        CustLedgerEntry: Record "Cust. Ledger Entry";
    begin
        ARCLedgerEntryNo := 0;
        ARCIsOpenInvoice := false;

        CustLedgerEntry.SetRange("Document Type", CustLedgerEntry."Document Type"::Invoice);
        CustLedgerEntry.SetRange("Document No.", Rec."No.");
        CustLedgerEntry.SetRange("Customer No.", Rec."Bill-to Customer No.");
        if CustLedgerEntry.FindFirst() then begin
            ARCLedgerEntryNo := CustLedgerEntry."Entry No.";
            ARCIsOpenInvoice := CustLedgerEntry.Open;
        end;

        ARCHasLedgerEntry := ARCLedgerEntryNo <> 0;
    end;
}