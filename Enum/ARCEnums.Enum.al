enum 50160 "ARC Channel"
{
    Extensible = true;
    Caption = 'Channel';

    value(0; Email) { Caption = 'Email'; }
    value(1; SMS) { Caption = 'SMS'; }
    value(2; WhatsApp) { Caption = 'WhatsApp'; }
    value(3; Voice) { Caption = 'Voice'; }

    value(4; Phone) { Caption = 'Phone'; }
    value(5; Other) { Caption = 'Other'; }
}

enum 50161 "ARC Dispatch Status"
{
    Extensible = true;
    Caption = 'Dispatch Status';

    value(0; Pending) { Caption = 'Pending'; }
    value(1; Sent) { Caption = 'Sent'; }
    value(2; Failed) { Caption = 'Failed'; }
    value(3; Skipped) { Caption = 'Skipped'; }
}

enum 50162 "ARC Follow-up Type"
{
    Extensible = true;
    Caption = 'Follow-up Type';

    value(0; Reminder) { Caption = 'Reminder'; }
    value(1; Promise) { Caption = 'Promise'; }
    value(2; Dispute) { Caption = 'Dispute'; }
    value(3; Callback) { Caption = 'Callback'; }
    value(4; Call) { Caption = 'Call'; }
    value(5; Note) { Caption = 'Note'; }
}