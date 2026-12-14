report 50150 "ARC Collections Queue Report"
{
    Caption = 'Collections Queue Report';
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    //  DefaultRenderingLayout = ARCCollectionsRDLC;

    dataset
    {
        dataitem(CollectionEntry; "ARC Collection Entry")
        {
            DataItemTableView = sorting("Due Date");
            // Filters the user can set when running the report
            RequestFilterFields = "Customer No.", "Ageing Bucket", "Collector ID", Status, "Hold Type";

            column(CompanyName; CompanyProperty.DisplayName()) { }
            column(RunDate; Format(Today(), 0, 4)) { }
            column(GrandTotal; GrandTotal) { }

            column(CustomerNo; "Customer No.") { }
            column(CustomerName; "Customer Name") { }
            column(DocumentNo; "Document No.") { }
            column(DueDate; "Due Date") { }
            column(DaysOverdue; "Days Overdue") { }
            column(AgeingBucket; Format("Ageing Bucket")) { }
            column(RemainingAmountLCY; "Remaining Amount (LCY)") { }
            column(CollectorID; "Collector ID") { }
            column(LastContactDate; "Last Contact Date") { }
            column(NextAction; "Next Action") { }
            column(NextActionDate; "Next Action Date") { }
            column(HoldType; Format("Hold Type")) { }
            column(HoldUntil; "Hold Until") { }
            column(CollectionStatus; Format(Status)) { }
            column(PaymentLinkURL; "Payment Link URL") { }

            trigger OnPreDataItem()
            var
                CollEntryTotals: Record "ARC Collection Entry";
            begin
                // Hide closed invoices unless the user ticks the option
                if not IncludeClosed then
                    SetFilter(Status, '<>%1', Enum::"ARC Collection Status"::Closed);

                // Calculate the grand total for the filtered rows
                GrandTotal := 0;
                CollEntryTotals.CopyFilters(CollectionEntry);
                if CollEntryTotals.FindSet() then
                    repeat
                        CollEntryTotals.CalcFields("Remaining Amount (LCY)");
                        GrandTotal += CollEntryTotals."Remaining Amount (LCY)";
                    until CollEntryTotals.Next() = 0;
            end;

            trigger OnAfterGetRecord()
            begin
                // FlowFields are not filled automatically, so calculate them per row
                CalcFields("Customer Name", "Remaining Amount (LCY)");
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Options)
                {
                    Caption = 'Options';
                    field(IncludeClosedField; IncludeClosed)
                    {
                        ApplicationArea = All;
                        Caption = 'Include Closed Invoices';
                        ToolTip = 'Specifies whether closed collection entries are included in the report.';
                    }
                }
            }
        }
    }

    labels
    {
        ReportTitleLbl = 'Collections Queue';
        CustomerNoLbl = 'Customer No.';
        CustomerNameLbl = 'Customer Name';
        DocumentNoLbl = 'Invoice No.';
        DueDateLbl = 'Due Date';
        DaysOverdueLbl = 'Days Overdue';
        AgeingLbl = 'Ageing';
        RemainingAmountLbl = 'Remaining Amount (LCY)';
        CollectorLbl = 'Collector';
        LastContactLbl = 'Last Contact';
        NextActionLbl = 'Next Action';
        NextActionDateLbl = 'Next Action Date';
        HoldTypeLbl = 'Hold';
        StatusLbl = 'Status';
        TotalLbl = 'Total Outstanding';
    }

    // rendering
    // {
    //     layout(ARCCollectionsRDLC)
    //     {
    //         Type = RDLC;
    //         LayoutFile = 'src/Reports/ARCCollectionsQueue.rdlc';
    //         Caption = 'Collections Queue (RDLC)';
    //     }
    // }

    var
        IncludeClosed: Boolean;
        GrandTotal: Decimal;
}