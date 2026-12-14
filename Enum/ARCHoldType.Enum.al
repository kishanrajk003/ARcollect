enum 50152 "ARC Hold Type"
{
    Extensible = true;
    Caption = 'Hold Type';

    value(0; None)
    {
        Caption = 'None';
    }
    value(1; Dispute)
    {
        Caption = 'Dispute';
    }
    value(2; "Promise to Pay")
    {
        Caption = 'Promise to Pay';
    }
    value(3; "Pending Payment")
    {
        Caption = 'Pending Payment';
    }
}