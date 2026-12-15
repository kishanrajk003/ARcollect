codeunit 50168 "ARC Reminder Management"
{
    // Works out which reminder is due for each queue entry and sends it on every enabled channel.

    procedure RunReminders(): Integer
    var
        ARCSetup: Record "ARC Setup";
        CollectionEntry: Record "ARC Collection Entry";
        QueueMgt: Codeunit "ARC Queue Management";
        SentCount: Integer;
    begin
        if not ARCSetup.Get() then
            exit(0);
        if ARCSetup."Company Paused" then
            exit(0);
        if not (ARCSetup."Email Enabled" or ARCSetup."SMS Enabled" or ARCSetup."WhatsApp Enabled") then
            exit(0);
        if ARCSetup."Reminders Start Date" = 0D then
            Error('Set the Reminders Start Date in ARCollect Setup before sending reminders.');

        QueueMgt.RefreshQueue();

        CollectionEntry.SetFilter(Status, '<>%1', CollectionEntry.Status::Closed);
        if CollectionEntry.FindSet() then
            repeat
                if ARCSetup."Email Enabled" then
                    if ProcessEntry(CollectionEntry, ARCSetup, Enum::"ARC Channel"::Email) then
                        SentCount += 1;
                if ARCSetup."SMS Enabled" then
                    if ProcessEntry(CollectionEntry, ARCSetup, Enum::"ARC Channel"::SMS) then
                        SentCount += 1;
                if ARCSetup."WhatsApp Enabled" then
                    if ProcessEntry(CollectionEntry, ARCSetup, Enum::"ARC Channel"::WhatsApp) then
                        SentCount += 1;
            until CollectionEntry.Next() = 0;

        exit(SentCount);
    end;

    // Sends any due reminders for ONE queue entry, on every enabled channel.
    procedure RunForEntry(EntryNo: Integer): Integer
    var
        ARCSetup: Record "ARC Setup";
        CollectionEntry: Record "ARC Collection Entry";
        SentCount: Integer;
    begin
        if not ARCSetup.Get() then
            exit(0);
        if ARCSetup."Company Paused" then
            exit(0);
        if not (ARCSetup."Email Enabled" or ARCSetup."SMS Enabled" or ARCSetup."WhatsApp Enabled") then
            exit(0);
        if ARCSetup."Reminders Start Date" = 0D then
            Error('Set the Reminders Start Date in ARCollect Setup before sending reminders.');

        if not CollectionEntry.Get(EntryNo) then
            exit(0);
        if CollectionEntry.Status = CollectionEntry.Status::Closed then
            exit(0);

        if ARCSetup."Email Enabled" then
            if ProcessEntry(CollectionEntry, ARCSetup, Enum::"ARC Channel"::Email) then
                SentCount += 1;
        if ARCSetup."SMS Enabled" then
            if ProcessEntry(CollectionEntry, ARCSetup, Enum::"ARC Channel"::SMS) then
                SentCount += 1;
        if ARCSetup."WhatsApp Enabled" then
            if ProcessEntry(CollectionEntry, ARCSetup, Enum::"ARC Channel"::WhatsApp) then
                SentCount += 1;

        exit(SentCount);
    end;

    // Which reminder step is due for an invoice today (0 = none). Used by the preview.
    procedure GetDueStepForEntry(DueDate: Date): Integer
    var
        ARCSetup: Record "ARC Setup";
    begin
        if not ARCSetup.Get() then
            exit(0);
        exit(GetDueStep(DueDate, ARCSetup));
    end;

    // The same key ProcessEntry uses, so the preview can tell whether a reminder was already sent.
    procedure GetDispatchKey(EntryNo: Integer; Step: Integer; Channel: Enum "ARC Channel"): Code[50]
    begin
        exit(CopyStr('E' + Format(EntryNo, 0, 9) + '-S' + Format(Step, 0, 9) + '-' + GetChannelCode(Channel), 1, 50));
    end;

    local procedure ProcessEntry(var CollectionEntry: Record "ARC Collection Entry"; ARCSetup: Record "ARC Setup"; Channel: Enum "ARC Channel"): Boolean
    var
        Dispatch: Record "ARC Reminder Dispatch";
        Eligibility: Codeunit "ARC Eligibility";
        Step: Integer;
        DispatchKey: Code[50];
        Reason: Text[100];
        Eligible: Boolean;
        TemplateBlocked: Boolean;
        Success: Boolean;
    begin
        Step := GetDueStep(CollectionEntry."Due Date", ARCSetup);
        if Step = 0 then
            exit(false);

        DispatchKey := CopyStr(
            'E' + Format(CollectionEntry."Entry No.", 0, 9) + '-S' + Format(Step, 0, 9) + '-' + GetChannelCode(Channel),
            1, MaxStrLen(DispatchKey));

        if Dispatch.Get(DispatchKey) then begin
            if Dispatch.Status = Dispatch.Status::Sent then
                exit(false);
            if (Dispatch.Status = Dispatch.Status::Failed) and (Dispatch."Attempt Count" >= ARCSetup."Retry Cap") then
                exit(false);
        end else begin
            Dispatch.Init();
            Dispatch."Idempotency Key" := DispatchKey;
            Dispatch."Collection Entry No." := CollectionEntry."Entry No.";
            Dispatch."Cust. Ledger Entry No." := CollectionEntry."Cust. Ledger Entry No.";
            Dispatch."Customer No." := CollectionEntry."Customer No.";
            Dispatch."Document No." := CollectionEntry."Document No.";
            Dispatch."Step No." := Step;
            Dispatch.Channel := Channel;
            Dispatch.Status := Dispatch.Status::Pending;
            Dispatch.Insert();
        end;

        // Re-check everything right before sending. Skipped rows are re-checked on the next run.
        if Channel = Enum::"ARC Channel"::Email then
            Eligible := Eligibility.CheckEmailEligible(CollectionEntry, Reason)
        else
            Eligible := Eligibility.CheckMessageEligible(CollectionEntry, Channel, Step, Reason, TemplateBlocked);

        if Eligible then
            if ARCSetup."Require Payment Link" and (CollectionEntry."Payment Link URL" = '') then begin
                Eligible := false;
                Reason := 'No payment link';
            end;

        if not Eligible then begin
            Dispatch.Status := Dispatch.Status::Skipped;
            Dispatch."Skip Reason" := Reason;
            if TemplateBlocked then
                SetException(Dispatch, Dispatch."Exception Type"::"Template Blocked")
            else
                SetException(Dispatch, GetSkipException(Reason));
            Dispatch.Modify();
            Commit();
            exit(false);
        end;

        if Channel = Enum::"ARC Channel"::Email then
            Dispatch.Recipient := Eligibility.GetRecipientEmail(CollectionEntry."Customer No.")
        else
            Dispatch.Recipient := Eligibility.GetRecipientPhone(CollectionEntry."Customer No.");
        Dispatch."Skip Reason" := '';
        Dispatch.Status := Dispatch.Status::Pending;
        Dispatch."Attempt Count" += 1;
        Dispatch."Last Attempt At" := CurrentDateTime();
        Dispatch.Modify();
        Commit();

        if Channel = Enum::"ARC Channel"::Email then
            Success := Codeunit.Run(Codeunit::"ARC Email Sender", Dispatch)
        else
            Success := Codeunit.Run(Codeunit::"ARC Message Sender", Dispatch);

        if Success then begin
            Dispatch.Get(DispatchKey);
            Dispatch.Status := Dispatch.Status::Sent;
            Dispatch."Sent At" := CurrentDateTime();
            Dispatch."Last Error" := '';
            SetException(Dispatch, Dispatch."Exception Type"::None);
            Dispatch.Modify();
            LogFollowUp(Dispatch, 'Reminder sent', StrSubstNo('Step %1 sent by %2 to %3', Step, GetChannelCode(Channel), Dispatch.Recipient));
            MarkContacted(CollectionEntry."Entry No.");
            Commit();
            exit(true);
        end;

        Dispatch.Get(DispatchKey);
        Dispatch.Status := Dispatch.Status::Failed;
        Dispatch."Last Error" := CopyStr(GetLastErrorText(), 1, MaxStrLen(Dispatch."Last Error"));
        if Dispatch."Attempt Count" >= ARCSetup."Retry Cap" then
            SetException(Dispatch, Dispatch."Exception Type"::"Retries Exhausted")
        else
            SetException(Dispatch, Dispatch."Exception Type"::"Send Failed");
        Dispatch.Modify();
        LogFollowUp(Dispatch, 'Reminder failed', Dispatch."Last Error");
        Commit();
        exit(false);
    end;

    local procedure GetChannelCode(Channel: Enum "ARC Channel"): Text
    begin
        case Channel of
            Enum::"ARC Channel"::SMS:
                exit('SMS');
            Enum::"ARC Channel"::WhatsApp:
                exit('WHATSAPP');
            else
                exit('EMAIL');
        end;
    end;

    // Only the skips that finance can act on become exceptions.
    // Holds, opt-outs and a paused company are expected, so they are not exceptions.
    local procedure GetSkipException(Reason: Text[100]): Enum "ARC Exception Type"
    var
        ExceptionType: Enum "ARC Exception Type";
    begin
        if (Reason = 'No email address') or (Reason = 'No phone number') then
            exit(ExceptionType::"Invalid Contact");
        exit(ExceptionType::None);
    end;

    // A changed exception type reopens the item for review.
    local procedure SetException(var Dispatch: Record "ARC Reminder Dispatch"; NewType: Enum "ARC Exception Type")
    begin
        if Dispatch."Exception Type" = NewType then
            exit;

        Dispatch."Exception Type" := NewType;
        Dispatch.Reviewed := false;
        Dispatch."Reviewed By" := '';
        Dispatch."Reviewed At" := 0DT;
    end;

    // Returns the latest step (3, 2, 1) whose date has arrived and is on or after the start date. 0 = nothing due.
    local procedure GetDueStep(DueDate: Date; ARCSetup: Record "ARC Setup"): Integer
    var
        Step: Integer;
        ReminderDate: Date;
    begin
        if DueDate = 0D then
            exit(0);

        for Step := 3 downto 1 do begin
            ReminderDate := DueDate + GetOffset(ARCSetup, Step);
            if (Today() >= ReminderDate) and (ReminderDate >= ARCSetup."Reminders Start Date") then
                exit(Step);
        end;
        exit(0);
    end;

    local procedure GetOffset(ARCSetup: Record "ARC Setup"; Step: Integer): Integer
    begin
        case Step of
            1:
                exit(ARCSetup."Reminder 1 Offset");
            2:
                exit(ARCSetup."Reminder 2 Offset");
            else
                exit(ARCSetup."Reminder 3 Offset");
        end;
    end;

    local procedure LogFollowUp(Dispatch: Record "ARC Reminder Dispatch"; Result: Text[100]; Notes: Text)
    var
        FollowUpLog: Record "ARC Follow-up Log";
        NextLogNo: Integer;
    begin
        // Number the log entry ourselves so it never collides with existing rows.
        FollowUpLog.Reset();
        if FollowUpLog.FindLast() then
            NextLogNo := FollowUpLog."Entry No." + 1
        else
            NextLogNo := 1;

        FollowUpLog.Init();
        FollowUpLog."Entry No." := NextLogNo;
        FollowUpLog."Collection Entry No." := Dispatch."Collection Entry No.";
        FollowUpLog."Cust. Ledger Entry No." := Dispatch."Cust. Ledger Entry No.";
        FollowUpLog."Customer No." := Dispatch."Customer No.";
        FollowUpLog."Document No." := Dispatch."Document No.";
        FollowUpLog."Follow-up Type" := FollowUpLog."Follow-up Type"::Reminder;
        FollowUpLog.Channel := Dispatch.Channel;
        FollowUpLog.Result := Result;
        FollowUpLog.Notes := CopyStr(Notes, 1, MaxStrLen(FollowUpLog.Notes));
        FollowUpLog.Insert(true);
    end;

    local procedure MarkContacted(EntryNo: Integer)
    var
        CollectionEntry: Record "ARC Collection Entry";
    begin
        if CollectionEntry.Get(EntryNo) then begin
            CollectionEntry."Last Contact Date" := Today();
            if CollectionEntry.Status = CollectionEntry.Status::Open then
                CollectionEntry.Status := CollectionEntry.Status::"In Follow-up";
            CollectionEntry.Modify();
        end;
    end;
}