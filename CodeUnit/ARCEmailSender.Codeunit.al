codeunit 50167 "ARC Email Sender"
{
    // Builds and sends one reminder email. Run with Codeunit.Run so that an error
    // here is caught by the caller and recorded, instead of stopping everything.
    TableNo = "ARC Reminder Dispatch";

    trigger OnRun()
    begin
        SendReminderEmail(Rec);
    end;

    local procedure SendReminderEmail(Dispatch: Record "ARC Reminder Dispatch")
    var
        CollectionEntry: Record "ARC Collection Entry";
        CompanyInfo: Record "Company Information";
        GLSetup: Record "General Ledger Setup";
        EmailMessage: Codeunit "Email Message";
        Email: Codeunit Email;
        Subject: Text;
        Body: Text;
        AmountText: Text;
        DueDateText: Text;
        PayLinkHtml: Text;
    begin
        CollectionEntry.Get(Dispatch."Collection Entry No.");
        CollectionEntry.CalcFields("Remaining Amount (LCY)", "Customer Name");
        CompanyInfo.Get();
        GLSetup.Get();

        AmountText := Format(CollectionEntry."Remaining Amount (LCY)", 0, '<Precision,2:2><Standard Format,0>');
        DueDateText := Format(CollectionEntry."Due Date", 0, '<Day>-<Month Text,3>-<Year4>');

        Subject := StrSubstNo('Payment reminder: invoice %1 from %2', Dispatch."Document No.", CompanyInfo.Name);

        // Only add the payment link block when this invoice has a link.
        PayLinkHtml := '';
        if CollectionEntry."Payment Link URL" <> '' then
            PayLinkHtml := StrSubstNo('<p><a href="%1">Pay online now</a></p>', Escape(CollectionEntry."Payment Link URL"));

        Body := StrSubstNo(
            '<p>Dear %1,</p><p>%2</p><p><b>Invoice:</b> %3<br><b>Due date:</b> %4<br><b>Outstanding amount:</b> %5 %6</p>%8<p>If you have already paid, please ignore this message.</p><p>Thank you,<br>%7</p>',
            Escape(CollectionEntry."Customer Name"),
            GetIntro(Dispatch."Step No."),
            Escape(Dispatch."Document No."),
            DueDateText,
            GLSetup."LCY Code",
            AmountText,
            Escape(CompanyInfo.Name),
            PayLinkHtml);

        EmailMessage.Create(Dispatch.Recipient, Subject, Body, true);
        if not Email.Send(EmailMessage, Enum::"Email Scenario"::Default) then
            Error('The email could not be sent. See the Email Outbox for the reason.');
    end;

    local procedure GetIntro(Step: Integer): Text
    begin
        case Step of
            1:
                exit('This is a friendly reminder that the invoice below will be due soon.');
            2:
                exit('This is a reminder that the invoice below is due today.');
            else
                exit('Our records show that the invoice below is now overdue. We would appreciate your payment.');
        end;
    end;

    local procedure Escape(Value: Text): Text
    begin
        exit(Value.Replace('&', '&amp;').Replace('<', '&lt;').Replace('>', '&gt;'));
    end;
}