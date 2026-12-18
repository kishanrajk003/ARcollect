codeunit 50190 "ARC Reminder Preview"
{
    // Works out what a reminder would look like for one invoice and one channel, without sending anything.

    procedure GetChannelPreview(var CollectionEntry: Record "ARC Collection Entry"; Channel: Enum "ARC Channel"; var StatusText: Text; var Recipient: Text; var Subject: Text; var BodyText: Text; var WillSend: Boolean)
    var
        ARCSetup: Record "ARC Setup";
        Dispatch: Record "ARC Reminder Dispatch";
        Template: Record "ARC Message Template";
        Eligibility: Codeunit "ARC Eligibility";
        ReminderMgt: Codeunit "ARC Reminder Management";
        EmailSender: Codeunit "ARC Email Sender";
        TemplateMgt: Codeunit "ARC Template Management";
        Step: Integer;
        Reason: Text[100];
        Eligible: Boolean;
        TemplateBlocked: Boolean;
        AlreadyDone: Boolean;
        DispatchKey: Code[50];
    begin
        StatusText := '';
        Recipient := '';
        Subject := '';
        BodyText := '';
        WillSend := false;

        if not ARCSetup.Get() then begin
            StatusText := 'ARCollect Setup is missing.';
            exit;
        end;

        if not IsChannelEnabled(ARCSetup, Channel) then begin
            StatusText := StrSubstNo('%1 is switched off in ARCollect Setup.', Format(Channel));
            exit;
        end;

        Step := ReminderMgt.GetDueStepForEntry(CollectionEntry."Due Date");
        if Step = 0 then begin
            StatusText := 'No reminder is due yet for this invoice. Today is outside its reminder schedule, or the reminder date is before the Reminders Start Date.';
            exit;
        end;

        // Content
        if Channel = Enum::"ARC Channel"::Email then begin
            Subject := EmailSender.BuildSubject(CollectionEntry);
            BodyText := EmailSender.BuildPlainText(CollectionEntry, Step);
            Recipient := Eligibility.GetRecipientEmail(CollectionEntry."Customer No.");
        end else begin
            Recipient := Eligibility.GetRecipientPhone(CollectionEntry."Customer No.");
            if Template.Get(Channel, Step) then
                BodyText := TemplateMgt.BuildMessageText(CollectionEntry, Template)
            else
                BodyText := 'There is no template for this step.';
        end;

        // Has this reminder already been handled?
        DispatchKey := ReminderMgt.GetDispatchKey(CollectionEntry."Entry No.", Step, Channel);
        if Dispatch.Get(DispatchKey) then begin
            if Dispatch.Status = Dispatch.Status::Sent then begin
                StatusText := StrSubstNo('Already sent on %1. To send it again, use Reset for Resend on the Reminder Dispatches page.', Format(Dispatch."Sent At"));
                AlreadyDone := true;
            end else
                if (Dispatch.Status = Dispatch.Status::Failed) and (Dispatch."Attempt Count" >= ARCSetup."Retry Cap") then begin
                    StatusText := StrSubstNo('Failed %1 time(s) and the retry cap is reached. Use Retry Send on the Reminder Exceptions page.', Dispatch."Attempt Count");
                    AlreadyDone := true;
                end;
        end;
        if AlreadyDone then
            exit;

        // Would it be skipped?
        if Channel = Enum::"ARC Channel"::Email then
            Eligible := Eligibility.CheckEmailEligible(CollectionEntry, Reason)
        else
            Eligible := Eligibility.CheckMessageEligible(CollectionEntry, Channel, Step, Reason, TemplateBlocked);

        if Eligible and ARCSetup."Require Payment Link" and (CollectionEntry."Payment Link URL" = '') then begin
            Eligible := false;
            Reason := 'No payment link';
        end;

        if Eligible then begin
            StatusText := StrSubstNo('Ready to send (reminder step %1).', Step);
            WillSend := true;
        end else
            StatusText := 'Will be skipped: ' + Reason;
    end;

    local procedure IsChannelEnabled(ARCSetup: Record "ARC Setup"; Channel: Enum "ARC Channel"): Boolean
    begin
        case Channel of
            Enum::"ARC Channel"::Email:
                exit(ARCSetup."Email Enabled");
            Enum::"ARC Channel"::SMS:
                exit(ARCSetup."SMS Enabled");
            Enum::"ARC Channel"::WhatsApp:
                exit(ARCSetup."WhatsApp Enabled");
        end;
        exit(false);
    end;
}