table 50193 "ARC PayU Event"
{
    Caption = 'PayU Event';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer)
        {
            Caption = 'Entry No.';
            AutoIncrement = true;
        }
        field(10; "Provider Transaction ID"; Text[50])
        {
            Caption = 'Provider Transaction ID';
        }
        field(11; "Provider Payment ID"; Text[50])
        {
            Caption = 'Provider Payment ID';
        }
        field(12; "Provider Status"; Text[30])
        {
            Caption = 'Provider Status';
        }
        field(13; "Merchant ID"; Text[30])
        {
            Caption = 'Merchant ID';
        }
        field(14; "Merchant Reference"; Text[50])
        {
            Caption = 'Merchant Reference';
        }
        field(15; Amount; Decimal)
        {
            Caption = 'Amount';
            DecimalPlaces = 2 : 2;
        }
        field(16; "Currency Code"; Code[10])
        {
            Caption = 'Currency Code';
        }
        field(17; "Provider Verified"; Boolean)
        {
            Caption = 'Verified by Service';
        }
        field(30; Status; Enum "ARC PayU Event Status")
        {
            Caption = 'Status';
            Editable = false;
        }
        field(31; "Review Reason"; Text[250])
        {
            Caption = 'Review Reason';
            Editable = false;
        }
        field(32; "Received At"; DateTime)
        {
            Caption = 'Received At';
            Editable = false;
        }
        field(33; "Collection Entry No."; Integer)
        {
            Caption = 'Collection Entry No.';
            Editable = false;
        }
        field(34; "Cust. Ledger Entry No."; Integer)
        {
            Caption = 'Cust. Ledger Entry No.';
            Editable = false;
        }

        field(40; "Journal Template Name"; Code[10])
        {
            Caption = 'Journal Template';
            Editable = false;
        }
        field(41; "Journal Batch Name"; Code[10])
        {
            Caption = 'Journal Batch';
            Editable = false;
        }
        field(42; "Journal Line No."; Integer)
        {
            Caption = 'Journal Line No.';
            Editable = false;
        }
        field(43; "Journal Document No."; Code[20])
        {
            Caption = 'Journal Document No.';
            Editable = false;
        }
    }

    keys
    {
        key(PK; "Entry No.")
        {
            Clustered = true;
        }
        key(NoDuplicates; "Provider Transaction ID", "Provider Payment ID", "Provider Status")
        {
            Unique = true;
        }
        key(ByStatus; Status)
        {
        }
    }

    var
        DuplicateErr: Label 'DUPLICATE_EVENT: this PayU event has already been received.';
        AmountErr: Label 'The amount cannot be negative.';

    trigger OnInsert()
    var
        Existing: Record "ARC PayU Event";
    begin
        TestField("Provider Transaction ID");
        TestField("Provider Status");
        if Amount < 0 then
            Error(AmountErr);

        Existing.SetRange("Provider Transaction ID", "Provider Transaction ID");
        Existing.SetRange("Provider Payment ID", "Provider Payment ID");
        Existing.SetRange("Provider Status", "Provider Status");
        if not Existing.IsEmpty() then
            Error(DuplicateErr);

        Status := Status::Received;
        "Received At" := CurrentDateTime();
    end;
}