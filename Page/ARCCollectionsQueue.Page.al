page 50154 "ARC Collections Queue"
{
    Caption = 'Collections Queue';
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = "ARC Collection Entry";
    SourceTableView = where(Status = filter(<> Closed));
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("Customer No."; Rec."Customer No.")
                {
                    Editable = false;
                    ToolTip = 'The customer who owes the invoice.';
                }
                field("Customer Name"; Rec."Customer Name")
                {
                    ToolTip = 'The name of the customer.';
                }
                field("Document No."; Rec."Document No.")
                {
                    Editable = false;
                    ToolTip = 'The invoice number. Select it to open the posted sales invoice.';

                    trigger OnDrillDown()
                    begin
                        ShowPostedInvoice();
                    end;
                }
                field("Due Date"; Rec."Due Date")
                {
                    Editable = false;
                    ToolTip = 'When the invoice is due.';
                }
                field("Days Overdue"; Rec."Days Overdue")
                {
                    StyleExpr = OverdueStyle;
                    ToolTip = 'Number of days past the due date. Zero or less means not yet due.';
                }
                field("Ageing Bucket"; Rec."Ageing Bucket")
                {
                    ToolTip = 'Ageing bucket. You can filter the queue on this field.';
                }
                field("Remaining Amount (LCY)"; Rec."Remaining Amount (LCY)")
                {
                    ToolTip = 'The amount still unpaid, read live from the customer ledger.';
                }
                field("Collector ID"; Rec."Collector ID")
                {
                    ToolTip = 'The collector who owns this invoice.';
                }
                field("Last Contact Date"; Rec."Last Contact Date")
                {
                    ToolTip = 'When the customer was last contacted.';
                }
                field("Next Action"; Rec."Next Action")
                {
                    ToolTip = 'What needs to happen next.';
                }
                field("Next Action Date"; Rec."Next Action Date")
                {
                    ToolTip = 'When the next action is due.';
                }
                field("Hold Type"; Rec."Hold Type")
                {
                    ToolTip = 'Why reminders are paused for this invoice, if they are.';
                }
                field("Hold Until"; Rec."Hold Until")
                {
                    ToolTip = 'Date the hold ends.';
                }

                field("Payment Link URL"; Rec."Payment Link URL")
                {
                    ToolTip = 'Paste the PayU payment link for this invoice. It is added to the reminders.';
                }

                field("Merchant Reference"; Rec."Merchant Reference")
                {
                    ToolTip = 'The unique reference entered in PayU for this invoice. It is used to match the payment back to the invoice.';
                }
                field(Status; Rec.Status)
                {
                    ToolTip = 'Where this invoice is in the collection process.';
                }
            }
        }

        area(FactBoxes)
        {
            part(FollowUpHistory; "ARC Follow-up FactBox")
            {
                ApplicationArea = All;
                Caption = 'Follow-up History';
                SubPageLink = "Collection Entry No." = field("Entry No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshQueue)
            {
                Caption = 'Refresh Queue';
                Image = Refresh;
                ToolTip = 'Add newly opened invoices and close the ones that are fully paid.';

                trigger OnAction()
                var
                    QueueMgt: Codeunit "ARC Queue Management";
                begin
                    QueueMgt.RefreshQueue();
                    CurrPage.Update(false);
                end;
            }

            action(AgedBalances)
            {
                Caption = 'Aged Balances Report';
                Image = Report;
                ToolTip = 'Preview or print open and overdue balances by age.';
                RunObject = report "ARC Aged Balances";
            }

            action(MessageTemplates)
            {
                Caption = 'Message Templates';
                Image = Template;
                RunObject = page "ARC Message Templates";
                ToolTip = 'Manage the SMS and WhatsApp templates.';
            }
            action(OpenCustomer)
            {
                Caption = 'Customer Card';
                Image = Customer;
                RunObject = page "Customer Card";
                RunPageLink = "No." = field("Customer No.");
                ToolTip = 'Open the customer card.';
            }

            action(OpenPostedInvoice)
            {
                Caption = 'Open Posted Invoice';
                Image = Document;
                ToolTip = 'Open the posted sales invoice for the selected row.';

                trigger OnAction()
                begin
                    ShowPostedInvoice();
                end;
            }

            action(SendReminders)
            {
                Caption = 'Send Reminder';
                Image = SendMail;
                ToolTip = 'Shows a preview of the reminder for the selected invoice, then sends it when you choose OK. Only this invoice is affected.';

                trigger OnAction()
                var
                    PreviewPage: Page "ARC Reminder Preview";
                    ReminderMgt: Codeunit "ARC Reminder Management";
                    SentCount: Integer;
                begin
                    if Rec."Entry No." = 0 then
                        exit;

                    PreviewPage.Setup(Rec."Entry No.", true);
                    PreviewPage.RunModal();
                    if not PreviewPage.SendConfirmed() then
                        exit;

                    if not PreviewPage.AnyWillSend() then begin
                        Message('Nothing was sent for invoice %1. The preview shows the reason for each channel.', Rec."Document No.");
                        exit;
                    end;

                    SentCount := ReminderMgt.RunForEntry(Rec."Entry No.");
                    CurrPage.Update(false);
                    Message('%1 reminder(s) sent for invoice %2. Open Reminder History to see the details.', SentCount, Rec."Document No.");
                end;
            }
            action(PreviewReminder)
            {
                Caption = 'Preview Reminder';
                Image = View;
                ToolTip = 'Shows what would be sent for the selected invoice. Nothing is sent.';

                trigger OnAction()
                var
                    PreviewPage: Page "ARC Reminder Preview";
                begin
                    if Rec."Entry No." = 0 then
                        exit;

                    PreviewPage.Setup(Rec."Entry No.", false);
                    PreviewPage.RunModal();
                end;
            }
            action(ReminderHistory)
            {
                Caption = 'Reminder History';
                Image = History;
                RunObject = page "ARC Reminder Dispatches";
                RunPageLink = "Collection Entry No." = field("Entry No.");
                ToolTip = 'See the reminders for this invoice.';
            }
            action(FollowUpLog)
            {
                Caption = 'Follow-up Log';
                Image = Log;
                RunObject = page "ARC Follow-up Log";
                RunPageLink = "Collection Entry No." = field("Entry No.");
                ToolTip = 'See everything logged for this invoice.';
            }
            action(ContactPreferences)
            {
                Caption = 'Contact Preferences';
                Image = ContactPerson;
                RunObject = page "ARC Contact Preferences";
                RunPageLink = "Customer No." = field("Customer No.");
                ToolTip = 'Set opt-out and billing email for this customer.';
            }

            action(ReminderExceptions)
            {
                Caption = 'Reminder Exceptions';
                Image = ErrorLog;
                RunObject = page "ARC Reminder Exceptions";
                ToolTip = 'Failed, exhausted and invalid-contact reminders that need finance attention.';
            }

            action(AddPromise)
            {
                Caption = 'Add Promise to Pay';
                Image = Calendar;
                ToolTip = 'Record a payment promise. Reminders pause until the promised date.';

                trigger OnAction()
                var
                    FollowUpMgt: Codeunit "ARC Follow-up Management";
                begin
                    FollowUpMgt.AddFollowUp(Rec, Enum::"ARC Follow-up Type"::Promise);
                    CurrPage.Update(false);
                end;
            }
            action(LogDispute)
            {
                Caption = 'Log Dispute';
                Image = Warning;
                ToolTip = 'Record a dispute. Reminders stop until you release the hold.';

                trigger OnAction()
                var
                    FollowUpMgt: Codeunit "ARC Follow-up Management";
                begin
                    FollowUpMgt.AddFollowUp(Rec, Enum::"ARC Follow-up Type"::Dispute);
                    CurrPage.Update(false);
                end;
            }
            action(ScheduleCallback)
            {
                Caption = 'Schedule Callback';
                Image = Reminder;
                ToolTip = 'Record a callback request and set the next action date.';

                trigger OnAction()
                var
                    FollowUpMgt: Codeunit "ARC Follow-up Management";
                begin
                    FollowUpMgt.AddFollowUp(Rec, Enum::"ARC Follow-up Type"::Callback);
                    CurrPage.Update(false);
                end;
            }
            action(AddNote)
            {
                Caption = 'Add Note';
                Image = Note;
                ToolTip = 'Add a note to the follow-up log without changing anything else.';

                trigger OnAction()
                var
                    FollowUpMgt: Codeunit "ARC Follow-up Management";
                begin
                    FollowUpMgt.AddFollowUp(Rec, Enum::"ARC Follow-up Type"::Note);
                    CurrPage.Update(false);
                end;
            }
            action(ReleaseHold)
            {
                Caption = 'Release Hold';
                Image = ReleaseDoc;
                ToolTip = 'Clear the hold on this invoice so reminders resume.';

                trigger OnAction()
                var
                    FollowUpMgt: Codeunit "ARC Follow-up Management";
                begin
                    FollowUpMgt.ReleaseHold(Rec);
                    CurrPage.Update(false);
                end;
            }
        }
        area(Promoted)
        {
            actionref(RefreshQueue_Promoted; RefreshQueue)
            {
            }
            actionref(AgedBalances_Promoted; AgedBalances)
            {
            }
            actionref(OpenCustomer_Promoted; OpenCustomer)
            {
            }

            actionref(SendReminders_Promoted; SendReminders)
            {
            }
            actionref(ReminderHistory_Promoted; ReminderHistory)
            {
            }

            actionref(AddPromise_Promoted; AddPromise)
            {
            }
            actionref(LogDispute_Promoted; LogDispute)
            {
            }
            actionref(ScheduleCallback_Promoted; ScheduleCallback)
            {
            }
            actionref(ReleaseHold_Promoted; ReleaseHold)
            {
            }

            actionref(OpenPostedInvoice_Promoted; OpenPostedInvoice)
            {
            }

            actionref(PreviewReminder_Promoted; PreviewReminder)
            {
            }
        }
    }

    var
        OverdueStyle: Text;

    trigger OnOpenPage()
    var
        QueueMgt: Codeunit "ARC Queue Management";
        ExceptionMgt: Codeunit "ARC Exception Management";
    begin
        QueueMgt.RefreshQueue();
        ExceptionMgt.ShowNotificationIfAny();
    end;

    trigger OnAfterGetRecord()
    begin
        if Rec."Days Overdue" > 0 then
            OverdueStyle := 'Unfavorable'
        else
            OverdueStyle := 'Standard';
    end;

    local procedure GetAgeingBucket(Days: Integer; DueDate: Date): Text[20]
    begin
        if DueDate = 0D then
            exit('No due date');
        if Days <= 0 then
            exit('Not due');
        if Days <= 30 then
            exit('1-30 days');
        if Days <= 60 then
            exit('31-60 days');
        if Days <= 90 then
            exit('61-90 days');
        exit('Over 90 days');
    end;

    local procedure ShowPostedInvoice()
    var
        SalesInvoiceHeader: Record "Sales Invoice Header";
        CustLedgerEntry: Record "Cust. Ledger Entry";
    begin
        if Rec."Document No." = '' then
            exit;

        if SalesInvoiceHeader.Get(Rec."Document No.") then begin
            Page.Run(Page::"Posted Sales Invoice", SalesInvoiceHeader);
            exit;
        end;

        // The invoice was not posted from a sales invoice (for example, from a journal).
        // Show its customer ledger entry instead of failing.
        CustLedgerEntry.SetRange("Entry No.", Rec."Cust. Ledger Entry No.");
        if CustLedgerEntry.IsEmpty() then
            Error('Invoice %1 could not be found.', Rec."Document No.");

        Message('No posted sales invoice document exists for %1. It may have been posted from a journal. Opening its customer ledger entry instead.', Rec."Document No.");
        Page.Run(Page::"Customer Ledger Entries", CustLedgerEntry);
    end;
}