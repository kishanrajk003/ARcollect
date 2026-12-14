page 50176 "ARC Follow-up Dialog"
{
    Caption = 'Add Follow-up';
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "ARC Follow-up Log";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'Details';

                field(InvoiceInfo; InvoiceInfoText)
                {
                    Caption = 'Invoice';
                    Editable = false;
                    ToolTip = 'The invoice and customer this follow-up is for.';
                }
                field(TypeInfo; TypeText)
                {
                    Caption = 'Follow-up type';
                    Editable = false;
                    ToolTip = 'The kind of follow-up being recorded.';
                }
                field(Channel; Rec.Channel)
                {
                    ToolTip = 'How you contacted the customer, for example Phone.';
                }
            }
            group(PromiseGroup)
            {
                Caption = 'Promise to pay';
                Visible = IsPromise;

                field("Promise Date"; Rec."Promise Date")
                {
                    ShowMandatory = true;
                    ToolTip = 'The date the customer promised to pay. Reminders pause until then.';
                }
                field("Promise Amount"; Rec."Promise Amount")
                {
                    ToolTip = 'The amount the customer promised to pay.';
                }
            }
            group(DisputeGroup)
            {
                Caption = 'Dispute';
                Visible = IsDispute;

                field("Dispute Reason"; Rec."Dispute Reason")
                {
                    ShowMandatory = true;
                    ToolTip = 'Why the customer disputes the invoice. Reminders stop until the hold is released.';
                }
            }
            group(CallbackGroup)
            {
                Caption = 'Callback';
                Visible = IsCallback;

                field("Callback Date"; Rec."Callback Date")
                {
                    ShowMandatory = true;
                    ToolTip = 'The date the callback is due.';
                }
                field("Callback Owner"; Rec."Callback Owner")
                {
                    ToolTip = 'Who will make the callback.';
                }
            }
            group(NotesGroup)
            {
                Caption = 'Notes';

                field(Notes; Rec.Notes)
                {
                    MultiLine = true;
                    ToolTip = 'Anything worth remembering about this contact.';
                }
            }
        }
    }

    var
        GlobalType: Enum "ARC Follow-up Type";
        DefaultAmount: Decimal;
        InvoiceInfoText: Text;
        TypeText: Text;
        IsPromise: Boolean;
        IsDispute: Boolean;
        IsCallback: Boolean;

    procedure Setup(DocumentNo: Code[20]; CustomerName: Text; RemainingAmount: Decimal; FollowUpType: Enum "ARC Follow-up Type")
    begin
        GlobalType := FollowUpType;
        DefaultAmount := RemainingAmount;
        InvoiceInfoText := StrSubstNo('%1 - %2', DocumentNo, CustomerName);
        TypeText := Format(FollowUpType);
    end;

    procedure GetEntered(var Entered: Record "ARC Follow-up Log")
    begin
        Rec.Reset();
        if Rec.FindFirst() then
            Entered := Rec;
    end;

    trigger OnOpenPage()
    begin
        IsPromise := GlobalType = GlobalType::Promise;
        IsDispute := GlobalType = GlobalType::Dispute;
        IsCallback := GlobalType = GlobalType::Callback;

        Rec.Init();
        Rec."Follow-up Type" := GlobalType;
        Rec.Channel := Rec.Channel::Phone;
        if IsPromise then begin
            Rec."Promise Date" := CalcDate('<+7D>', Today());
            Rec."Promise Amount" := DefaultAmount;
        end;
        if IsCallback then begin
            Rec."Callback Date" := CalcDate('<+1D>', Today());
            Rec."Callback Owner" := CopyStr(UserId(), 1, MaxStrLen(Rec."Callback Owner"));
        end;
        Rec.Insert();
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        if CloseAction <> Action::OK then
            exit(true);

        if IsPromise then begin
            if Rec."Promise Date" = 0D then
                Error('Enter the date the customer promised to pay.');
            if Rec."Promise Date" < Today() then
                Error('The promise date cannot be in the past.');
        end;
        if IsDispute then
            if Rec."Dispute Reason" = '' then
                Error('Enter the reason for the dispute.');
        if IsCallback then begin
            if Rec."Callback Date" = 0D then
                Error('Enter the date for the callback.');
            if Rec."Callback Date" < Today() then
                Error('The callback date cannot be in the past.');
        end;

        exit(true);
    end;
}