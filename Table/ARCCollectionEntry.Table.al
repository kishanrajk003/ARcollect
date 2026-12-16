table 50158 "ARC Collection Entry"
{
    Caption = 'Collection Entry';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer)
        {
            Caption = 'Entry No.';
            AutoIncrement = true;
        }
        field(2; "Cust. Ledger Entry No."; Integer)
        {
            Caption = 'Customer Ledger Entry No.';
            TableRelation = "Cust. Ledger Entry";
        }
        field(3; "Customer No."; Code[20])
        {
            Caption = 'Customer No.';
            TableRelation = Customer;
        }
        field(4; "Customer Name"; Text[100])
        {
            Caption = 'Customer Name';
            FieldClass = FlowField;
            CalcFormula = lookup(Customer.Name where("No." = field("Customer No.")));
            Editable = false;
        }
        field(5; "Document No."; Code[20])
        {
            Caption = 'Document No.';
        }
        field(6; "Due Date"; Date)
        {
            Caption = 'Due Date';
        }
        // Read live from the ledger so it is never out of date (for example after a partial payment)
        field(7; "Remaining Amount (LCY)"; Decimal)
        {
            Caption = 'Remaining Amount (LCY)';
            FieldClass = FlowField;
            CalcFormula = sum("Detailed Cust. Ledg. Entry"."Amount (LCY)" where("Cust. Ledger Entry No." = field("Cust. Ledger Entry No.")));
            Editable = false;
            AutoFormatType = 1;
        }

        field(8; "Days Overdue"; Integer)
        {
            Caption = 'Days Overdue';
            Editable = false;
        }
        field(9; "Ageing Bucket"; Enum "ARC Ageing Bucket")
        {
            Caption = 'Ageing';
            Editable = false;
        }
        field(10; "Collector ID"; Code[50])
        {
            Caption = 'Collector';
            TableRelation = "User Setup";
        }
        field(11; "Last Contact Date"; Date)
        {
            Caption = 'Last Contact Date';
        }
        field(12; "Next Action"; Text[100])
        {
            Caption = 'Next Action';
        }
        field(13; "Next Action Date"; Date)
        {
            Caption = 'Next Action Date';

            trigger OnValidate()
            begin
                if ("Next Action Date" <> 0D) and ("Next Action Date" < Today()) then
                    Error('The next action date cannot be in the past. Clear the field if there is no action planned.');
            end;
        }
        field(20; "Hold Type"; Enum "ARC Hold Type")
        {
            Caption = 'Hold Type';
        }
        field(21; "Hold Until"; Date)
        {
            Caption = 'Hold Until';

            trigger OnValidate()
            begin
                if ("Hold Until" <> 0D) and ("Hold Until" < Today()) then
                    Error('The hold end date cannot be in the past. Leave it blank to hold until released, or use Release Hold to end the hold.');
            end;
        }
        field(30; Status; Enum "ARC Collection Status")
        {
            Caption = 'Status';
        }

        field(40; "Payment Link URL"; Text[250])
        {
            Caption = 'Payment Link URL';
            ExtendedDatatype = URL;

            trigger OnValidate()
            var
                LowerUrl: Text;
            begin
                if "Payment Link URL" = '' then
                    exit;
                LowerUrl := LowerCase("Payment Link URL");
                if not LowerUrl.StartsWith('https://') then
                    Error('The payment link must start with https://');
            end;
        }

        field(41; "Merchant Reference"; Text[50])
        {
            Caption = 'Merchant Reference';

            trigger OnValidate()
            var
                Other: Record "ARC Collection Entry";
            begin
                "Merchant Reference" := DelChr("Merchant Reference", '<>', ' ');
                if "Merchant Reference" = '' then
                    exit;
                Other.SetRange("Merchant Reference", "Merchant Reference");
                Other.SetFilter("Entry No.", '<>%1', "Entry No.");
                if not Other.IsEmpty() then
                    Error('Merchant reference "%1" is already used on another invoice.', "Merchant Reference");
            end;
        }
    }

    keys
    {
        key(PK; "Entry No.")
        {
            Clustered = true;
        }
        key(LedgerEntry; "Cust. Ledger Entry No.")
        {
        }
        key(DueDate; "Due Date")
        {
        }

        key(MerchantRef; "Merchant Reference")
        {
        }
    }
    procedure UpdateAgeing()
    var
        Days: Integer;
    begin
        if "Due Date" = 0D then begin
            "Days Overdue" := 0;
            "Ageing Bucket" := "Ageing Bucket"::"No Due Date";
            exit;
        end;

        Days := Today() - "Due Date";
        "Days Overdue" := Days;

        if Days <= 0 then
            "Ageing Bucket" := "Ageing Bucket"::"Not Due"
        else
            if Days <= 30 then
                "Ageing Bucket" := "Ageing Bucket"::"1-30 Days"
            else
                if Days <= 60 then
                    "Ageing Bucket" := "Ageing Bucket"::"31-60 Days"
                else
                    if Days <= 90 then
                        "Ageing Bucket" := "Ageing Bucket"::"61-90 Days"
                    else
                        "Ageing Bucket" := "Ageing Bucket"::"Over 90 Days";
    end;
}