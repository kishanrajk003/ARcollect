interface "ARC Message Provider"
{
    procedure SendMessage(Phone: Text; ProviderTemplateId: Text; MessageText: Text; var ProviderMessageId: Text; var ErrorText: Text): Boolean;
}