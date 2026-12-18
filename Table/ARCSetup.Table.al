table 50159 "ARC Setup"
{
    Caption = 'ARCollect Setup';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Primary Key"; Code[10])
        {
            Caption = 'Primary Key';
        }

        // Reminder timing: negative = days before due date, 0 = on due date, positive = days after
        field(10; "Reminder 1 Offset"; Integer)
        {
            Caption = 'Reminder 1 (days from due date)';
            InitValue = -3;
        }
        field(11; "Reminder 2 Offset"; Integer)
        {
            Caption = 'Reminder 2 (days from due date)';
            InitValue = 0;
        }
        field(12; "Reminder 3 Offset"; Integer)
        {
            Caption = 'Reminder 3 (days from due date)';
            InitValue = 7;
        }

        field(13; "Reminders Start Date"; Date)
        {
            Caption = 'Reminders Start Date';
        }

        // Channels (voice is off by default)
        field(20; "Email Enabled"; Boolean)
        {
            Caption = 'Email Enabled';
            InitValue = true;
        }
        field(21; "SMS Enabled"; Boolean)
        {
            Caption = 'SMS Enabled';
        }
        field(22; "WhatsApp Enabled"; Boolean)
        {
            Caption = 'WhatsApp Enabled';
        }
        field(23; "Voice Enabled"; Boolean)
        {
            Caption = 'Voice Enabled';
        }

        // Safety controls
        field(30; "Retry Cap"; Integer)
        {
            Caption = 'Retry Cap';
            InitValue = 3;
            MinValue = 0;
        }
        field(31; "Company Paused"; Boolean)
        {
            Caption = 'Pause Outbound Messages and Calls';
        }

        // PayU
        field(40; "PayU Mode"; Enum "ARC PayU Mode")
        {
            Caption = 'PayU Mode';

            trigger OnValidate()
            var
                PayUAuth: Codeunit "ARC PayU Auth";
            begin
                if "PayU Mode" = "PayU Mode"::Integrated then
                    PayUAuth.CheckConfigured();
            end;
        }

        field(41; "Messaging Provider"; Enum "ARC Provider Type")
        {
            Caption = 'Messaging Provider';
        }
        field(42; "SMS Sender ID"; Text[20])
        {
            Caption = 'SMS Sender ID';
        }
        field(43; "Require Payment Link"; Boolean)
        {
            Caption = 'Require Payment Link';
        }

        // Accounting
        field(50; "Clearing Account No."; Code[20])
        {
            Caption = 'PayU Clearing Account';
            TableRelation = "G/L Account" where("Account Type" = const(Posting), "Direct Posting" = const(true));
        }
        field(51; "Gateway Fees Account No."; Code[20])
        {
            Caption = 'PayU Fees Account';
            TableRelation = "G/L Account" where("Account Type" = const(Posting), "Direct Posting" = const(true));
        }
        field(52; "Refunds Account No."; Code[20])
        {
            Caption = 'PayU Refunds and Adjustments Account';
            TableRelation = "G/L Account" where("Account Type" = const(Posting), "Direct Posting" = const(true));
        }
        field(60; "Cash Receipt Template"; Code[10])
        {
            Caption = 'Cash Receipt Journal Template';
            TableRelation = "Gen. Journal Template" where(Type = const("Cash Receipts"));
        }
        field(61; "Cash Receipt Batch"; Code[10])
        {
            Caption = 'Cash Receipt Journal Batch';
            TableRelation = "Gen. Journal Batch".Name where("Journal Template Name" = field("Cash Receipt Template"));
        }

        // field(70; "Test Email Address"; Text[80])
        // {
        //     Caption = 'Test Email Address';
        // }

        // field(71; "Test Phone Number"; Text[30])
        // {
        //     Caption = 'Test Phone Number';
        // }
    }

    keys
    {
        key(PK; "Primary Key")
        {
            Clustered = true;
        }
    }
}