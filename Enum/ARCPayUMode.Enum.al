enum 50153 "ARC PayU Mode"
{
    Extensible = true;
    Caption = 'PayU Mode';

    value(0; Manual)
    {
        Caption = 'Manual link (PayU Dashboard)';
    }
    value(1; Integrated)
    {
        Caption = 'Integrated (Payment Links API)';
    }
}