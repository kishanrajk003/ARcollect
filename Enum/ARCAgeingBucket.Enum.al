enum 50173 "ARC Ageing Bucket"
{
    Extensible = true;
    Caption = 'Ageing Bucket';

    value(0; "Not Due") { Caption = 'Not Due'; }
    value(1; "1-30 Days") { Caption = '1-30 Days'; }
    value(2; "31-60 Days") { Caption = '31-60 Days'; }
    value(3; "61-90 Days") { Caption = '61-90 Days'; }
    value(4; "Over 90 Days") { Caption = 'Over 90 Days'; }
    value(5; "No Due Date") { Caption = 'No Due Date'; }
}