permissionset 50196 "ARC Service"
{
    Assignable = true;
    Caption = 'ARCollect Integration Service';

    Permissions =
        table "ARC PayU Event" = X,
        tabledata "ARC PayU Event" = RI,
        page "ARC PayU Events API" = X;
    //codeunit "Use Case Event Handling" = X;
}