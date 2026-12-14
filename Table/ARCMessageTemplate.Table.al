table 50181 "ARC Message Template"
{
    Caption = 'Message Template';
    DataClassification = CustomerContent;

    fields
    {
        field(1; Channel; Enum "ARC Channel")
        {
            Caption = 'Channel';

            trigger OnValidate()
            begin
                if not (Channel in [Channel::SMS, Channel::WhatsApp]) then
                    Error('Templates are only used for SMS and WhatsApp. Email has its own built-in text.');
            end;
        }
        field(2; "Reminder Step"; Integer)
        {
            Caption = 'Reminder Step';
            MinValue = 1;
            MaxValue = 3;
        }
        field(3; Body; Text[500])
        {
            Caption = 'Message Text';
        }
        field(4; Status; Enum "ARC Template Status")
        {
            Caption = 'Status';

            trigger OnValidate()
            begin
                if (Status = Status::Approved) and ("Provider Template ID" = '') then
                    Error('Enter the provider template ID before approving. For testing you can enter TEST.');
                if Status <> Status::Blocked then
                    "Blocked Reason" := '';
            end;
        }
        field(5; "Provider Template ID"; Text[80])
        {
            Caption = 'Provider Template ID';
        }
        field(6; "Blocked Reason"; Text[100])
        {
            Caption = 'Blocked Reason';
        }
    }

    keys
    {
        key(PK; Channel, "Reminder Step")
        {
            Clustered = true;
        }
    }

    trigger OnInsert()
    begin
        if not (Channel in [Channel::SMS, Channel::WhatsApp]) then
            Error('Templates are only used for SMS and WhatsApp.');
        if "Reminder Step" = 0 then
            Error('Enter the reminder step (1, 2 or 3).');
    end;
}