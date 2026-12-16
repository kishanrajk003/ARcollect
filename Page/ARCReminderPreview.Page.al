page 50191 "ARC Reminder Preview"
{
    Caption = 'Reminder Preview';
    PageType = NavigatePage;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(InvoiceText; InvoiceText)
            {
                Caption = 'Invoice';
                Editable = false;
                ToolTip = 'The invoice this reminder is for.';
            }
            field(EmailStatus; EmailStatus)
            {
                Caption = 'Status';
                Editable = false;
                StyleExpr = EmailStyle;
                ToolTip = 'Whether this email would be sent, and why not if it would not.';
            }
            field(EmailTo; EmailTo)
            {
                Caption = 'To';
                Editable = false;
                Visible = EmailHasContent;
                ToolTip = 'The address the email would go to.';
            }
            field(EmailSubject; EmailSubject)
            {
                Caption = 'Subject';
                Editable = false;
                Visible = EmailHasContent;
                ToolTip = 'The email subject.';
            }
            field(EmailBody; EmailBody)
            {
                Caption = 'Message';
                Editable = false;
                MultiLine = true;
                RowSpan = 15;
                Visible = EmailHasContent;
                ToolTip = 'The email text.';
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(SendAction)
            {
                ApplicationArea = All;
                Caption = 'Send';
                Image = NextRecord;
                InFooterBar = true;
                Visible = SendMode;
                Enabled = CanSend;
                ToolTip = 'Sends the reminder shown above.';

                trigger OnAction()
                begin
                    Confirmed := true;
                    CurrPage.Close();
                end;
            }
            action(CancelAction)
            {
                ApplicationArea = All;
                Caption = 'Cancel';
                Image = Cancel;
                InFooterBar = true;
                Visible = SendMode;
                ToolTip = 'Closes without sending.';

                trigger OnAction()
                begin
                    CurrPage.Close();
                end;
            }
            action(CloseAction)
            {
                ApplicationArea = All;
                Caption = 'Close';
                Image = Close;
                InFooterBar = true;
                Visible = PreviewOnly;
                ToolTip = 'Closes the preview. Nothing is sent.';

                trigger OnAction()
                begin
                    CurrPage.Close();
                end;
            }
        }
    }

    var
        EntryNo: Integer;
        SendMode: Boolean;
        PreviewOnly: Boolean;
        CanSend: Boolean;
        Confirmed: Boolean;
        InvoiceText: Text;
        EmailStatus: Text;
        EmailTo: Text;
        EmailSubject: Text;
        EmailBody: Text;
        EmailStyle: Text;
        EmailWillSend: Boolean;
        EmailHasContent: Boolean;
        SmsWillSend: Boolean;
        WhatsAppWillSend: Boolean;

    procedure Setup(NewEntryNo: Integer; NewSendMode: Boolean)
    begin
        EntryNo := NewEntryNo;
        SendMode := NewSendMode;
        PreviewOnly := not NewSendMode;
    end;

    procedure AnyWillSend(): Boolean
    begin
        exit(EmailWillSend or SmsWillSend or WhatsAppWillSend);
    end;

    procedure SendConfirmed(): Boolean
    begin
        exit(Confirmed);
    end;

    trigger OnOpenPage()
    var
        CollectionEntry: Record "ARC Collection Entry";
        Preview: Codeunit "ARC Reminder Preview";
        SmsStatus: Text;
        SmsTo: Text;
        SmsBody: Text;
        WhatsAppStatus: Text;
        WhatsAppTo: Text;
        WhatsAppBody: Text;
        Ignored: Text;
    begin
        Confirmed := false;
        if not CollectionEntry.Get(EntryNo) then
            Error('This invoice was not found in the collections queue.');
        CollectionEntry.CalcFields("Customer Name", "Remaining Amount (LCY)");

        InvoiceText := StrSubstNo('%1 - %2 (remaining %3)', CollectionEntry."Document No.", CollectionEntry."Customer Name", Format(CollectionEntry."Remaining Amount (LCY)", 0, '<Precision,2:2><Standard Format,0>'));

        Preview.GetChannelPreview(CollectionEntry, Enum::"ARC Channel"::Email, EmailStatus, EmailTo, EmailSubject, EmailBody, EmailWillSend);
        EmailHasContent := EmailBody <> '';
        if EmailWillSend then
            EmailStyle := 'Favorable'
        else
            EmailStyle := 'Attention';

        // SMS and WhatsApp are not shown, but are still worked out so Send knows what will go out.
        Preview.GetChannelPreview(CollectionEntry, Enum::"ARC Channel"::SMS, SmsStatus, SmsTo, Ignored, SmsBody, SmsWillSend);
        Preview.GetChannelPreview(CollectionEntry, Enum::"ARC Channel"::WhatsApp, WhatsAppStatus, WhatsAppTo, Ignored, WhatsAppBody, WhatsAppWillSend);

        CanSend := AnyWillSend();
    end;
}