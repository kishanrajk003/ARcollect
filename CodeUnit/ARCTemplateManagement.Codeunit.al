codeunit 50182 "ARC Template Management"
{
    // Creates the starter templates and fills in the placeholders.

    procedure CreateDefaultTemplates()
    begin
        CreateIfMissing(Enum::"ARC Channel"::SMS, 1,
            'Dear {Customer}, invoice {Invoice} of {Amount} from {Merchant} is due on {DueDate}. Pay online: {PaymentLink}');
        CreateIfMissing(Enum::"ARC Channel"::SMS, 2,
            'Dear {Customer}, invoice {Invoice} of {Amount} from {Merchant} is due today ({DueDate}). Pay online: {PaymentLink}');
        CreateIfMissing(Enum::"ARC Channel"::SMS, 3,
            'Dear {Customer}, invoice {Invoice} of {Amount} from {Merchant} was due on {DueDate} and is now overdue. Pay online: {PaymentLink}');
        CreateIfMissing(Enum::"ARC Channel"::WhatsApp, 1,
            'Dear {Customer}, invoice {Invoice} of {Amount} from {Merchant} is due on {DueDate}. Pay online: {PaymentLink}');
        CreateIfMissing(Enum::"ARC Channel"::WhatsApp, 2,
            'Dear {Customer}, invoice {Invoice} of {Amount} from {Merchant} is due today ({DueDate}). Pay online: {PaymentLink}');
        CreateIfMissing(Enum::"ARC Channel"::WhatsApp, 3,
            'Dear {Customer}, invoice {Invoice} of {Amount} from {Merchant} was due on {DueDate} and is now overdue. Pay online: {PaymentLink}');
    end;

    local procedure CreateIfMissing(ChannelValue: Enum "ARC Channel"; Step: Integer; BodyText: Text)
    var
        Template: Record "ARC Message Template";
    begin
        if Template.Get(ChannelValue, Step) then
            exit;

        Template.Init();
        Template.Channel := ChannelValue;
        Template."Reminder Step" := Step;
        Template.Body := CopyStr(BodyText, 1, MaxStrLen(Template.Body));
        Template.Status := Template.Status::Draft;
        Template.Insert();
    end;

    procedure BuildMessageText(var CollectionEntry: Record "ARC Collection Entry"; Template: Record "ARC Message Template"): Text
    var
        CompanyInfo: Record "Company Information";
        GLSetup: Record "General Ledger Setup";
        Result: Text;
        AmountText: Text;
        DueDateText: Text;
    begin
        CollectionEntry.CalcFields("Remaining Amount (LCY)", "Customer Name");
        CompanyInfo.Get();
        GLSetup.Get();

        AmountText := GLSetup."LCY Code" + ' ' + Format(CollectionEntry."Remaining Amount (LCY)", 0, '<Precision,2:2><Standard Format,0>');
        DueDateText := Format(CollectionEntry."Due Date", 0, '<Day>-<Month Text,3>-<Year4>');

        Result := Template.Body;
        Result := Result.Replace('{Customer}', CollectionEntry."Customer Name");
        Result := Result.Replace('{Merchant}', CompanyInfo.Name);
        Result := Result.Replace('{Invoice}', CollectionEntry."Document No.");
        Result := Result.Replace('{Amount}', AmountText);
        Result := Result.Replace('{DueDate}', DueDateText);
        Result := Result.Replace('{PaymentLink}', CollectionEntry."Payment Link URL");
        exit(Result);
    end;
}