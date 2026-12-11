*** Settings ***
Documentation       Request Loan page: Apply the Loan on this page.

Resource            ../Resources/Common.resource

*** Variables ***
${REQUEST_LOAN_XPATH_LINK}            //a[text()='Request Loan']
${REQUEST_LOAN_TITLE_XPATH}           //h1[@class='title' and normalize-space(text())='Apply for a Loan']
${LOAN_AMOUNT_XPATH}                  //input[@id='amount']
${DOWN_PAYMENT_XPATH}                 //input[@id='downPayment']
${ACCOUNT_ID_DROPDOWN_XPATH}          //select[@id='fromAccountId']
${APPLY_BUTTON_XPATH}                 //input[@type='button' and @value='Apply Now']
${LOAN_PROCESSED_TITLE_XPATH}         //h1[@class='title' and normalize-space(text())='Loan Request Processed']
${LOAN_STATUS_XPATH}                  //td[@ID='loanStatus']
${LOAN_STATUS_MESSAGE_XPATH}          //div[@id='loanRequest${STATUS}']/p[1]
${LOAN_ACCOUNT_MESSAGE_XPATH}         //div[@id='loanRequestApproved']/p[2]/a
${STATUS}                             Approved

*** Keywords ***
Open Request Loan Page
    [Documentation]    Clicking on Request Loand Page link and Cheking if its opened.
    Wait Until Element Is Visible    ${REQUEST_LOAN_XPATH_LINK}
    Click Element    ${REQUEST_LOAN_XPATH_LINK}
    Wait Until Element Is Visible    ${REQUEST_LOAN_TITLE_XPATH}

Apply For A Loan
    [Documentation]    Applying for a Loan by giving input Loan Amount, Down Payment, Which Account.
    [Arguments]    ${Loan_Amount}    ${Down_Payment}    ${Account_Number}
    Input Text    ${LOAN_AMOUNT_XPATH}    ${Loan_Amount}
    Input Text    ${DOWN_PAYMENT_XPATH}    ${Down_Payment}
    Select From List By Value    ${ACCOUNT_ID_DROPDOWN_XPATH}    ${Account_Number}
    Click Element    ${APPLY_BUTTON_XPATH}

Loan Request Processed Status
    [Documentation]    Loann Approved or Denied Message Return
    Wait Until Element Is Visible    ${LOAN_PROCESSED_TITLE_XPATH}
    ${Actual_Status}=    Get Text    ${LOAN_STATUS_XPATH}
    IF    '${Actual_Status}' == 'Approved'
        ${Message}=    Get Text    ${LOAN_STATUS_MESSAGE_XPATH}
        ${Loan_Account}=    Get Text    ${LOAN_ACCOUNT_MESSAGE_XPATH}
    ELSE
        ${STATUS}=    Set Variable    Denied
        ${Message}=    Get Text    ${LOAN_STATUS_MESSAGE_XPATH}
        ${Loan_Account}=    Set Variable    None
    END
    @{Results}=    Create List    ${Actual_Status}    ${Message}    ${Loan_Account}
    RETURN    ${Results}

Loan Approved Message Check
    [Documentation]    Checking that Loan is Approved
    [Arguments]    @{Results}
    ${Status}=    Set Variable    ${Results}[0]
    ${Msg}=    Set Variable    ${Results}[1]
    ${Number}=    Set Variable    ${Results}[2]
    IF    '${Status}' == 'Approved'
        Log    Loan Approved Successfully
        Log    'Message=${Msg}'
        Log    'Loan Account Number=${Number}'
    ELSE
        Fail    Test Case Failed= ${Msg}
    END

Loan Denied Message Check
    [Documentation]    Checking that Loan is Denied
    [Arguments]    @{Results}
    ${Status}=    Set Variable    ${Results}[0]
    ${Msg}=    Set Variable    ${Results}[1]
    ${Number}=    Set Variable    ${Results}[2]
    IF    '${Status}' == 'Denied'
        Log    Loan Denied Successfully
        Log    'Message=${Msg}'
        Log    'Loan Account Number=${Number}'
    ELSE
        Fail    Test Case Failed= ${Msg}
    END