page 50175 "ARC Reminder Exceptions"
{
    Caption = 'Reminder Exceptions';
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = "ARC Reminder Dispatch";
    SourceTableView = where("Exception Type" = filter(<> None), Reviewed = const(false));
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("Exception Type"; Rec."Exception Type") { ToolTip = 'Why this reminder needs attention.'; }
                field("Document No."; Rec."Document No.") { ToolTip = 'The invoice number.'; }
                field("Customer No."; Rec."Customer No.") { ToolTip = 'The customer.'; }
                field("Customer Name"; Rec."Customer Name") { ToolTip = 'The customer name.'; }
                field(Channel; Rec.Channel) { ToolTip = 'The channel used.'; }
                field(Status; Rec.Status) { ToolTip = 'Failed or Skipped.'; }
                field("Attempt Count"; Rec."Attempt Count") { ToolTip = 'How many send attempts were made.'; }
                field("Last Attempt At"; Rec."Last Attempt At") { ToolTip = 'When the last attempt was made.'; }
                field("Skip Reason"; Rec."Skip Reason") { ToolTip = 'Why the reminder was skipped.'; }
                field("Last Error"; Rec."Last Error") { ToolTip = 'The reason the send failed.'; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(MarkReviewed)
            {
                Caption = 'Mark Reviewed';
                Image = Approve;
                ToolTip = 'Removes the selected items from this list. They come back if the problem changes.';

                trigger OnAction()
                var
                    Dispatch: Record "ARC Reminder Dispatch";
                    ExceptionMgt: Codeunit "ARC Exception Management";
                begin
                    CurrPage.SetSelectionFilter(Dispatch);
                    ExceptionMgt.MarkReviewed(Dispatch);
                    CurrPage.Update(false);
                end;
            }
            action(RetrySend)
            {
                Caption = 'Retry Send';
                Image = Refresh;
                ToolTip = 'Resets the attempts so the reminder is tried again on the next reminder run.';

                trigger OnAction()
                var
                    Dispatch: Record "ARC Reminder Dispatch";
                    ExceptionMgt: Codeunit "ARC Exception Management";
                begin
                    CurrPage.SetSelectionFilter(Dispatch);
                    ExceptionMgt.ResetForRetry(Dispatch);
                    CurrPage.Update(false);
                end;
            }
            action(CustomerCard)
            {
                Caption = 'Customer Card';
                Image = Customer;
                RunObject = page "Customer Card";
                RunPageLink = "No." = field("Customer No.");
                ToolTip = 'Open the customer card to fix the email address.';
            }
            action(ContactPreferences)
            {
                Caption = 'Contact Preferences';
                Image = ContactPerson;
                RunObject = page "ARC Contact Preferences";
                RunPageLink = "Customer No." = field("Customer No.");
                ToolTip = 'Open the contact preferences for this customer.';
            }
        }
        area(Promoted)
        {
            actionref(MarkReviewed_Promoted; MarkReviewed)
            {
            }
            actionref(RetrySend_Promoted; RetrySend)
            {
            }
        }
    }
}