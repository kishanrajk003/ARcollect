report 50150 "ARC Follow-up Log Report"
{
    Caption = 'Follow-up History Report';
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultRenderingLayout = FollowUpWord;
    WordMergeDataItem = FollowUpLog;

    dataset
    {
        dataitem(FollowUpLog; "ARC Follow-up Log")
        {
            DataItemTableView = sorting("Entry No.") order(descending);
            RequestFilterFields = "Customer No.", "Document No.", "Follow-up Type", Channel, "Logged At";

            column(CompanyName; CompanyProperty.DisplayName()) { }
            column(RunDate; Format(Today(), 0, 4)) { }
            column(EntryNo; "Entry No.") { }
            column(LoggedAt; "Logged At") { }
            column(DocumentNo; "Document No.") { }
            column(CustomerNo; "Customer No.") { }
            column(FollowUpType; Format("Follow-up Type")) { }
            column(Channel; Format(Channel)) { }
            column(Result; Result) { }
            column(Notes; Notes) { }
            column(UserID; "User ID") { }
            column(PromiseDate; "Promise Date") { }
            column(PromiseAmount; "Promise Amount") { }
            column(DisputeReason; "Dispute Reason") { }
            column(CallbackDate; "Callback Date") { }
            column(CallbackOwner; "Callback Owner") { }
        }
    }
    rendering
    {
        layout(FollowUpWord)
        {
            Type = Word;
            LayoutFile = 'Layouts/FollowUpHistory.docx';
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


}