codeunit 50166 "ARC Eligibility"
{
    // Checks, just before sending, whether a reminder is allowed for this invoice.

    procedure CheckEmailEligible(var CollectionEntry: Record "ARC Collection Entry"; var Reason: Text[100]): Boolean
    var
        ARCSetup: Record "ARC Setup";
        ContactPref: Record "ARC Contact Preference";
    begin
        Reason := '';

        if not ARCSetup.Get() then begin
            Reason := 'ARCollect Setup missing';
            exit(false);
        end;
        if ARCSetup."Company Paused" then begin
            Reason := 'Company paused';
            exit(false);
        end;
        if not ARCSetup."Email Enabled" then begin
            Reason := 'Email channel disabled';
            exit(false);
        end;
        if CollectionEntry.Status = CollectionEntry.Status::Closed then begin
            Reason := 'Entry closed';
            exit(false);
        end;

        CollectionEntry.CalcFields("Remaining Amount (LCY)");
        if CollectionEntry."Remaining Amount (LCY)" <= 0 then begin
            Reason := 'Nothing outstanding';
            exit(false);
        end;

        if CollectionEntry."Hold Type" <> CollectionEntry."Hold Type"::None then
            if (CollectionEntry."Hold Until" = 0D) or (CollectionEntry."Hold Until" >= Today()) then begin
                Reason := CopyStr('On hold: ' + Format(CollectionEntry."Hold Type"), 1, 100);
                exit(false);
            end;

        if ContactPref.Get(CollectionEntry."Customer No.") then begin
            if ContactPref."Do Not Contact" then begin
                Reason := 'Do not contact';
                exit(false);
            end;
            if ContactPref."Email Opt-Out" then begin
                Reason := 'Email opt-out';
                exit(false);
            end;
        end;

        if GetRecipientEmail(CollectionEntry."Customer No.") = '' then begin
            Reason := 'No email address';
            exit(false);
        end;

        exit(true);
    end;

    // Test address wins, then the billing email override, then the customer's email.
    // Billing email override first, then the customer's email.
    procedure GetRecipientEmail(CustomerNo: Code[20]): Text[80]
    var
        ContactPref: Record "ARC Contact Preference";
        Customer: Record Customer;
    begin
        if ContactPref.Get(CustomerNo) then
            if ContactPref."Billing Email" <> '' then
                exit(ContactPref."Billing Email");

        if Customer.Get(CustomerNo) then
            exit(Customer."E-Mail");

        exit('');
    end;

    procedure CheckMessageEligible(var CollectionEntry: Record "ARC Collection Entry"; Channel: Enum "ARC Channel"; Step: Integer; var Reason: Text[100]; var TemplateBlocked: Boolean): Boolean
    var
        ARCSetup: Record "ARC Setup";
        ContactPref: Record "ARC Contact Preference";
        Template: Record "ARC Message Template";
    begin
        Reason := '';
        TemplateBlocked := false;

        if not ARCSetup.Get() then begin
            Reason := 'ARCollect Setup missing';
            exit(false);
        end;
        if ARCSetup."Company Paused" then begin
            Reason := 'Company paused';
            exit(false);
        end;

        case Channel of
            Enum::"ARC Channel"::SMS:
                if not ARCSetup."SMS Enabled" then begin
                    Reason := 'SMS channel disabled';
                    exit(false);
                end;
            Enum::"ARC Channel"::WhatsApp:
                if not ARCSetup."WhatsApp Enabled" then begin
                    Reason := 'WhatsApp channel disabled';
                    exit(false);
                end;
            else begin
                Reason := 'Unsupported channel';
                exit(false);
            end;
        end;

        if CollectionEntry.Status = CollectionEntry.Status::Closed then begin
            Reason := 'Entry closed';
            exit(false);
        end;

        CollectionEntry.CalcFields("Remaining Amount (LCY)");
        if CollectionEntry."Remaining Amount (LCY)" <= 0 then begin
            Reason := 'Nothing outstanding';
            exit(false);
        end;

        if CollectionEntry."Hold Type" <> CollectionEntry."Hold Type"::None then
            if (CollectionEntry."Hold Until" = 0D) or (CollectionEntry."Hold Until" >= Today()) then begin
                Reason := CopyStr('On hold: ' + Format(CollectionEntry."Hold Type"), 1, 100);
                exit(false);
            end;

        if ContactPref.Get(CollectionEntry."Customer No.") then begin
            if ContactPref."Do Not Contact" then begin
                Reason := 'Do not contact';
                exit(false);
            end;
            if (Channel = Enum::"ARC Channel"::SMS) and ContactPref."SMS Opt-Out" then begin
                Reason := 'SMS opt-out';
                exit(false);
            end;
            if (Channel = Enum::"ARC Channel"::WhatsApp) and ContactPref."WhatsApp Opt-Out" then begin
                Reason := 'WhatsApp opt-out';
                exit(false);
            end;
        end;

        if GetRecipientPhone(CollectionEntry."Customer No.") = '' then begin
            Reason := 'No phone number';
            exit(false);
        end;

        if not Template.Get(Channel, Step) then begin
            Reason := 'No template for this step';
            exit(false);
        end;
        if Template.Status = Template.Status::Blocked then begin
            Reason := 'Template blocked';
            TemplateBlocked := true;
            exit(false);
        end;
        if Template.Status <> Template.Status::Approved then begin
            Reason := 'Template not approved';
            exit(false);
        end;

        exit(true);
    end;

    // Test number wins, then the preference override, then the customer's mobile, then phone.
    // Mobile override first, then the customer's mobile, then their phone.
    procedure GetRecipientPhone(CustomerNo: Code[20]): Text[30]
    var
        ContactPref: Record "ARC Contact Preference";
        Customer: Record Customer;
    begin
        if ContactPref.Get(CustomerNo) then
            if ContactPref."Mobile Phone No." <> '' then
                exit(ContactPref."Mobile Phone No.");

        if Customer.Get(CustomerNo) then begin
            if Customer."Mobile Phone No." <> '' then
                exit(Customer."Mobile Phone No.");
            exit(Customer."Phone No.");
        end;

        exit('');
    end;
}