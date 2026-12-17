enum 50192 "ARC PayU Event Status"
{
    Extensible = true;
    Caption = 'PayU Event Status';

    value(0; Received) { Caption = 'Received'; }
    value(1; Ready) { Caption = 'Ready to post'; }
    value(2; "Needs Review") { Caption = 'Needs review'; }
    value(3; Rejected) { Caption = 'Rejected'; }
    value(4; Ignored) { Caption = 'Ignored'; }
    value(5; Posted) { Caption = 'Posted'; }

    value(6; "In Journal") { Caption = 'In journal'; }
}