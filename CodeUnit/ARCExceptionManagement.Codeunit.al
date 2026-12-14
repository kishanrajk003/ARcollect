codeunit 50174 "ARC Exception Management"
{
    // Helpers for the finance exceptions queue.

    procedure CountOpenExceptions(): Integer
    var
        Dispatch: Record "ARC Reminder Dispatch";
    begin
        Dispatch.SetFilter("Exception Type", '<>%1', Dispatch."Exception Type"::None);
        Dispatch.SetRange(Reviewed, false);
        exit(Dispatch.Count());
    end;

    procedure ShowNotificationIfAny()
    var
        Notification: Notification;
        OpenCount: Integer;
    begin
        OpenCount := CountOpenExceptions();
        if OpenCount = 0 then
            exit;

        Notification.Scope := NotificationScope::LocalScope;
        Notification.Message(StrSubstNo('%1 reminder exception(s) need attention.', OpenCount));
        Notification.AddAction('Review', Codeunit::"ARC Exception Management", 'OpenExceptionsPage');
        Notification.Send();
    end;

    procedure OpenExceptionsPage(Notification: Notification)
    begin
        Page.Run(Page::"ARC Reminder Exceptions");
    end;

    procedure MarkReviewed(var Dispatch: Record "ARC Reminder Dispatch")
    begin
        if Dispatch.FindSet(true) then
            repeat
                Dispatch.Reviewed := true;
                Dispatch."Reviewed By" := CopyStr(UserId(), 1, MaxStrLen(Dispatch."Reviewed By"));
                Dispatch."Reviewed At" := CurrentDateTime();
                Dispatch.Modify();
            until Dispatch.Next() = 0;
    end;

    // Gives the reminder a fresh set of attempts. It is picked up on the next reminder run.
    procedure ResetForRetry(var Dispatch: Record "ARC Reminder Dispatch")
    begin
        if Dispatch.FindSet(true) then
            repeat
                if Dispatch.Status <> Dispatch.Status::Sent then begin
                    Dispatch.Status := Dispatch.Status::Pending;
                    Dispatch."Attempt Count" := 0;
                    Dispatch."Last Error" := '';
                    Dispatch."Skip Reason" := '';
                    Dispatch."Exception Type" := Dispatch."Exception Type"::None;
                    Dispatch.Reviewed := false;
                    Dispatch.Modify();
                end;
            until Dispatch.Next() = 0;
    end;
}