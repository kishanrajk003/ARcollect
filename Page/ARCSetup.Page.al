page 50155 "ARC Setup"
{
    Caption = 'ARCollect Setup';
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = Administration;
    SourceTable = "ARC Setup";
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Reminders)
            {
                Caption = 'Reminder Schedule';

                field("Reminder 1 Offset"; Rec."Reminder 1 Offset")
                {
                    ToolTip = 'Days from the due date. Negative means before the due date.';
                }
                field("Reminder 2 Offset"; Rec."Reminder 2 Offset")
                {
                    ToolTip = 'Days from the due date. 0 means on the due date.';
                }
                field("Reminder 3 Offset"; Rec."Reminder 3 Offset")
                {
                    ToolTip = 'Days from the due date. Positive means after the due date.';
                }
                field("Retry Cap"; Rec."Retry Cap")
                {
                    ToolTip = 'Maximum number of delivery retries for one reminder.';
                }

                field("Reminders Start Date"; Rec."Reminders Start Date")
                {
                    ToolTip = 'Reminders are only sent for steps scheduled on or after this date. Nothing is sent while this is blank.';
                }
                // field("Test Email Address"; Rec."Test Email Address")
                // {
                //     ToolTip = 'If filled in, every reminder goes to this address instead of the customer. Use while testing.';
                // }

                // field("Test Phone Number"; Rec."Test Phone Number")
                // {
                //     ToolTip = 'If filled in, every SMS and WhatsApp message goes to this number instead of the customer.';
                // }
                field("Require Payment Link"; Rec."Require Payment Link")
                {
                    ToolTip = 'If on, reminders are skipped for invoices that have no payment link yet.';
                }
            }
            group(Channels)
            {
                Caption = 'Channels';

                field("Email Enabled"; Rec."Email Enabled")
                {
                    ToolTip = 'Send reminders by email.';
                }
                field("SMS Enabled"; Rec."SMS Enabled")
                {
                    ToolTip = 'Send reminders by SMS once the sender and templates are approved.';
                }
                field("WhatsApp Enabled"; Rec."WhatsApp Enabled")
                {
                    ToolTip = 'Send reminders by WhatsApp once the sender and templates are approved.';
                }
                field("Voice Enabled"; Rec."Voice Enabled")
                {
                    ToolTip = 'Allow AI voice calls. Keep off until the voice pilot starts.';
                }
                field("Company Paused"; Rec."Company Paused")
                {
                    ToolTip = 'Stops all outbound messages and calls for this company.';
                }

                field("Messaging Provider"; Rec."Messaging Provider")
                {
                    ToolTip = 'Who sends SMS and WhatsApp messages. Log only means nothing is actually sent.';
                }
                field("SMS Sender ID"; Rec."SMS Sender ID")
                {
                    ToolTip = 'The approved sender ID (header) for SMS.';
                }
            }
            group(PayU)
            {
                Caption = 'PayU';

                field("PayU Mode"; Rec."PayU Mode")
                {
                    ToolTip = 'Manual uses links created in the PayU Dashboard. Integrated uses the Payment Links API.';
                }
            }
            group(Accounting)
            {
                Caption = 'Accounting';

                field("Clearing Account No."; Rec."Clearing Account No.")
                {
                    ToolTip = 'G/L account that holds PayU money until the bank deposit arrives.';
                }
                field("Gateway Fees Account No."; Rec."Gateway Fees Account No.")
                {
                    ToolTip = 'G/L account for PayU fees.';
                }
                field("Refunds Account No."; Rec."Refunds Account No.")
                {
                    ToolTip = 'G/L account for PayU refunds and adjustments.';
                }
                field("Cash Receipt Template"; Rec."Cash Receipt Template")
                {
                    ToolTip = 'Cash Receipts journal template used for verified PayU payments.';
                }
                field("Cash Receipt Batch"; Rec."Cash Receipt Batch")
                {
                    ToolTip = 'Journal batch where verified PayU payments are staged for review.';
                }
            }
        }
    }


    actions
    {
        area(Processing)
        {
            action(PayUSetup)
            {
                ApplicationArea = All;
                Caption = 'PayU Setup';
                Image = Setup;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                RunObject = page "ARC PayU Setup";
                ToolTip = 'Merchant ID, credentials and payment link settings.';
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Reset();
        if not Rec.Get() then begin
            Rec.Init();
            Rec.Insert();
        end;
    end;
}