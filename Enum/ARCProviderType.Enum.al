enum 50179 "ARC Provider Type" implements "ARC Message Provider"
{
    Caption = 'Messaging Provider';

    value(0; "Log Only")
    {
        Caption = 'Log only (no messages are sent)';
        Implementation = "ARC Message Provider" = "ARC Log Only Provider";
    }
}