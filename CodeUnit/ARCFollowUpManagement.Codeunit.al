codeunit 50177 "ARC Follow-up Management"
{
    // Records manual follow-ups (promise, dispute, callback, note) and applies their effect on the queue entry.

    procedure AddFollowUp(var CollectionEntry: Record "ARC Collection Entry"; FollowUpType: Enum "ARC Follow-up Type")
    var
        FollowUpDialog: Page "ARC Follow-up Dialog";
        Entered: Record "ARC Follow-up Log";
        Log: Record "ARC Follow-up Log";
    begin
        if CollectionEntry."Entry No." = 0 then
            exit;

        CollectionEntry.CalcFields("Remaining Amount (LCY)", "Customer Name");
        FollowUpDialog.Setup(
            CollectionEntry."Document No.", CollectionEntry."Customer Name",
            CollectionEntry."Remaining Amount (LCY)", FollowUpType);

        if FollowUpDialog.RunModal() <> Action::OK then
            exit;

        FollowUpDialog.GetEntered(Entered);

        Log.Init();
        BaseFields(Log, CollectionEntry, FollowUpType);
        Log.Channel := Entered.Channel;
        Log.Notes := Entered.Notes;

        case FollowUpType of
            FollowUpType::Promise:
                begin
                    Log."Promise Date" := Entered."Promise Date";
                    Log."Promise Amount" := Entered."Promise Amount";
                    Log.Result := CopyStr(StrSubstNo('Promise to pay by %1', Format(Entered."Promise Date")), 1, MaxStrLen(Log.Result));
                    CollectionEntry."Hold Type" := CollectionEntry."Hold Type"::"Promise to Pay";
                    CollectionEntry."Hold Until" := Entered."Promise Date";
                    TouchContact(CollectionEntry);
                end;
            FollowUpType::Dispute:
                begin
                    Log."Dispute Reason" := Entered."Dispute Reason";
                    Log.Result := 'Dispute logged';
                    CollectionEntry."Hold Type" := CollectionEntry."Hold Type"::Dispute;
                    CollectionEntry."Hold Until" := 0D;
                    TouchContact(CollectionEntry);
                end;
            FollowUpType::Callback:
                begin
                    Log."Callback Date" := Entered."Callback Date";
                    Log."Callback Owner" := Entered."Callback Owner";
                    Log.Result := CopyStr(StrSubstNo('Callback requested for %1', Format(Entered."Callback Date")), 1, MaxStrLen(Log.Result));
                    CollectionEntry."Next Action" := CopyStr('Callback: ' + Entered."Callback Owner", 1, MaxStrLen(CollectionEntry."Next Action"));
                    CollectionEntry."Next Action Date" := Entered."Callback Date";
                    TouchContact(CollectionEntry);
                end;
            else
                Log.Result := 'Note added';
        end;

        InsertLog(Log);
        CollectionEntry.Modify();
    end;

    procedure ReleaseHold(var CollectionEntry: Record "ARC Collection Entry")
    var
        Log: Record "ARC Follow-up Log";
        OldHold: Text;
    begin
        if CollectionEntry."Entry No." = 0 then
            exit;

        if CollectionEntry."Hold Type" = CollectionEntry."Hold Type"::None then begin
            Message('There is no hold on invoice %1.', CollectionEntry."Document No.");
            exit;
        end;

        OldHold := Format(CollectionEntry."Hold Type");
        if not Confirm('Release the %1 hold on invoice %2? Reminders will resume.', false, OldHold, CollectionEntry."Document No.") then
            exit;

        Log.Init();
        BaseFields(Log, CollectionEntry, Log."Follow-up Type"::Note);
        Log.Channel := Log.Channel::Other;
        Log.Result := 'Hold released';
        Log.Notes := CopyStr(StrSubstNo('%1 hold released', OldHold), 1, MaxStrLen(Log.Notes));
        InsertLog(Log);

        CollectionEntry."Hold Type" := CollectionEntry."Hold Type"::None;
        CollectionEntry."Hold Until" := 0D;
        CollectionEntry.Modify();
    end;

    // Records a system-generated note, such as "invoice reopened".
    procedure LogSystemNote(CollectionEntry: Record "ARC Collection Entry"; ResultText: Text; NotesText: Text)
    var
        Log: Record "ARC Follow-up Log";
    begin
        Log.Init();
        BaseFields(Log, CollectionEntry, Log."Follow-up Type"::Note);
        Log.Channel := Log.Channel::Other;
        Log.Result := CopyStr(ResultText, 1, MaxStrLen(Log.Result));
        Log.Notes := CopyStr(NotesText, 1, MaxStrLen(Log.Notes));
        InsertLog(Log);
    end;

    local procedure BaseFields(var Log: Record "ARC Follow-up Log"; CollectionEntry: Record "ARC Collection Entry"; FollowUpType: Enum "ARC Follow-up Type")
    begin
        Log."Collection Entry No." := CollectionEntry."Entry No.";
        Log."Cust. Ledger Entry No." := CollectionEntry."Cust. Ledger Entry No.";
        Log."Customer No." := CollectionEntry."Customer No.";
        Log."Document No." := CollectionEntry."Document No.";
        Log."Follow-up Type" := FollowUpType;
    end;

    local procedure TouchContact(var CollectionEntry: Record "ARC Collection Entry")
    begin
        CollectionEntry."Last Contact Date" := Today();
        if CollectionEntry.Status = CollectionEntry.Status::Open then
            CollectionEntry.Status := CollectionEntry.Status::"In Follow-up";
    end;

    // Numbers the entry itself so it never collides with existing rows.
    local procedure InsertLog(var Log: Record "ARC Follow-up Log")
    var
        LastLog: Record "ARC Follow-up Log";
    begin
        if LastLog.FindLast() then
            Log."Entry No." := LastLog."Entry No." + 1
        else
            Log."Entry No." := 1;
        Log.Insert(true);
    end;
}