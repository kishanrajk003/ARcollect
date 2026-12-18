page 50194 "ARC PayU Events API"
{
    PageType = API;
    APIPublisher = 'arcollect';
    APIGroup = 'payments';
    APIVersion = 'v1.0';
    EntityName = 'payuEvent';
    EntitySetName = 'payuEvents';
    EntityCaption = 'PayU Event';
    EntitySetCaption = 'PayU Events';
    SourceTable = "ARC PayU Event";
    ODataKeyFields = SystemId;
    DelayedInsert = true;
    InsertAllowed = true;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field(id; Rec.SystemId)
                {
                    Caption = 'Id';
                    Editable = false;
                }
                field(providerTransactionId; Rec."Provider Transaction ID")
                {
                    Caption = 'Provider Transaction ID';
                }
                field(providerPaymentId; Rec."Provider Payment ID")
                {
                    Caption = 'Provider Payment ID';
                }
                field(providerStatus; Rec."Provider Status")
                {
                    Caption = 'Provider Status';
                }
                field(merchantId; Rec."Merchant ID")
                {
                    Caption = 'Merchant ID';
                }
                field(merchantReference; Rec."Merchant Reference")
                {
                    Caption = 'Merchant Reference';
                }
                field(amount; Rec.Amount)
                {
                    Caption = 'Amount';
                }
                field(currencyCode; Rec."Currency Code")
                {
                    Caption = 'Currency Code';
                }
                field(providerVerified; Rec."Provider Verified")
                {
                    Caption = 'Provider Verified';
                }
                field(status; Rec.Status)
                {
                    Caption = 'Status';
                    Editable = false;
                }
                field(reviewReason; Rec."Review Reason")
                {
                    Caption = 'Review Reason';
                    Editable = false;
                }
                field(receivedAt; Rec."Received At")
                {
                    Caption = 'Received At';
                    Editable = false;
                }
            }
        }
    }
}