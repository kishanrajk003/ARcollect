codeunit 50183 "ARC Message Sender"
{
    // Builds and sends one SMS or WhatsApp reminder through the chosen provider.
    // Run with Codeunit.Run so that an error is caught by the caller and recorded.
    TableNo = "ARC Reminder Dispatch";

    trigger OnRun()
    begin
        SendMessage(Rec);
    end;

    local procedure SendMessage(var Dispatch: Record "ARC Reminder Dispatch")
    var
        CollectionEntry: Record "ARC Collection Entry";
        Template: Record "ARC Message Template";
        ARCSetup: Record "ARC Setup";
        TemplateMgt: Codeunit "ARC Template Management";
        MessageProvider: Interface "ARC Message Provider";
        MessageText: Text;
        ProviderMessageId: Text;
        ErrorText: Text;
    begin
        CollectionEntry.Get(Dispatch."Collection Entry No.");
        Template.Get(Dispatch.Channel, Dispatch."Step No.");
        ARCSetup.Get();

        MessageText := TemplateMgt.BuildMessageText(CollectionEntry, Template);

        MessageProvider := ARCSetup."Messaging Provider";
        if not MessageProvider.SendMessage(Dispatch.Recipient, Template."Provider Template ID", MessageText, ProviderMessageId, ErrorText) then begin
            if ErrorText = '' then
                ErrorText := 'The provider rejected the message.';
            Error(ErrorText);
        end;

        Dispatch."Provider Message ID" := CopyStr(ProviderMessageId, 1, MaxStrLen(Dispatch."Provider Message ID"));
        Dispatch.Modify();
    end;
}