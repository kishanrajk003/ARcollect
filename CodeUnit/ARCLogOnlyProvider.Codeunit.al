codeunit 50180 "ARC Log Only Provider" implements "ARC Message Provider"
{
    // Pretends to send. Nothing leaves Business Central. Used to test the pipeline
    // before a real SMS or WhatsApp provider is connected.

    procedure SendMessage(Phone: Text; ProviderTemplateId: Text; MessageText: Text; var ProviderMessageId: Text; var ErrorText: Text): Boolean
    begin
        ProviderMessageId := 'SIMULATED-' + Format(CurrentDateTime(), 0, 9);
        ErrorText := '';
        exit(true);
    end;
}