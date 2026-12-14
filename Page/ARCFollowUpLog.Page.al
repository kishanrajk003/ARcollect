page 50171 "ARC Follow-up Log"
{
    Caption = 'Follow-up History';
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = "ARC Follow-up Log";
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;
    SourceTableView = sorting("Entry No.") order(descending);

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("Logged At"; Rec."Logged At") { ToolTip = 'When this was logged.'; }
                field("Document No."; Rec."Document No.") { ToolTip = 'The invoice number.'; }
                field("Customer No."; Rec."Customer No.") { ToolTip = 'The customer.'; }
                field("Follow-up Type"; Rec."Follow-up Type") { ToolTip = 'The kind of follow-up.'; }
                field(Channel; Rec.Channel) { ToolTip = 'The channel used.'; }
                field(Result; Rec.Result) { ToolTip = 'The result.'; }
                field(Notes; Rec.Notes) { ToolTip = 'Extra detail.'; }
                field("User ID"; Rec."User ID") { ToolTip = 'Who or what created the entry.'; }
            }
        }
    }
}