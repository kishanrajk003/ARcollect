codeunit 50199 "ARC PayU Auth"
{
    var
        NotSetUpErr: Label 'PayU is not set up yet. Open PayU Setup and enter the merchant details first.';

    procedure CheckConfigured()
    var
        PayUSetup: Record "ARC PayU Setup";
    begin
        if not PayUSetup.Get() then
            Error(NotSetUpErr);
        PayUSetup.TestConfigured();
    end;

    procedure GetAuthUrl(Environment: Enum "ARC PayU Environment"): Text
    begin
        if Environment = Environment::Production then
            exit('https://accounts.payu.in/oauth/token');
        exit('https://uat-accounts.payu.in/oauth/token');
    end;

    procedure GetApiBaseUrl(Environment: Enum "ARC PayU Environment"): Text
    begin
        if Environment = Environment::Production then
            exit('https://oneapi.payu.in');
        exit('https://uatoneapi.payu.in');
    end;

    procedure TestConnection(var PayUSetup: Record "ARC PayU Setup")
    var
        Success: Boolean;
        ErrorText: Text;
        ExpiresIn: Integer;
    begin
        PayUSetup.TestConfigured();

        Success := RequestToken(PayUSetup, ErrorText, ExpiresIn);

        PayUSetup."Last Test At" := CurrentDateTime();
        PayUSetup."Last Test OK" := Success;
        if Success then
            PayUSetup."Last Test Result" := CopyStr(StrSubstNo('Connected. PayU issued an access token valid for %1 seconds.', ExpiresIn), 1, MaxStrLen(PayUSetup."Last Test Result"))
        else
            PayUSetup."Last Test Result" := CopyStr(ErrorText, 1, MaxStrLen(PayUSetup."Last Test Result"));
        PayUSetup.Modify();
    end;

    local procedure RequestToken(PayUSetup: Record "ARC PayU Setup"; var ErrorText: Text; var ExpiresIn: Integer): Boolean
    var
        Client: HttpClient;
        Content: HttpContent;
        Headers: HttpHeaders;
        Response: HttpResponseMessage;
        UriHelper: Codeunit Uri;
        Body: SecretText;
        ResponseText: Text;
        Json: JsonObject;
        Token: JsonToken;
    begin
        Body := SecretStrSubstNo('client_id=%1&client_secret=%2&grant_type=client_credentials&scope=%3',
            UriHelper.EscapeDataString(PayUSetup."Client ID"),
            PayUSetup.GetClientSecret(),
            UriHelper.EscapeDataString('create_payment_links update_payment_links read_payment_links'));

        Content.WriteFrom(Body);
        Content.GetHeaders(Headers);
        Headers.Remove('Content-Type');
        Headers.Add('Content-Type', 'application/x-www-form-urlencoded');

        Client.Timeout(30000);
        if not Client.Post(GetAuthUrl(PayUSetup.Environment), Content, Response) then begin
            ErrorText := 'Could not reach PayU. Check the internet connection and that HTTP requests are allowed for this extension.';
            exit(false);
        end;

        Response.Content().ReadAs(ResponseText);
        if not Json.ReadFrom(ResponseText) then begin
            ErrorText := StrSubstNo('PayU returned an unexpected response (HTTP %1).', Response.HttpStatusCode());
            exit(false);
        end;

        if not Response.IsSuccessStatusCode() then begin
            ErrorText := GetJsonText(Json, 'error_description');
            if ErrorText = '' then
                ErrorText := GetJsonText(Json, 'error');
            if ErrorText = '' then
                ErrorText := StrSubstNo('PayU rejected the request (HTTP %1).', Response.HttpStatusCode());
            exit(false);
        end;

        if not Json.Get('access_token', Token) then begin
            ErrorText := 'PayU did not return an access token.';
            exit(false);
        end;

        if Json.Get('expires_in', Token) then
            if Token.IsValue() then
                ExpiresIn := Token.AsValue().AsInteger();
        exit(true);
    end;

    local procedure GetJsonText(Json: JsonObject; PropertyName: Text): Text
    var
        Token: JsonToken;
    begin
        if Json.Get(PropertyName, Token) then
            if Token.IsValue() then
                exit(Token.AsValue().AsText());
        exit('');
    end;
}