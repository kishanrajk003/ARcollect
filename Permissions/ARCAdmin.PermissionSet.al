permissionset 50156 "ARC Admin"
{
    Assignable = true;
    Caption = 'ARCollect Admin';

    Permissions =
        report "ARC Aged Balances" = X,
        page "ARC Follow-up FactBox" = X,
        codeunit "ARC Invoice Actions" = X,
        tabledata "Sales Invoice Header" = R,
        tabledata "ARC Message Template" = RIMD,
        page "ARC Message Templates" = X,
        codeunit "ARC Template Management" = X,
        codeunit "ARC Message Sender" = X,
        codeunit "ARC Log Only Provider" = X,
        codeunit "ARC Follow-up Management" = X,
        page "ARC Follow-up Dialog" = X,
        page "ARC Reminder Exceptions" = X,
        codeunit "ARC Exception Management" = X,
        tabledata "ARC Setup" = RIMD,
        //tabledata "ARC Collection Entry" = RIMD,
        tabledata "ARC Follow-up Log" = RIMD,
        tabledata "ARC Reminder Dispatch" = RIMD,
        tabledata "ARC Contact Preference" = RIMD,
        codeunit "ARC Queue Management" = X,
        codeunit "ARC Eligibility" = X,
        codeunit "ARC Email Sender" = X,
        codeunit "ARC Reminder Management" = X,
        codeunit "ARC Reminder Job" = X,
        page "ARC Setup" = X,
        page "ARC Collections Queue" = X,
        page "ARC Reminder Dispatches" = X,
        page "ARC Follow-up Log" = X,
        page "ARC Contact Preferences" = X,
        tabledata "Cust. Ledger Entry" = R,
        tabledata "Detailed Cust. Ledg. Entry" = R,
        tabledata Customer = R,
        tabledata "G/L Account" = R,
        tabledata "Gen. Journal Template" = R,
        tabledata "Gen. Journal Batch" = R,
        tabledata "User Setup" = R,
        tabledata "Company Information" = R,
        tabledata "General Ledger Setup" = R;
}