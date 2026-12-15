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
    actions
    {
        area(Processing)
        {

            action(DownloadWord)
            {
                Caption = 'Download Last 30 as Word';
                Image = Word;
                ToolTip = 'Download the 30 most recent follow-up entries as a Word document.';

                trigger OnAction()
                var
                    AllEntries: Record "ARC Follow-up Log";
                    FollowUpReport: Report "ARC Follow-up Log Report";
                    TempBlob: Codeunit "Temp Blob";
                    OutStr: OutStream;
                    InStr: InStream;
                    FileName: Text;
                begin
                    // TEMPORARY CHECK: remove these two lines once the problem is solved
                    AllEntries.Reset();
                    Message('New code is running. Total entries in table: %1. Page filters: [%2]', AllEntries.Count(), Rec.GetFilters());

                    FollowUpReport.SetMaxEntries(30);

                    TempBlob.CreateOutStream(OutStr);
                    FollowUpReport.SaveAs('', ReportFormat::Word, OutStr);

                    TempBlob.CreateInStream(InStr);
                    FileName := 'FollowUpHistory.docx';
                    DownloadFromStream(InStr, 'Download follow-up history', '', '', FileName);
                end;
            }
        }
        area(Promoted)
        {
            actionref(DownloadWord_Promoted; DownloadWord)
            {
            }
        }
    }
}