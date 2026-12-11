*** Settings ***
Documentation            Loan Requests Testcases.

Resource            ../Resources/AccountsOverview.resource
Resource            ../Resources/BillPay.resource
Resource            ../Resources/Common.resource
Resource            ../Resources/HomeAndLogin.resource
Resource            ../Resources/Register.resource
Resource            ../Resources/Flows.resource
Resource            ../Resources/FindTransactions.resource
Resource            ../Resources/OpenNewAccount.resource
Resource            ../Resources/RequestLoan.resource
Resource            ../Resources/TransferFunds.resource

Suite Setup         Open ParaBank
Test Setup          Start From Logged Out Home Page
Test Teardown       Log Out
Suite Teardown      Close All Browsers

Test Tags           e2eLoan

*** Variables ***
${ROW_ID}                       3


*** Test Cases ***
Request Loan Approved
    [Documentation]    Giving inputs so Loan is Approved.
    [Tags]    LoanApproved
    Register And Login With New Credentials    ${ROW_ID}
    @{Accounts}=    Accounts Overview Should List Accounts    1
    ${Primary_Account}=    Set Variable    ${Accounts}[0]
    Open Request Loan Page
    Apply For A Loan    100    10    ${Primary_Account}
    @{Results}=    Loan Request Processed Status
    Loan Approved Message Check    @{Results}

Request Loan Denied
    [Documentation]    Giving inputs so Loan is Denied.
    [Tags]    LoanDenied
    Register And Login With New Credentials    ${ROW_ID}
    @{Accounts}=    Accounts Overview Should List Accounts    1
    ${Primary_Account}=    Set Variable    ${Accounts}[0]
    Open Request Loan Page
    Apply For A Loan    1000    10    ${Primary_Account}
    @{Results}=    Loan Request Processed Status
    Loan Denied Message Check    @{Results}