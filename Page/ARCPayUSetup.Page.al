page 50200 "ARC PayU Setup"
{
    Caption = 'PayU Setup';
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "ARC PayU Setup";
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Connection)
            {
                Caption = 'Connection';

                field(Environment; Rec.Environment)
                {
                    ToolTip = 'Test uses PayU''s test servers. Use Production only with the live merchant account.';

                    trigger OnValidate()
                    begin
                        if Rec.Environment = Rec.Environment::Production then
                            if not Confirm('Production uses the live PayU account and real payments. Continue?') then
                                Error('');
                    end;
                }
                field("Merchant ID"; Rec."Merchant ID")
                {
                    ToolTip = 'Your PayU merchant ID.';
                }
                field("Client ID"; Rec."Client ID")
                {
                    ToolTip = 'From the PayU Dashboard, under Developers, Client ID and Client secret details.';
                }
                field(ClientSecretField; ClientSecretText)
                {
                    Caption = 'Client Secret';
                    ExtendedDatatype = Masked;
                    ToolTip = 'The PayU client secret. It is stored securely and is not shown again. Clear the field to remove it.';

                    trigger OnValidate()
                    begin
                        if ClientSecretText = SecretMask then
                            exit;
                        if ClientSecretText = '' then
                            Rec.DeleteClientSecret()
                        else
                            Rec.SetClientSecret(ClientSecretText);
                        if Rec.HasClientSecret() then
                            ClientSecretText := SecretMask
                        else
                            ClientSecretText := '';
                    end;
                }
            }
            group(PaymentLinks)
            {
                Caption = 'Payment Links';

                field("Link Expiry Days"; Rec."Link Expiry Days")
                {
                    ToolTip = 'How many days a payment link stays valid.';
                }
                field("Allow Partial Payment"; Rec."Allow Partial Payment")
                {
                    ToolTip = 'Lets the buyer pay less than the full balance. The invoice keeps the remaining amount.';
                }
            }
            group(ConnectionTest)
            {
                Caption = 'Connection Test';

                field("Last Test At"; Rec."Last Test At")
                {
                    ToolTip = 'When Test Connection was last run.';
                }
                field("Last Test Result"; Rec."Last Test Result")
                {
                    StyleExpr = ResultStyle;
                    ToolTip = 'What PayU answered the last time.';
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(TestConnection)
            {
                Caption = 'Test Connection';
                Image = Link;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                ToolTip = 'Asks PayU for an access token with the details above.';

                trigger OnAction()
                var
                    PayUAuth: Codeunit "ARC PayU Auth";
                begin
                    Commit();
                    PayUAuth.TestConnection(Rec);
                    CurrPage.Update(false);
                    if Rec."Last Test OK" then
                        Message('Connection to PayU works.')
                    else
                        Message(Rec."Last Test Result");
                end;
            }
        }
    }

    var
        ClientSecretText: Text;
        ResultStyle: Text;
        SecretMask: Label '********', Locked = true;

    trigger OnOpenPage()
    begin
        Rec.Reset();
        if not Rec.Get() then begin
            Rec.Init();
            Rec.Insert();
        end;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        if Rec.HasClientSecret() then
            ClientSecretText := SecretMask
        else
            ClientSecretText := '';

        if Rec."Last Test At" = 0DT then
            ResultStyle := 'Standard'
        else
            if Rec."Last Test OK" then
                ResultStyle := 'Favorable'
            else
                ResultStyle := 'Unfavorable';
    end;
}