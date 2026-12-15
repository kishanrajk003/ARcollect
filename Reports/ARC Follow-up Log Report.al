// report 50150 "ARC Follow-up Log Report"
// {
//     Caption = 'Follow-up History Report';
//     UsageCategory = ReportsAndAnalysis;
//     ApplicationArea = All;
//     DefaultRenderingLayout = FollowUpWord;

//     dataset
//     {
//         dataitem(FollowUpLog; "ARC Follow-up Log")
//         {
//             DataItemTableView = sorting("Entry No.") order(descending);
//             RequestFilterFields = "Customer No.", "Document No.", "Follow-up Type", Channel, "Logged At";

//             column(CompanyName; CompanyName()) { }
//             column(RunDate; Format(Today(), 0, 4)) { }
//             column(EntryNo; "Entry No.") { }
//             column(LoggedAt; FmtDateTime("Logged At")) { }
//             column(DocumentNo; "Document No.") { }
//             column(CustomerNo; "Customer No.") { }
//             column(FollowUpType; Format("Follow-up Type")) { }
//             column(Channel; Format(Channel)) { }
//             column(Result; Format(Result)) { }
//             column(Notes; Notes) { }
//             column(UserID; "User ID") { }
//             column(PromiseDate; Format("Promise Date")) { }
//             column(PromiseAmount; FmtAmount("Promise Amount")) { }
//             column(DisputeReason; Format("Dispute Reason")) { }
//             column(CallbackDate; Format("Callback Date")) { }
//             column(CallbackOwner; Format("Callback Owner")) { }

//             trigger OnPreDataItem()
//             var
//                 LastEntry: Record "ARC Follow-up Log";
//             begin
//                 // 0 = no limit (e.g. when run from Tell Me)
//                 if MaxEntries <= 0 then
//                     exit;

//                 // Find the Entry No. of the Nth newest record and report from there up
//                 LastEntry.CopyFilters(FollowUpLog);
//                 LastEntry.SetCurrentKey("Entry No.");
//                 if LastEntry.FindLast() then begin
//                     LastEntry.Next(-(MaxEntries - 1));
//                     FollowUpLog.SetFilter("Entry No.", '%1..', LastEntry."Entry No.");
//                 end;
//             end;
//         }
//     }

//     rendering
//     {
//         layout(FollowUpWord)
//         {
//             Type = Word;
//             LayoutFile = './Layouts/FollowUpHistory.docx';
//             Caption = 'Follow-up History (Word)';
//             Summary = 'Follow-up history in Word format';
//         }
//     }

//     labels
//     {
//         ReportTitleLbl = 'Follow-up History';
//         LoggedAtLbl = 'Logged At';
//         DocumentNoLbl = 'Document No.';
//         CustomerNoLbl = 'Customer No.';
//         TypeLbl = 'Type';
//         ChannelLbl = 'Channel';
//         ResultLbl = 'Result';
//         NotesLbl = 'Notes';
//         UserIDLbl = 'User ID';
//         PromiseDateLbl = 'Promise Date';
//         PromiseAmountLbl = 'Promise Amount';
//         DisputeReasonLbl = 'Dispute Reason';
//         CallbackDateLbl = 'Callback Date';
//         CallbackOwnerLbl = 'Callback Owner';
//     }

//     procedure SetMaxEntries(NewMax: Integer)
//     begin
//         MaxEntries := NewMax;
//     end;

//     local procedure FmtDateTime(Value: DateTime): Text
//     begin
//         if Value = 0DT then
//             exit('');
//         exit(Format(Value, 0, '<Day,2>-<Month,2>-<Year4> <Hours24,2>:<Minutes,2>'));
//     end;

//     local procedure FmtAmount(Value: Decimal): Text
//     begin
//         exit(Format(Value, 0, '<Precision,2:2><Standard Format,0>'));
//     end;

//     var
//         MaxEntries: Integer;
// }
report 50150 "ARC Follow-up Log Report"
{
    Caption = 'Follow-up History Report';
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultRenderingLayout = FollowUpWord;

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

            column(EntryNo; "Entry No.") { }
            column(LoggedAt; FmtDateTime("Logged At")) { }
            column(DocumentNo; "Document No.") { }
            column(CustomerNo; "Customer No.") { }
            column(FollowUpType; Format("Follow-up Type")) { }
            column(Channel; Format(Channel)) { }
            column(Result; Format(Result)) { }
            column(Notes; Notes) { }
            column(UserID; "User ID") { }
            column(PromiseDate; Format("Promise Date")) { }
            column(PromiseAmount; FmtAmount("Promise Amount")) { }
            column(DisputeReason; Format("Dispute Reason")) { }
            column(CallbackDate; Format("Callback Date")) { }
            column(CallbackOwner; Format("Callback Owner")) { }

            trigger OnPreDataItem()
            var
                LastEntry: Record "ARC Follow-up Log";
            begin
                RowCount := 0;

                // 0 = no limit (e.g. when run from Tell Me)
                if MaxEntries <= 0 then
                    exit;

                // Find the Entry No. of the Nth newest record and report from there up
                LastEntry.CopyFilters(FollowUpLog);
                LastEntry.SetCurrentKey("Entry No.");
                if LastEntry.FindLast() then begin
                    LastEntry.Next(-(MaxEntries - 1));
                    FollowUpLog.SetFilter("Entry No.", '%1..', LastEntry."Entry No.");
                end;
            end;

            trigger OnAfterGetRecord()
            begin
                RowCount += 1;
            end;
        }
    }

    rendering
    {
        layout(FollowUpWord)
        {
            Type = Word;
            LayoutFile = './Layouts/FollowUpHistory.docx';
            Caption = 'Follow-up History (Word)';
            Summary = 'Follow-up history in Word format';
        }
    }

    labels
    {
        ReportTitleLbl = 'Follow-up History';
        LoggedAtLbl = 'Logged At';
        DocumentNoLbl = 'Document No.';
        CustomerNoLbl = 'Customer No.';
        TypeLbl = 'Type';
        ChannelLbl = 'Channel';
        ResultLbl = 'Result';
        NotesLbl = 'Notes';
        UserIDLbl = 'User ID';
        PromiseDateLbl = 'Promise Date';
        PromiseAmountLbl = 'Promise Amount';
        DisputeReasonLbl = 'Dispute Reason';
        CallbackDateLbl = 'Callback Date';
        CallbackOwnerLbl = 'Callback Owner';
    }

    procedure SetMaxEntries(NewMax: Integer)
    begin
        MaxEntries := NewMax;
    end;

    procedure GetRowCount(): Integer
    begin
        exit(RowCount);
    end;

    local procedure FmtDateTime(Value: DateTime): Text
    begin
        if Value = 0DT then
            exit('');
        exit(Format(Value, 0, '<Day,2>-<Month,2>-<Year4> <Hours24,2>:<Minutes,2>'));
    end;

    local procedure FmtAmount(Value: Decimal): Text
    begin
        exit(Format(Value, 0, '<Precision,2:2><Standard Format,0>'));
    end;

    var
        MaxEntries: Integer;
        RowCount: Integer;
}