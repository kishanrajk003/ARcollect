page 50172 "ARC Contact Preferences"
{
    Caption = 'Contact Preferences';
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = "ARC Contact Preference";

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("Customer No."; Rec."Customer No.") { ToolTip = 'The customer.'; }
                field("Billing Email"; Rec."Billing Email") { ToolTip = 'Used instead of the customer email if filled in.'; }
                field("Email Opt-Out"; Rec."Email Opt-Out") { ToolTip = 'Stops email reminders for this customer.'; }
                field("SMS Opt-Out"; Rec."SMS Opt-Out") { ToolTip = 'Stops SMS reminders for this customer.'; }
                field("WhatsApp Opt-Out"; Rec."WhatsApp Opt-Out") { ToolTip = 'Stops WhatsApp reminders for this customer.'; }
                field("Mobile Phone No."; Rec."Mobile Phone No.") { ToolTip = 'Used instead of the customer mobile number if filled in.'; }
                field("Do Not Contact"; Rec."Do Not Contact") { ToolTip = 'Stops all reminders for this customer.'; }
                field(Notes; Rec.Notes) { ToolTip = 'Any notes.'; }
            }
        }
    }
}