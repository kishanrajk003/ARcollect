page 50170 "ARC Reminder Dispatches"
{
    Caption = 'Reminder Dispatches';
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = "ARC Reminder Dispatch";
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("Document No."; Rec."Document No.") { ToolTip = 'The invoice number.'; }
                field("Customer No."; Rec."Customer No.") { ToolTip = 'The customer.'; }
                field("Step No."; Rec."Step No.") { ToolTip = '1 = before due, 2 = on due date, 3 = after due.'; }
                field(Channel; Rec.Channel) { ToolTip = 'The channel used.'; }
                field(Status; Rec.Status) { ToolTip = 'Pending, Sent, Failed or Skipped.'; }

                field("Exception Type"; Rec."Exception Type") { ToolTip = 'Why this reminder needs finance attention, if it does.'; }
                field(Reviewed; Rec.Reviewed) { ToolTip = 'Whether finance has reviewed the exception.'; }
                field("Attempt Count"; Rec."Attempt Count") { ToolTip = 'How many send attempts were made.'; }
                field(Recipient; Rec.Recipient) { ToolTip = 'The address the email went to.'; }

                field("Provider Message ID"; Rec."Provider Message ID") { ToolTip = 'The message ID from the provider. SIMULATED means nothing was really sent.'; }
                field("Last Attempt At"; Rec."Last Attempt At") { ToolTip = 'When the last attempt was made.'; }
                field("Sent At"; Rec."Sent At") { ToolTip = 'When the email was sent.'; }
                field("Skip Reason"; Rec."Skip Reason") { ToolTip = 'Why the reminder was not sent.'; }
                field("Last Error"; Rec."Last Error") { ToolTip = 'The last error, if sending failed.'; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ResetForResend)
            {
                Caption = 'Reset for Resend';
                Image = Delete;
                ToolTip = 'Deletes the selected reminder rows so the reminders can be sent again. Use for testing.';

                trigger OnAction()
                var
                    Dispatch: Record "ARC Reminder Dispatch";
                begin
                    CurrPage.SetSelectionFilter(Dispatch);
                    if Dispatch.IsEmpty() then
                        exit;

                    if not Confirm('Delete %1 selected row(s)? These reminders can then be sent again.', false, Dispatch.Count()) then
                        exit;

                    Dispatch.DeleteAll();
                    CurrPage.Update(false);
                end;
            }
        }
        area(Promoted)
        {
            actionref(ResetForResend_Promoted; ResetForResend)
            {
            }
        }
    }
}