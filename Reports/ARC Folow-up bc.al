report 50202 "ARC Follow-up History"
{
    Caption = 'Follow-up History';
    ApplicationArea = All;
    UsageCategory = ReportsAndAnalysis;
    DefaultRenderingLayout = WordLayout;

    dataset
    {
        dataitem(Header; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(CompanyNameText; CompanyName()) { }
            column(RunDateText; Format(Today(), 0, 4)) { }
        }
        dataitem(FollowUpLog; "ARC Follow-up Log")
        {
            DataItemTableView = sorting("Entry No.") order(descending);
            RequestFilterFields = "Customer No.", "Document No.", "Follow-up Type", Channel, "Logged At";

            column(LoggedAt; FmtDateTime("Logged At")) { }
            column(DocumentNo; "Document No.") { }
            column(CustomerNo; "Customer No.") { }
            column(FollowUpType; Format("Follow-up Type")) { }
            column(Channel; Format(Channel)) { }
            column(Result; Result) { }
            column(Notes; Notes) { }
            column(UserID; "User ID") { }

            trigger OnAfterGetRecord()
            begin
                RowCount += 1;
            end;
        }
        dataitem(Totals; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(TotalEntries; Format(RowCount)) { }
        }
    }

    rendering
    {
        layout(WordLayout)
        {
            Type = Word;
            LayoutFile = './Layouts/ARCFollowUpHistory.docx';
            Caption = 'ARC Follow-up History (Word)';
            Summary = 'Follow-up history in Word format';
        }
    }

    trigger OnPreReport()
    begin
        RowCount := 0;
    end;

    local procedure FmtDateTime(Value: DateTime): Text
    begin
        if Value = 0DT then
            exit('');
        exit(Format(Value, 0, '<Day,2>-<Month,2>-<Year4> <Hours24,2>:<Minutes,2>'));
    end;

    var
        RowCount: Integer;
}