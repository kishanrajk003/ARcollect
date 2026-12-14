page 50184 "ARC Message Templates"
{
    Caption = 'Message Templates';
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Administration;
    SourceTable = "ARC Message Template";

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field(Channel; Rec.Channel) { ToolTip = 'SMS or WhatsApp.'; }
                field("Reminder Step"; Rec."Reminder Step") { ToolTip = '1 = before due, 2 = on due date, 3 = after due.'; }
                field(Status; Rec.Status) { ToolTip = 'Only Approved templates are sent.'; }
                field("Provider Template ID"; Rec."Provider Template ID") { ToolTip = 'The template ID given by your provider (for SMS in India, the registered template ID).'; }
                field("Blocked Reason"; Rec."Blocked Reason") { ToolTip = 'Why the template was blocked or rejected.'; }
                field(Body; Rec.Body) { ToolTip = 'Message text. Placeholders: {Customer} {Merchant} {Invoice} {Amount} {DueDate} {PaymentLink}.'; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CreateDefaults)
            {
                Caption = 'Create Default Templates';
                Image = NewDocument;
                ToolTip = 'Creates a Draft template for each channel and reminder step, if they do not exist yet.';

                trigger OnAction()
                var
                    TemplateMgt: Codeunit "ARC Template Management";
                begin
                    TemplateMgt.CreateDefaultTemplates();
                    CurrPage.Update(false);
                end;
            }
        }
        area(Promoted)
        {
            actionref(CreateDefaults_Promoted; CreateDefaults)
            {
            }
        }
    }
}