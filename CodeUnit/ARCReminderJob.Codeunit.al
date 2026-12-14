codeunit 50169 "ARC Reminder Job"
{
    // Entry point for the Job Queue.

    trigger OnRun()
    var
        ReminderMgt: Codeunit "ARC Reminder Management";
    begin
        ReminderMgt.RunReminders();
    end;
}