permissionset 50196 "ARC Service"
{
    Assignable = true;
    Caption = 'ARCollect Integration Service';

    Permissions =
        tabledata "ARC PayU Event" = RI,
        page "ARC PayU Events API" = X;
}