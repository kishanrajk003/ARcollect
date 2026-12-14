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
                    FollowUpLog: Record "ARC Follow-up Log";
                    ReportLog: Record "ARC Follow-up Log";
                    TempBlob: Codeunit "Temp Blob";
                    RecRef: RecordRef;
                    OutStr: OutStream;
                    InStr: InStream;
                    FileName: Text;
                    FirstEntryNo: Integer;
                    MaxEntries: Integer;
                begin
                    MaxEntries := 30;

                    // No page filters are copied, so a selected or filtered record has no effect
                    FollowUpLog.Reset();
                    FollowUpLog.SetCurrentKey("Entry No.");
                    if not FollowUpLog.FindLast() then begin
                        Message('There are no follow-up entries to download.');
                        exit;
                    end;

                    // Step back to the 30th newest entry (stops at the first record if fewer exist)
                    FollowUpLog.Next(-(MaxEntries - 1));
                    FirstEntryNo := FollowUpLog."Entry No.";

                    // Only the last 30 entries go to the report
                    ReportLog.Reset();
                    ReportLog.SetFilter("Entry No.", '%1..', FirstEntryNo);
                    RecRef.GetTable(ReportLog);

                    TempBlob.CreateOutStream(OutStr);
                    Report.SaveAs(Report::"ARC Follow-up Log Report", '', ReportFormat::Word, OutStr, RecRef);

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