page 50195 "ARC PayU Events"
{
    Caption = 'PayU Events';
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = "ARC PayU Event";
    Editable = false;
    //InsertAllowed = true;
    SourceTableView = sorting("Entry No.") order(descending);
    //DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("Received At"; Rec."Received At") { ToolTip = 'When the event arrived.'; }
                field(Status; Rec.Status) { ToolTip = 'Where the event stands.'; }
                field("Review Reason"; Rec."Review Reason") { ToolTip = 'Why the event needs attention.'; }
                field("Merchant Reference"; Rec."Merchant Reference") { ToolTip = 'The reference used to find the invoice.'; }
                field(Amount; Rec.Amount) { ToolTip = 'Amount PayU reports.'; }
                field("Provider Status"; Rec."Provider Status") { ToolTip = 'The status PayU reported.'; }
                field("Provider Transaction ID"; Rec."Provider Transaction ID") { ToolTip = 'Your transaction ID sent to PayU.'; }
                field("Provider Payment ID"; Rec."Provider Payment ID") { ToolTip = 'PayU''s own payment ID.'; }
                field("Provider Verified"; Rec."Provider Verified") { ToolTip = 'Whether the service confirmed the event with PayU.'; }

                field("Journal Document No."; Rec."Journal Document No.") { ToolTip = 'The document number of the Cash Receipt Journal line created for this event.'; }
                field("Cust. Ledger Entry No."; Rec."Cust. Ledger Entry No.")

                {
                    ToolTip = 'The matched customer ledger entry. Select the number to open it.';

                    trigger OnDrillDown()
                    var
                        CustLedgerEntry: Record "Cust. Ledger Entry";
                    begin
                        if Rec."Cust. Ledger Entry No." = 0 then begin
                            Message('This event is not matched to an invoice yet.');
                            exit;
                        end;

                        CustLedgerEntry.SetRange("Entry No.", Rec."Cust. Ledger Entry No.");
                        if CustLedgerEntry.IsEmpty() then
                            Error('Customer ledger entry %1 could not be found.', Rec."Cust. Ledger Entry No.");

                        Page.Run(Page::"Customer Ledger Entries", CustLedgerEntry);
                    end;
                }

                field("Merchant ID"; Rec."Merchant ID") { ToolTip = 'The merchant ID PayU reports.'; }
                field("Currency Code"; Rec."Currency Code") { ToolTip = 'The currency of the payment.'; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ProcessNow)
            {
                Caption = 'Process Now';
                Image = Start;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                ToolTip = 'Checks all newly received events.';

                trigger OnAction()
                begin
                    Codeunit.Run(Codeunit::"ARC PayU Event Management");
                    CurrPage.Update(false);
                end;
            }
            action(Recheck)
            {
                Caption = 'Check Again';
                Image = Refresh;
                Enabled = CanRecheck;
                ToolTip = 'Checks the selected event again, for example after fixing the merchant reference on the invoice.';

                trigger OnAction()
                var
                    EventMgt: Codeunit "ARC PayU Event Management";
                begin
                    EventMgt.Recheck(Rec);
                    CurrPage.Update(false);
                end;
            }

            action(SendToJournal)
            {
                Caption = 'Send to Cash Receipt Journal';
                Image = PostBatch;
                Enabled = CanSend;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                ToolTip = 'Creates a Cash Receipt Journal line for each selected event that is ready to post. Finance reviews and posts the journal.';

                trigger OnAction()
                var

                    EventsToStage: Record "ARC PayU Event";
                    Poster: Codeunit "ARC PayU Journal Poster";
                    Staged: Integer;
                begin
                    CurrPage.SetSelectionFilter(EventsToStage);
                    EventsToStage.SetRange(Status, EventsToStage.Status::Ready);
                    if EventsToStage.IsEmpty() then begin
                        Message('Select at least one event with the status "Ready to post".');
                        exit;
                    end;

                    if not Confirm('Create %1 line(s) in the Cash Receipt Journal? Finance still reviews and posts them there.', false, EventsToStage.Count()) then
                        exit;

                    Staged := Poster.StageEvents(EventsToStage);
                    CurrPage.Update(false);
                    Message('%1 event(s) sent to the Cash Receipt Journal. Any that could not be sent moved to Needs review. See the Review Reason.', Staged);
                end;
            }
            action(OpenJournal)
            {
                Caption = 'Open Cash Receipt Journal';
                Image = Journals;
                Enabled = CanOpenJournal;
                ToolTip = 'Opens the Cash Receipt Journal to review and post the PayU receipts.';

                trigger OnAction()
                begin
                    Page.Run(Page::"Cash Receipt Journal");
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        Poster: Codeunit "ARC PayU Journal Poster";

    begin
        Poster.RefreshStatuses();
    end;

    trigger OnAfterGetCurrRecord()
    begin
        CanSend := Rec.Status = Rec.Status::Ready;
        CanRecheck := Rec.Status = Rec.Status::"Needs Review";
        CanOpenJournal := Rec.Status = Rec.Status::"In Journal";
    end;

    var
        CanSend: Boolean;
        CanRecheck: Boolean;
        CanOpenJournal: Boolean;
}