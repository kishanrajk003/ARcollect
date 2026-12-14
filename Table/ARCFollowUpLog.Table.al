table 50163 "ARC Follow-up Log"
{
    Caption = 'Follow-up Log';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer)
        {
            Caption = 'Entry No.';
            AutoIncrement = true;
        }
        field(2; "Collection Entry No."; Integer)
        {
            Caption = 'Collection Entry No.';
        }
        field(3; "Cust. Ledger Entry No."; Integer)
        {
            Caption = 'Customer Ledger Entry No.';
        }
        field(4; "Customer No."; Code[20])
        {
            Caption = 'Customer No.';
        }
        field(5; "Document No."; Code[20])
        {
            Caption = 'Document No.';
        }
        field(10; "Follow-up Type"; Enum "ARC Follow-up Type")
        {
            Caption = 'Type';
        }
        field(11; Channel; Enum "ARC Channel")
        {
            Caption = 'Channel';
        }
        field(12; Result; Text[100])
        {
            Caption = 'Result';
        }
        field(13; Notes; Text[250])
        {
            Caption = 'Notes';
        }
        field(20; "Logged At"; DateTime)
        {
            Caption = 'Logged At';
        }
        field(21; "User ID"; Code[50])
        {
            Caption = 'User ID';
        }

        field(30; "Promise Date"; Date)
        {
            Caption = 'Promise Date';
        }
        field(31; "Promise Amount"; Decimal)
        {
            Caption = 'Promise Amount';
            AutoFormatType = 1;
        }
        field(32; "Dispute Reason"; Text[100])
        {
            Caption = 'Dispute Reason';
        }
        field(33; "Callback Date"; Date)
        {
            Caption = 'Callback Date';
        }
        field(34; "Callback Owner"; Code[50])
        {
            Caption = 'Callback Owner';
        }
    }

    keys
    {
        key(PK; "Entry No.")
        {
            Clustered = true;
        }
        key(CollectionEntry; "Collection Entry No.")
        {
        }
    }

    trigger OnInsert()
    begin
        if "Logged At" = 0DT then
            "Logged At" := CurrentDateTime();
        if "User ID" = '' then
            "User ID" := CopyStr(UserId(), 1, MaxStrLen("User ID"));
    end;
}