codeunit 50194 "ARC PayU Event Management"
{
    trigger OnRun()
    begin
        ProcessReceived();
    end;

    procedure ProcessReceived()
    var
        PayUEvent: Record "ARC PayU Event";
        Poster: Codeunit "ARC PayU Journal Poster";
    begin
        // Every pass moves the record out of "Received", so this loop always ends.
        PayUEvent.SetRange(Status, PayUEvent.Status::Received);
        while PayUEvent.FindFirst() do
            EvaluateEvent(PayUEvent);

        Poster.RefreshStatuses();
    end;

    procedure Recheck(var PayUEvent: Record "ARC PayU Event")
    begin
        if PayUEvent.Status <> PayUEvent.Status::"Needs Review" then
            Error('Only events that need review can be checked again.');
        PayUEvent.Status := PayUEvent.Status::Received;
        PayUEvent."Review Reason" := '';
        PayUEvent.Modify();
        EvaluateEvent(PayUEvent);
    end;

    local procedure EvaluateEvent(var PayUEvent: Record "ARC PayU Event")
    var
        PayUSetup: Record "ARC PayU Setup";
        GLSetup: Record "General Ledger Setup";
        CollectionEntry: Record "ARC Collection Entry";
        Remaining: Decimal;
    begin
        // 1. Is this event for this company's merchant at all?
        if not PayUSetup.Get() or (PayUSetup."Merchant ID" = '') or (PayUEvent."Merchant ID" <> PayUSetup."Merchant ID") then begin
            SetResult(PayUEvent, PayUEvent.Status::Rejected, 'The merchant ID does not match the PayU setup for this company.');
            exit;
        end;

        // 2. Only successful payments matter.
        if LowerCase(PayUEvent."Provider Status") <> 'success' then begin
            SetResult(PayUEvent, PayUEvent.Status::Ignored, StrSubstNo('PayU status is "%1", so there is no payment to record.', PayUEvent."Provider Status"));
            exit;
        end;

        // 3. The service must have verified the event with PayU.
        if not PayUEvent."Provider Verified" then begin
            SetResult(PayUEvent, PayUEvent.Status::"Needs Review", 'The integration service did not verify this event with PayU.');
            exit;
        end;

        // 4. Currency must be the company currency.
        GLSetup.Get();
        if UpperCase(PayUEvent."Currency Code") <> UpperCase(GLSetup."LCY Code") then begin
            SetResult(PayUEvent, PayUEvent.Status::"Needs Review", StrSubstNo('Currency "%1" does not match the company currency "%2".', PayUEvent."Currency Code", GLSetup."LCY Code"));
            exit;
        end;

        // 5. Find the invoice by merchant reference.
        if PayUEvent."Merchant Reference" = '' then begin
            SetResult(PayUEvent, PayUEvent.Status::"Needs Review", 'The event has no merchant reference.');
            exit;
        end;
        CollectionEntry.SetRange("Merchant Reference", PayUEvent."Merchant Reference");
        case CollectionEntry.Count() of
            0:
                begin
                    SetResult(PayUEvent, PayUEvent.Status::"Needs Review", 'No invoice has this merchant reference.');
                    exit;
                end;
            1:
                CollectionEntry.FindFirst();
            else begin
                SetResult(PayUEvent, PayUEvent.Status::"Needs Review", 'More than one invoice has this merchant reference.');
                exit;
            end;
        end;

        PayUEvent."Collection Entry No." := CollectionEntry."Entry No.";
        PayUEvent."Cust. Ledger Entry No." := CollectionEntry."Cust. Ledger Entry No.";

        // 6. Is the invoice still open, and is the amount sensible?
        CollectionEntry.CalcFields("Remaining Amount (LCY)");
        Remaining := CollectionEntry."Remaining Amount (LCY)";
        if (CollectionEntry.Status = CollectionEntry.Status::Closed) or (Remaining <= 0) then begin
            SetResult(PayUEvent, PayUEvent.Status::"Needs Review", 'The invoice is already settled. This may be a duplicate or a payment on an old link.');
            exit;
        end;
        if PayUEvent.Amount > Remaining + 0.005 then begin
            SetResult(PayUEvent, PayUEvent.Status::"Needs Review", StrSubstNo('Overpayment: PayU received %1 but only %2 is outstanding.', Format(PayUEvent.Amount, 0, '<Precision,2:2><Standard Format,0>'), Format(Remaining, 0, '<Precision,2:2><Standard Format,0>')));
            exit;
        end;

        // A partial payment is fine and is posted at the verified amount.
        SetResult(PayUEvent, PayUEvent.Status::Ready, '');
    end;

    local procedure SetResult(var PayUEvent: Record "ARC PayU Event"; NewStatus: Enum "ARC PayU Event Status"; Reason: Text)
    begin
        PayUEvent.Status := NewStatus;
        PayUEvent."Review Reason" := CopyStr(Reason, 1, MaxStrLen(PayUEvent."Review Reason"));
        PayUEvent.Modify();
    end;
}