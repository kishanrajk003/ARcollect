table 50198 "ARC PayU Setup"
{
    Caption = 'PayU Setup';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Primary Key"; Code[10])
        {
            Caption = 'Primary Key';
        }
        field(10; Environment; Enum "ARC PayU Environment")
        {
            Caption = 'Environment';

            trigger OnValidate()
            begin
                ClearTestResult();
            end;
        }
        field(11; "Merchant ID"; Text[30])
        {
            Caption = 'Merchant ID';

            trigger OnValidate()
            begin
                "Merchant ID" := DelChr("Merchant ID", '<>', ' ');
                ClearTestResult();
            end;
        }
        field(12; "Client ID"; Text[100])
        {
            Caption = 'Client ID';

            trigger OnValidate()
            begin
                "Client ID" := DelChr("Client ID", '<>', ' ');
                ClearTestResult();
            end;
        }
        field(13; "Client Secret Ref"; Guid)
        {
            Caption = 'Client Secret Reference';
            Editable = false;
        }
        field(20; "Link Expiry Days"; Integer)
        {
            Caption = 'Link Expiry (days)';
            InitValue = 7;
            MinValue = 1;
        }
        field(21; "Allow Partial Payment"; Boolean)
        {
            Caption = 'Allow Partial Payment';
            InitValue = true;
        }
        field(30; "Last Test At"; DateTime)
        {
            Caption = 'Last Connection Test';
            Editable = false;
        }
        field(31; "Last Test OK"; Boolean)
        {
            Caption = 'Last Test Succeeded';
            Editable = false;
        }
        field(32; "Last Test Result"; Text[250])
        {
            Caption = 'Last Test Result';
            Editable = false;
        }

        // field(40; "PayU Mode"; Enum "ARC PayU Mode")
        // {
        //     Caption = 'PayU Mode';

        //     trigger OnValidate()
        //     var
        //         PayUAuth: Codeunit "ARC PayU Auth";
        //     begin
        //         if "PayU Mode" = "PayU Mode"::Integrated then
        //             PayUAuth.CheckConfigured();
        //     end;
        // }
    }

    keys
    {
        key(PK; "Primary Key")
        {
            Clustered = true;
        }
    }

    var
        MissingErr: Label 'Enter the %1 on the PayU Setup page first.', Comment = '%1 = field name';

    trigger OnDelete()
    begin
        DeleteClientSecret();
    end;

    procedure SetClientSecret(NewSecret: SecretText)
    begin
        if IsNullGuid("Client Secret Ref") then
            "Client Secret Ref" := CreateGuid();
        IsolatedStorage.Set(SecretKey(), NewSecret, DataScope::Company);
        ClearTestResult();
    end;

    procedure GetClientSecret() Secret: SecretText
    begin
        if IsNullGuid("Client Secret Ref") then
            exit;
        if not IsolatedStorage.Get(SecretKey(), DataScope::Company, Secret) then
            Clear(Secret);
    end;

    procedure HasClientSecret(): Boolean
    begin
        if IsNullGuid("Client Secret Ref") then
            exit(false);
        exit(IsolatedStorage.Contains(SecretKey(), DataScope::Company));
    end;

    procedure DeleteClientSecret()
    begin
        if IsNullGuid("Client Secret Ref") then
            exit;
        if IsolatedStorage.Contains(SecretKey(), DataScope::Company) then
            IsolatedStorage.Delete(SecretKey(), DataScope::Company);
        ClearTestResult();
    end;

    procedure ClearTestResult()
    begin
        "Last Test At" := 0DT;
        "Last Test OK" := false;
        "Last Test Result" := '';
    end;

    procedure IsConfigured(): Boolean
    begin
        exit(("Merchant ID" <> '') and ("Client ID" <> '') and HasClientSecret());
    end;

    procedure TestConfigured()
    begin
        if "Merchant ID" = '' then
            Error(MissingErr, FieldCaption("Merchant ID"));
        if "Client ID" = '' then
            Error(MissingErr, FieldCaption("Client ID"));
        if not HasClientSecret() then
            Error(MissingErr, 'Client Secret');
    end;

    local procedure SecretKey(): Text
    begin
        exit(Format("Client Secret Ref", 0, 4));
    end;
}