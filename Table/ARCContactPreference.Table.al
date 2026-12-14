table 50165 "ARC Contact Preference"
{
    Caption = 'Contact Preference';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Customer No."; Code[20])
        {
            Caption = 'Customer No.';
            TableRelation = Customer;
        }
        field(2; "Email Opt-Out"; Boolean)
        {
            Caption = 'Email Opt-Out';
        }
        field(3; "Do Not Contact"; Boolean)
        {
            Caption = 'Do Not Contact';
        }
        field(4; "Billing Email"; Text[80])
        {
            Caption = 'Billing Email';
        }
        field(5; Notes; Text[250])
        {
            Caption = 'Notes';
        }

        field(6; "SMS Opt-Out"; Boolean)
        {
            Caption = 'SMS Opt-Out';
        }
        field(7; "WhatsApp Opt-Out"; Boolean)
        {
            Caption = 'WhatsApp Opt-Out';
        }
        field(8; "Mobile Phone No."; Text[30])
        {
            Caption = 'Mobile Phone No.';
        }
    }

    keys
    {
        key(PK; "Customer No.")
        {
            Clustered = true;
        }
    }
}