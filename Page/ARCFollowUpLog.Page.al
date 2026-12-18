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
            // Button 1: original HTML-based Word export
            // action(DownloadWord)
            // {
            //     ApplicationArea = All;
            //     Caption = 'Download All Follow-ups as Word';
            //     Image = Word;
            //     ToolTip = 'Download all follow-up entries displayed in the list as a Word document.';

            //     trigger OnAction()
            //     var
            //         FollowUpLog: Record "ARC Follow-up Log";
            //         TempBlob: Codeunit "Temp Blob";
            //         Html: TextBuilder;
            //         OutStr: OutStream;
            //         InStr: InStream;
            //         FileName: Text;
            //         Counter: Integer;
            //     begin
            //         // Copy the current list filters.
            //         FollowUpLog.CopyFilters(Rec);

            //         // Sort by Entry No. in descending order.
            //         FollowUpLog.SetCurrentKey("Entry No.");
            //         FollowUpLog.Ascending(false);

            //         Html.AppendLine('<html xmlns:o="urn:schemas-microsoft-com:office:office" xmlns:w="urn:schemas-microsoft-com:office:word" xmlns="http://www.w3.org/TR/REC-html40">');
            //         Html.AppendLine('<head>');
            //         Html.AppendLine('<meta charset="utf-8">');
            //         Html.AppendLine('<title>Follow-up History</title>');

            //         Html.AppendLine('<style>');
            //         Html.AppendLine('@page WordSection1 { size: 11.69in 8.27in; mso-page-orientation: landscape; margin: 0.6in; }');
            //         Html.AppendLine('div.WordSection1 { page: WordSection1; }');
            //         Html.AppendLine('body { font-family: Arial, Helvetica, sans-serif; font-size: 9pt; color: #000000; }');
            //         Html.AppendLine('p.title { font-size: 20pt; font-weight: bold; color: #1F3864; margin: 0 0 6pt 0; }');
            //         Html.AppendLine('p.company { font-size: 12pt; font-weight: bold; color: #000000; margin: 0 0 2pt 0; }');
            //         Html.AppendLine('p.rundate { font-size: 9pt; color: #595959; margin: 0 0 14pt 0; }');
            //         Html.AppendLine('p.total { font-size: 9pt; color: #595959; margin: 8pt 0 0 0; }');
            //         Html.AppendLine('table { border-collapse: collapse; width: 100%; }');
            //         Html.AppendLine('th { background: #1F3864; color: #FFFFFF; font-weight: bold; font-size: 9pt; text-align: left; padding: 4px 6px; border: 1px solid #1F3864; }');
            //         Html.AppendLine('td { font-size: 9pt; text-align: left; padding: 4px 6px; border: 1px solid #D9D9D9; vertical-align: top; }');
            //         Html.AppendLine('</style>');

            //         Html.AppendLine('</head><body>');
            //         Html.AppendLine('<div class="WordSection1">');

            //         Html.AppendLine('<p class="title">Follow-up History</p>');
            //         Html.AppendLine('<p class="company">' + Enc(CompanyName()) + '</p>');
            //         Html.AppendLine('<p class="rundate">' + Enc(Format(Today(), 0, 4)) + '</p>');

            //         Html.AppendLine('<table>');

            //         Html.AppendLine(
            //             '<tr>' +
            //             '<th bgcolor="#1F3864" width="12%">Logged At</th>' +
            //             '<th bgcolor="#1F3864" width="11%">Document No.</th>' +
            //             '<th bgcolor="#1F3864" width="11%">Customer No.</th>' +
            //             '<th bgcolor="#1F3864" width="9%">Type</th>' +
            //             '<th bgcolor="#1F3864" width="8%">Channel</th>' +
            //             '<th bgcolor="#1F3864" width="14%">Result</th>' +
            //             '<th bgcolor="#1F3864" width="25%">Notes</th>' +
            //             '<th bgcolor="#1F3864" width="10%">User ID</th>' +
            //             '</tr>');

            //         // Retrieve and export all matching records.
            //         if FollowUpLog.FindSet(false) then
            //             repeat
            //                 Html.AppendLine(
            //                     '<tr>' +
            //                     '<td>' + Enc(Format(FollowUpLog."Logged At")) + '</td>' +
            //                     '<td>' + Enc(Format(FollowUpLog."Document No.")) + '</td>' +
            //                     '<td>' + Enc(Format(FollowUpLog."Customer No.")) + '</td>' +
            //                     '<td>' + Enc(Format(FollowUpLog."Follow-up Type")) + '</td>' +
            //                     '<td>' + Enc(Format(FollowUpLog.Channel)) + '</td>' +
            //                     '<td>' + Enc(Format(FollowUpLog.Result)) + '</td>' +
            //                     '<td>' + Enc(Format(FollowUpLog.Notes)) + '</td>' +
            //                     '<td>' + Enc(Format(FollowUpLog."User ID")) + '</td>' +
            //                     '</tr>');

            //                 Counter += 1;
            //             until FollowUpLog.Next() = 0;

            //         if Counter = 0 then
            //             Html.AppendLine(
            //                 '<tr><td colspan="8">No follow-up entries found.</td></tr>');

            //         Html.AppendLine('</table>');

            //         Html.AppendLine('<p class="total">Total Follow-up Entries: ' + Format(Counter) + '</p>');

            //         Html.AppendLine('</div>');
            //         Html.AppendLine('</body></html>');

            //         // Create Word-compatible HTML document.
            //         TempBlob.CreateOutStream(OutStr, TextEncoding::UTF8);
            //         OutStr.WriteText(Html.ToText());

            //         TempBlob.CreateInStream(InStr, TextEncoding::UTF8);

            //         FileName := 'FollowUpHistory.doc';

            //         DownloadFromStream(
            //             InStr,
            //             'Download Follow-up History',
            //             '',
            //             '',
            //             FileName);
            //     end;
            // }

            // Button 2: report using the Word layout from Report Layouts
            action(PrintReport)
            {
                ApplicationArea = All;
                Caption = 'Print Follow-up History Report';
                Image = Report;
                ToolTip = 'Run the follow-up history report for the entries shown in the list, using the Word layout. Save it as Word or PDF.';

                trigger OnAction()
                var
                    FollowUpLog: Record "ARC Follow-up Log";
                begin
                    FollowUpLog.CopyFilters(Rec);
                    Report.Run(Report::"ARC Follow-up History", true, false, FollowUpLog);
                end;
            }
        }

        area(Promoted)
        {
            // actionref(DownloadWord_Promoted; DownloadWord)
            // {
            // }
            actionref(PrintReport_Promoted; PrintReport)
            {
            }
        }
    }

    // HTML encoding procedure used by the HTML-based download.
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