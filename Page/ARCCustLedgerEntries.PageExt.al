pageextension 50186 "ARC Cust. Ledger Entries" extends "Customer Ledger Entries"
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
                        InvoiceActions.SendReminder(Rec."Entry No.");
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
                        InvoiceActions.AddFollowUp(Rec."Entry No.", Enum::"ARC Follow-up Type"::Promise);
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
                        InvoiceActions.AddFollowUp(Rec."Entry No.", Enum::"ARC Follow-up Type"::Dispute);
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
                        InvoiceActions.AddFollowUp(Rec."Entry No.", Enum::"ARC Follow-up Type"::Callback);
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
                        InvoiceActions.AddFollowUp(Rec."Entry No.", Enum::"ARC Follow-up Type"::Note);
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
                        InvoiceActions.ReleaseHold(Rec."Entry No.");
                    end;
                }
                action(ARCReminderHistory)
                {
                    ApplicationArea = All;
                    Caption = 'Reminder History';
                    Image = History;
                    ToolTip = 'See the reminders sent, skipped or failed for this invoice.';

                    trigger OnAction()
                    var
                        InvoiceActions: Codeunit "ARC Invoice Actions";
                    begin
                        InvoiceActions.ShowReminderHistory(Rec."Entry No.");
                    end;
                }
                action(ARCFollowUpLog)
                {
                    ApplicationArea = All;
                    Caption = 'Follow-up History';
                    Image = Log;
                    ToolTip = 'See everything logged for this invoice.';

                    trigger OnAction()
                    var
                        InvoiceActions: Codeunit "ARC Invoice Actions";
                    begin
                        InvoiceActions.ShowFollowUpLog(Rec."Entry No.");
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
                        InvoiceActions.ShowQueueEntry(Rec."Entry No.");
                    end;
                }
            }
        }
    }

    var
        ARCIsOpenInvoice: Boolean;

    trigger OnAfterGetCurrRecord()
    begin
        ARCIsOpenInvoice := (Rec."Document Type" = Rec."Document Type"::Invoice) and Rec.Open;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        ARCIsOpenInvoice := false;
    end;
}