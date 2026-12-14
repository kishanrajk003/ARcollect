enum 50174 "ARC Exception Type"
{
    Extensible = true;
    Caption = 'Exception Type';

    value(0; None) { Caption = 'None'; }
    value(1; "Invalid Contact") { Caption = 'Invalid Contact'; }
    value(2; "Retries Exhausted") { Caption = 'Retries Exhausted'; }
    value(3; "Send Failed") { Caption = 'Send Failed (will retry)'; }
    value(4; "Template Blocked") { Caption = 'Template Blocked'; }
}