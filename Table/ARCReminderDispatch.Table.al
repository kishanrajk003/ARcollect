table 50164 "ARC Reminder Dispatch"
{
    Caption = 'Reminder Dispatch';
    DataClassification = CustomerContent;

    fields
    {
        // Unique key = collection entry + step + channel. Prevents sending the same reminder twice.
        field(1; "Idempotency Key"; Code[50])
        {
            Caption = 'Idempotency Key';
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
        field(6; "Step No."; Integer)
        {
            Caption = 'Reminder Step';
        }
        field(7; Channel; Enum "ARC Channel")
        {
            Caption = 'Channel';
        }
        field(8; Status; Enum "ARC Dispatch Status")
        {
            Caption = 'Status';
        }
        field(9; "Attempt Count"; Integer)
        {
            Caption = 'Attempts';
        }
        field(10; "Last Attempt At"; DateTime)
        {
            Caption = 'Last Attempt At';
        }
        field(11; "Sent At"; DateTime)
        {
            Caption = 'Sent At';
        }
        field(12; Recipient; Text[80])
        {
            Caption = 'Recipient';
        }
        field(13; "Last Error"; Text[250])
        {
            Caption = 'Last Error';
        }
        field(14; "Skip Reason"; Text[100])
        {
            Caption = 'Skip Reason';
        }

        field(15; "Exception Type"; Enum "ARC Exception Type")
        {
            Caption = 'Exception Type';
        }
        field(16; Reviewed; Boolean)
        {
            Caption = 'Reviewed';
        }
        field(17; "Reviewed By"; Code[50])
        {
            Caption = 'Reviewed By';
        }
        field(18; "Reviewed At"; DateTime)
        {
            Caption = 'Reviewed At';
        }
        field(19; "Customer Name"; Text[100])
        {
            Caption = 'Customer Name';
            FieldClass = FlowField;
            CalcFormula = lookup(Customer.Name where("No." = field("Customer No.")));
            Editable = false;
        }

        field(20; "Provider Message ID"; Text[80])
        {
            Caption = 'Provider Message ID';
        }
    }

    keys
    {
        key(PK; "Idempotency Key")
        {
            Clustered = true;
        }
        key(CollectionEntry; "Collection Entry No.")
        {
        }
        key(StatusKey; Status)
        {
        }

        key(ExceptionKey; "Exception Type", Reviewed)
        {
        }
    }
}