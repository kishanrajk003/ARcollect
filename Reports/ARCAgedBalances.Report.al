report 50189 "ARC Aged Balances"
{
    Caption = 'Open and Overdue Balances by Age';
    ApplicationArea = All;
    UsageCategory = ReportsAndAnalysis;
    DefaultRenderingLayout = WordLayout;

    dataset
    {
        dataitem(Header; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(AsOfDateText; Format(AsOfDate, 0, 4)) { }
            column(CompanyNameText; CompanyName()) { }
        }
        dataitem(Customer; Customer)
        {
            RequestFilterFields = "No.", "Customer Posting Group", "Salesperson Code";

            column(CustomerNo; "No.") { }
            column(CustomerName; Name) { }
            column(NotDue; Fmt(Amounts[1])) { }
            column(Days1To30; Fmt(Amounts[2])) { }
            column(Days31To60; Fmt(Amounts[3])) { }
            column(Days61To90; Fmt(Amounts[4])) { }
            column(Over90; Fmt(Amounts[5])) { }
            column(NoDueDate; Fmt(Amounts[6])) { }
            column(TotalOpen; Fmt(TotalOf(Amounts))) { }
            column(TotalOverdue; Fmt(OverdueOf(Amounts))) { }

            trigger OnAfterGetRecord()
            begin
                if not CalcAmounts("No.") then
                    CurrReport.Skip();
            end;
        }
        dataitem(Totals; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(TNotDue; Fmt(GrandTotal[1])) { }
            column(TDays1To30; Fmt(GrandTotal[2])) { }
            column(TDays31To60; Fmt(GrandTotal[3])) { }
            column(TDays61To90; Fmt(GrandTotal[4])) { }
            column(TOver90; Fmt(GrandTotal[5])) { }
            column(TNoDueDate; Fmt(GrandTotal[6])) { }
            column(TTotalOpen; Fmt(TotalOf(GrandTotal))) { }
            column(TTotalOverdue; Fmt(OverdueOf(GrandTotal))) { }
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
                    field(AsOfDateField; AsOfDate)
                    {
                        ApplicationArea = All;
                        Caption = 'As Of Date';
                        ToolTip = 'Balances and ageing are calculated as of this date.';
                    }
                    field(InvoicesOnlyField; InvoicesOnly)
                    {
                        ApplicationArea = All;
                        Caption = 'Invoices Only';
                        ToolTip = 'Leave out credit memos, payments and other open entries.';
                    }
                }
            }
        }

        trigger OnOpenPage()
        begin
            if AsOfDate = 0D then
                AsOfDate := Today();
        end;
    }

    rendering
    {
        layout(WordLayout)
        {
            Type = Word;
            LayoutFile = './Layouts/ARCAgedBalances.docx';
            Caption = 'ARC Aged Balances (Word)';
            Summary = 'Open and overdue balances by age';
        }
    }

    trigger OnPreReport()
    begin
        if AsOfDate = 0D then
            AsOfDate := Today();
    end;

    local procedure CalcAmounts(CustomerNo: Code[20]): Boolean
    var
        CustLedgerEntry: Record "Cust. Ledger Entry";
        i: Integer;
        HasBalance: Boolean;
    begin
        Clear(Amounts);
        CustLedgerEntry.SetCurrentKey("Customer No.", "Posting Date");
        CustLedgerEntry.SetRange("Customer No.", CustomerNo);
        if AsOfDate = Today() then
            CustLedgerEntry.SetRange(Open, true)
        else begin
            CustLedgerEntry.SetFilter("Posting Date", '..%1', AsOfDate);
            CustLedgerEntry.SetFilter("Date Filter", '..%1', AsOfDate);
        end;
        if InvoicesOnly then
            CustLedgerEntry.SetRange("Document Type", CustLedgerEntry."Document Type"::Invoice);
        CustLedgerEntry.SetAutoCalcFields("Remaining Amt. (LCY)");

        if CustLedgerEntry.FindSet() then
            repeat
                if CustLedgerEntry."Remaining Amt. (LCY)" <> 0 then begin
                    i := BucketNo(CustLedgerEntry."Due Date");
                    Amounts[i] += CustLedgerEntry."Remaining Amt. (LCY)";
                    GrandTotal[i] += CustLedgerEntry."Remaining Amt. (LCY)";
                    HasBalance := true;
                end;
            until CustLedgerEntry.Next() = 0;

        exit(HasBalance);
    end;

    // Same age limits as the Collections Queue
    local procedure BucketNo(DueDate: Date): Integer
    var
        Days: Integer;
    begin
        if DueDate = 0D then
            exit(6);

        Days := AsOfDate - DueDate;
        if Days <= 0 then
            exit(1);
        if Days <= 30 then
            exit(2);
        if Days <= 60 then
            exit(3);
        if Days <= 90 then
            exit(4);
        exit(5);
    end;

    local procedure TotalOf(Values: array[6] of Decimal): Decimal
    begin
        exit(Values[1] + Values[2] + Values[3] + Values[4] + Values[5] + Values[6]);
    end;

    local procedure OverdueOf(Values: array[6] of Decimal): Decimal
    begin
        exit(Values[2] + Values[3] + Values[4] + Values[5]);
    end;

    local procedure Fmt(Value: Decimal): Text
    begin
        exit(Format(Value, 0, '<Precision,2:2><Standard Format,0>'));
    end;

    var
        Amounts: array[6] of Decimal;
        GrandTotal: array[6] of Decimal;
        AsOfDate: Date;
        InvoicesOnly: Boolean;
}