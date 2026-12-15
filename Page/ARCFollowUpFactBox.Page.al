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
    actions
    {
        area(Processing)
        {
            action(DownloadWordTable)
            {
                ApplicationArea = All;
                Caption = 'Download Last 30 as Word';
                Image = Word;
                ToolTip = 'Download the 30 most recent follow-up entries as a Word document.';

                trigger OnAction()
                var
                    FollowUpLog: Record "ARC Follow-up Log";
                    TypeHelper: Codeunit "Type Helper";
                    TempBlob: Codeunit "Temp Blob";
                    Html: TextBuilder;
                    OutStr: OutStream;
                    InStr: InStream;
                    FileName: Text;
                    Counter: Integer;
                    MaxEntries: Integer;
                begin
                    MaxEntries := 30;

                    // Uncomment to limit the download to the entries shown in this FactBox
                    // FollowUpLog.CopyFilters(Rec);

                    Html.AppendLine('<html xmlns:o="urn:schemas-microsoft-com:office:office" xmlns:w="urn:schemas-microsoft-com:office:word" xmlns="http://www.w3.org/TR/REC-html40">');
                    Html.AppendLine('<head><meta charset="utf-8"><title>Follow-up History</title>');
                    Html.AppendLine('<style>body{font-family:Calibri,Arial;font-size:10pt} table{border-collapse:collapse;width:100%} th,td{border:1px solid #BFBFBF;padding:3px 5px;text-align:left} th{background:#F2F2F2}</style></head><body>');
                    Html.AppendLine('<h2>Follow-up History</h2>');
                    Html.AppendLine('<p>' + TypeHelper.HtmlEncode(CompanyName()) + ' - ' + Format(Today(), 0, 4) + '</p>');
                    Html.AppendLine('<table><tr><th>Logged At</th><th>Document No.</th><th>Customer No.</th><th>Type</th><th>Channel</th><th>Result</th><th>Notes</th><th>User ID</th></tr>');

                    FollowUpLog.SetCurrentKey("Entry No.");
                    FollowUpLog.Ascending(false);
                    if FollowUpLog.FindSet() then
                        repeat
                            Html.AppendLine('<tr>' +
                                '<td>' + TypeHelper.HtmlEncode(Format(FollowUpLog."Logged At")) + '</td>' +
                                '<td>' + TypeHelper.HtmlEncode(FollowUpLog."Document No.") + '</td>' +
                                '<td>' + TypeHelper.HtmlEncode(FollowUpLog."Customer No.") + '</td>' +
                                '<td>' + TypeHelper.HtmlEncode(Format(FollowUpLog."Follow-up Type")) + '</td>' +
                                '<td>' + TypeHelper.HtmlEncode(Format(FollowUpLog.Channel)) + '</td>' +
                                '<td>' + TypeHelper.HtmlEncode(Format(FollowUpLog.Result)) + '</td>' +
                                '<td>' + TypeHelper.HtmlEncode(FollowUpLog.Notes) + '</td>' +
                                '<td>' + TypeHelper.HtmlEncode(FollowUpLog."User ID") + '</td>' +
                                '</tr>');
                            Counter += 1;
                        until (FollowUpLog.Next() = 0) or (Counter >= MaxEntries);

                    Html.AppendLine('</table></body></html>');

                    TempBlob.CreateOutStream(OutStr, TextEncoding::UTF8);
                    OutStr.WriteText(Html.ToText());
                    TempBlob.CreateInStream(InStr, TextEncoding::UTF8);
                    FileName := 'FollowUpHistory.doc';
                    DownloadFromStream(InStr, 'Download follow-up history', '', '', FileName);
                end;
            }
        }
    }
}
