page 50187 "ARC Follow-up FactBox"
{
    Caption = 'Follow-up History';
    PageType = ListPart;
    SourceTable = "ARC Follow-up Log";
    SourceTableView = sorting("Entry No.") order(descending);
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("Logged At"; Rec."Logged At")
                {
                    ApplicationArea = All;
                    ToolTip = 'When this was logged.';
                }
                field("Follow-up Type"; Rec."Follow-up Type")
                {
                    ApplicationArea = All;
                    ToolTip = 'Reminder, Promise, Dispute, Callback or Note.';
                }
                field(Channel; Rec.Channel)
                {
                    ApplicationArea = All;
                    ToolTip = 'The channel used.';
                }
                field(Result; Rec.Result)
                {
                    ApplicationArea = All;
                    ToolTip = 'The result.';
                }
                field(Notes; Rec.Notes)
                {
                    ApplicationArea = All;
                    ToolTip = 'The note text or detail.';
                }
            }
        }
    }


}