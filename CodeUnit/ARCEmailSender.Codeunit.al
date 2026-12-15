codeunit 50167 "ARC Email Sender"
{
    // Builds and sends one reminder email. Run with Codeunit.Run so that an error
    // here is caught by the caller and recorded, instead of stopping everything.
    // The Build procedures are also used by the reminder preview.
    TableNo = "ARC Reminder Dispatch";

    trigger OnRun()
    begin
        SendReminderEmail(Rec);
    end;

    local procedure SendReminderEmail(Dispatch: Record "ARC Reminder Dispatch")
    var
        CollectionEntry: Record "ARC Collection Entry";
        EmailMessage: Codeunit "Email Message";
        Email: Codeunit Email;
        Subject: Text;
        Body: Text;
    begin
        CollectionEntry.Get(Dispatch."Collection Entry No.");
        Subject := BuildSubject(CollectionEntry);
        Body := BuildHtmlBody(CollectionEntry, Dispatch."Step No.");

        EmailMessage.Create(Dispatch.Recipient, Subject, Body, true);
        if not Email.Send(EmailMessage, Enum::"Email Scenario"::Default) then
            Error('The email could not be sent. See the Email Outbox for the reason.');
    end;

    procedure BuildSubject(var CollectionEntry: Record "ARC Collection Entry"): Text
    var
        CompanyInfo: Record "Company Information";
    begin
        CompanyInfo.Get();
        exit(StrSubstNo('Payment reminder: invoice %1 from %2', CollectionEntry."Document No.", CompanyInfo.Name));
    end;

    procedure BuildHtmlBody(var CollectionEntry: Record "ARC Collection Entry"; Step: Integer): Text
    var
        CompanyInfo: Record "Company Information";
        GLSetup: Record "General Ledger Setup";
        PayLinkHtml: Text;
    begin
        CollectionEntry.CalcFields("Remaining Amount (LCY)", "Customer Name");
        CompanyInfo.Get();
        GLSetup.Get();

        // Only add the payment link block when this invoice has a link.
        PayLinkHtml := '';
        if CollectionEntry."Payment Link URL" <> '' then
            PayLinkHtml := StrSubstNo('<p><a href="%1">Pay online now</a></p>', Escape(CollectionEntry."Payment Link URL"));

        exit(StrSubstNo(
            '<p>Dear %1,</p><p>%2</p><p><b>Invoice:</b> %3<br><b>Due date:</b> %4<br><b>Outstanding amount:</b> %5 %6</p>%8<p>If you have already paid, please ignore this message.</p><p>Thank you,<br>%7</p>',
            Escape(CollectionEntry."Customer Name"),
            GetIntro(Step),
            Escape(CollectionEntry."Document No."),
            GetDueDateText(CollectionEntry),
            GLSetup."LCY Code",
            GetAmountText(CollectionEntry),
            Escape(CompanyInfo.Name),
            PayLinkHtml));
    end;

    // The same message as plain text, for the preview screen.
    procedure BuildPlainText(var CollectionEntry: Record "ARC Collection Entry"; Step: Integer): Text
    var
        CompanyInfo: Record "Company Information";
        GLSetup: Record "General Ledger Setup";
        NewLine: Text[2];
        Result: Text;
    begin
        CollectionEntry.CalcFields("Remaining Amount (LCY)", "Customer Name");
        CompanyInfo.Get();
        GLSetup.Get();

        NewLine[1] := 13;
        NewLine[2] := 10;

        Result := StrSubstNo('Dear %1,', CollectionEntry."Customer Name") + NewLine + NewLine;
        Result += GetIntro(Step) + NewLine + NewLine;
        Result += StrSubstNo('Invoice: %1', CollectionEntry."Document No.") + NewLine;
        Result += StrSubstNo('Due date: %1', GetDueDateText(CollectionEntry)) + NewLine;
        Result += StrSubstNo('Outstanding amount: %1 %2', GLSetup."LCY Code", GetAmountText(CollectionEntry)) + NewLine + NewLine;
        if CollectionEntry."Payment Link URL" <> '' then
            Result += StrSubstNo('Pay online now: %1', CollectionEntry."Payment Link URL") + NewLine + NewLine;
        Result += 'If you have already paid, please ignore this message.' + NewLine + NewLine;
        Result += 'Thank you,' + NewLine + CompanyInfo.Name;
        exit(Result);
    end;

    local procedure GetAmountText(var CollectionEntry: Record "ARC Collection Entry"): Text
    begin
        exit(Format(CollectionEntry."Remaining Amount (LCY)", 0, '<Precision,2:2><Standard Format,0>'));
    end;

    local procedure GetDueDateText(var CollectionEntry: Record "ARC Collection Entry"): Text
    begin
        exit(Format(CollectionEntry."Due Date", 0, '<Day>-<Month Text,3>-<Year4>'));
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