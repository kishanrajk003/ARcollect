permissionset 50157 "ARC Collector"
{
    Assignable = true;
    Caption = 'ARCollect Collector';

    Permissions =
        codeunit "ARC Reminder Preview" = X,
        page "ARC Reminder Preview" = X,
        page "ARC Follow-up FactBox" = X,
        codeunit "ARC Invoice Actions" = X,
        tabledata "Sales Invoice Header" = R,
        tabledata "ARC Message Template" = R,
        page "ARC Message Templates" = X,
        codeunit "ARC Template Management" = X,
        codeunit "ARC Message Sender" = X,
        codeunit "ARC Log Only Provider" = X,
        codeunit "ARC Follow-up Management" = X,
        page "ARC Follow-up Dialog" = X,
        tabledata "ARC Setup" = R,
        //tabledata "ARC Collection Entry" = RIM,
        tabledata "ARC Follow-up Log" = RI,
        tabledata "ARC Reminder Dispatch" = RIM,
        tabledata "ARC Contact Preference" = RIM,
        codeunit "ARC Queue Management" = X,
        codeunit "ARC Eligibility" = X,
        codeunit "ARC Email Sender" = X,
        codeunit "ARC Reminder Management" = X,
        page "ARC Collections Queue" = X,
        page "ARC Reminder Dispatches" = X,
        page "ARC Follow-up Log" = X,
        page "ARC Contact Preferences" = X,
        tabledata "Cust. Ledger Entry" = R,
        tabledata "Detailed Cust. Ledg. Entry" = R,
        tabledata Customer = R,
        tabledata "User Setup" = R,
        tabledata "Company Information" = R,
        tabledata "General Ledger Setup" = R;
}