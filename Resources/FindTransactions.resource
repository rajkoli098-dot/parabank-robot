*** Settings ***
Documentation        Contains Find Transactions Page all the Operations/Keywords

Resource             ../Resources/Common.resource
Resource             ../Resources/Flows.resource

*** Variables ***
${FIND_TRANSACTION_LINK_XPATH}        //a[text()='Find Transactions']
${FIND_TRANSACTION_TITLE_XPATH}       //h1[@class='title' and contains(text(),'Find Transactions')]
${DROPDOWN_ACCOUNT_XPATH}             //select[@id='accountId']
${DROPDOWN_OPTIONS_ACCOUNT_XPATH}     //select[@id='accountId']/option
${INPUT_SEARCH_AMOUNT_XPATH}          //input[@id='amount']
${FIND_BY_AMOUNT_BUTTON_XPATH}        //button[@id='findByAmount']
${TRANSACTION_RESULTS_TITLE_XPATH}    //h1[@class='title' and contains(text(),'Transaction Results')]
${TRANSACTION_ROWS_XPATH}             //tbody[@id='transactionBody']/tr
${TRANSACTION_DETAILS_LINKS_XPATH}    //tbody[@id='transactionBody']/tr/td[2]/a
${TRANSACTION_DETAILS_TITLE_XPATH}    //h1[@class='title' and contains(text(),'Transaction Details')]
${FIELD_NAMES_XPATH}                  //tr/td[1]/b
${FIELD_VALUES_XPATH}                 //tr/td[2]

*** Keywords ***
Click On Find Transactions Link
    [Documentation]    Clicks on 'Find Transactions' link.
    Wait Until Element Is Visible    ${FIND_TRANSACTION_LINK_XPATH}
    Click Element    ${FIND_TRANSACTION_LINK_XPATH}
    Wait Until Element Is Visible    ${FIND_TRANSACTION_TITLE_XPATH}

Select An Account
    [Documentation]    Select An Account for Find The Transactions of that Account.
    [Arguments]    ${Account}
    Wait Until Element Is Visible    ${DROPDOWN_OPTIONS_ACCOUNT_XPATH}
    Select From List By Value    ${DROPDOWN_ACCOUNT_XPATH}        ${Account}



Find Transactions By Amount
    [Documentation]    Search transactions by amount and return all transaction details as a list of dictionaries.
    [Arguments]    ${Amount}
    Wait Until Element Is Visible    ${INPUT_SEARCH_AMOUNT_XPATH}
    Input Text    ${INPUT_SEARCH_AMOUNT_XPATH}    ${Amount}
    Click Element    ${FIND_BY_AMOUNT_BUTTON_XPATH}
    Wait Until Element Is Visible    ${TRANSACTION_RESULTS_TITLE_XPATH}
    @{Transaction_Links}=    Get WebElements    ${TRANSACTION_DETAILS_LINKS_XPATH}
    ${Link_Count}=    Get Length    ${Transaction_Links}
    Should Be True    ${Link_Count} > 0    No transactions found for amount: ${Amount}
    RETURN    ${Transaction_Links}

Get All Transaction Details
    [Documentation]    Extract details of all matching transactions.
    [Arguments]    ${Transaction_Links}
    @{Transactions}=    Create List
    FOR    ${OBJ}    IN    @{Transaction_Links}
        Click Element    ${OBJ}
        &{Details}=    Get Transaction Details
        Append To List    ${Transactions}    ${Details}
        Go Back
        Wait Until Element Is Visible    ${TRANSACTION_RESULTS_TITLE_XPATH}
    END
    RETURN    ${Transactions}


Get Transaction Details
    [Documentation]    Extract field names and values into a dictionary.
    Wait Until Element Is Visible    ${FIELD_NAMES_XPATH}
    @{Fields}=    Get WebElements    ${FIELD_NAMES_XPATH}
    @{Values}=    Get WebElements    ${FIELD_VALUES_XPATH}
    Should Be Equal As Integers    ${Fields.__len__()}    ${Values.__len__()}
    &{Details}=    Create Dictionary
    FOR    ${Field}    ${Value}    IN ZIP    ${Fields}    ${Values}
        ${Name}=    Get Text    ${Field}
        ${Value}=    Get Text    ${Value}
        Set To Dictionary    ${Details}    ${Name}    ${Value}
    END
    RETURN    ${Details}


Transaction Information And Validation
    [Documentation]    Checking Each Transaction Amount and Date for a Validations.
    [Arguments]    ${Transactions_Details}    ${Expected_Amount}
    ${Current_Date}=    Get Current Date    result_format=%m-%d-%Y
    ${Expected_Amount}=    Convert To Integer    ${Expected_Amount}
    FOR    ${Transaction}    IN    @{Transactions_Details}
        ${ID}=        Get From Dictionary    ${Transaction}    Transaction ID:
        ${Date}=      Get From Dictionary    ${Transaction}    Date:
        ${Amount}=    Get From Dictionary    ${Transaction}    Amount:
        ${Actual_Amount}=    Remove String    ${Amount}    $
        ${Actual_Amount}=    Convert To Integer    ${Actual_Amount}
        IF    $Date == $Current_Date and ${Actual_Amount} == ${Expected_Amount}
            Log    For a Transaction ID:${ID}, Date:${Date} and Amount:${Amount} Validated Succesfully!
        END
    END
