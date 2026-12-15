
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
                field("Logged At"; Rec."Logged At")
                {
                    ToolTip = 'When this was logged.';
                }
                field("Document No."; Rec."Document No.")
                {
                    ToolTip = 'The invoice number.';
                }
                field("Customer No."; Rec."Customer No.")
                {
                    ToolTip = 'The customer.';
                }
                field("Follow-up Type"; Rec."Follow-up Type")
                {
                    ToolTip = 'The kind of follow-up.';
                }
                field(Channel; Rec.Channel)
                {
                    ToolTip = 'The channel used.';
                }
                field(Result; Rec.Result)
                {
                    ToolTip = 'The result.';
                }
                field(Notes; Rec.Notes)
                {
                    ToolTip = 'Extra detail.';
                }
                field("User ID"; Rec."User ID")
                {
                    ToolTip = 'Who or what created the entry.';
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(DownloadWord)
            {
                ApplicationArea = All;
                Caption = 'Download All Follow-ups as Word';
                Image = Word;
                ToolTip = 'Download all follow-up entries displayed in the list as a Word document.';

                trigger OnAction()
                var
                    FollowUpLog: Record "ARC Follow-up Log";
                    TempBlob: Codeunit "Temp Blob";
                    Html: TextBuilder;
                    OutStr: OutStream;
                    InStr: InStream;
                    FileName: Text;
                    Counter: Integer;
                begin
                    // Copy the current list filters.
                    FollowUpLog.CopyFilters(Rec);

                    // Sort by Entry No. in descending order.
                    FollowUpLog.SetCurrentKey("Entry No.");
                    FollowUpLog.Ascending(false);

                    Html.AppendLine('<html xmlns:o="urn:schemas-microsoft-com:office:office" xmlns:w="urn:schemas-microsoft-com:office:word" xmlns="http://www.w3.org/TR/REC-html40">');
                    Html.AppendLine('<head>');
                    Html.AppendLine('<meta charset="utf-8">');
                    Html.AppendLine('<title>Follow-up History</title>');

                    Html.AppendLine('<style>');
                    Html.AppendLine('body { font-family: Calibri, Arial; font-size: 10pt; }');
                    Html.AppendLine('h2 { color: #333333; }');
                    Html.AppendLine('table { border-collapse: collapse; width: 100%; }');
                    Html.AppendLine('th, td { border: 1px solid #BFBFBF; padding: 5px; text-align: left; }');
                    Html.AppendLine('th { background-color: #D9EAF7; font-weight: bold; }');
                    Html.AppendLine('</style>');

                    Html.AppendLine('</head><body>');

                    Html.AppendLine('<h2>Follow-up History</h2>');
                    Html.AppendLine(
                        '<p>' + Enc(CompanyName()) +
                        ' - ' + Enc(Format(Today(), 0, 4)) + '</p>');

                    Html.AppendLine('<table>');

                    Html.AppendLine(
                        '<tr>' +
                        '<th>Logged At</th>' +
                        '<th>Document No.</th>' +
                        '<th>Customer No.</th>' +
                        '<th>Follow-up Type</th>' +
                        '<th>Channel</th>' +
                        '<th>Result</th>' +
                        '<th>Notes</th>' +
                        '<th>User ID</th>' +
                        '</tr>');

                    // Retrieve and export all matching records.
                    if FollowUpLog.FindSet(false) then
                        repeat
                            Html.AppendLine(
                                '<tr>' +
                                '<td>' + Enc(Format(FollowUpLog."Logged At")) + '</td>' +
                                '<td>' + Enc(Format(FollowUpLog."Document No.")) + '</td>' +
                                '<td>' + Enc(Format(FollowUpLog."Customer No.")) + '</td>' +
                                '<td>' + Enc(Format(FollowUpLog."Follow-up Type")) + '</td>' +
                                '<td>' + Enc(Format(FollowUpLog.Channel)) + '</td>' +
                                '<td>' + Enc(Format(FollowUpLog.Result)) + '</td>' +
                                '<td>' + Enc(Format(FollowUpLog.Notes)) + '</td>' +
                                '<td>' + Enc(Format(FollowUpLog."User ID")) + '</td>' +
                                '</tr>');

                            Counter += 1;
                        until FollowUpLog.Next() = 0;

                    if Counter = 0 then
                        Html.AppendLine(
                            '<tr><td colspan="8">No follow-up entries found.</td></tr>');

                    Html.AppendLine('</table>');

                    Html.AppendLine(
                        '<p><b>Total Follow-up Entries: ' +
                        Format(Counter) + '</b></p>');

                    Html.AppendLine('</body></html>');

                    // Create Word-compatible HTML document.
                    TempBlob.CreateOutStream(OutStr, TextEncoding::UTF8);
                    OutStr.WriteText(Html.ToText());

                    TempBlob.CreateInStream(InStr, TextEncoding::UTF8);

                    FileName := 'FollowUpHistory.doc';

                    DownloadFromStream(
                        InStr,
                        'Download Follow-up History',
                        '',
                        '',
                        FileName);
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

    // HTML encoding procedure.
    // This must be outside the actions and layout sections.
    local procedure Enc(Value: Text): Text
    begin
        Value := Value.Replace('&', '&amp;');
        Value := Value.Replace('<', '&lt;');
        Value := Value.Replace('>', '&gt;');
        Value := Value.Replace('"', '&quot;');
        Value := Value.Replace('''', '&#39;');

        exit(Value);
    end;
}
