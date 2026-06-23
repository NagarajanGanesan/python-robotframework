*** Settings ***
Resource          ../../../resources/ui/ui_variables.resource
Resource          ../../../resources/ui/ui_keywords.resource
Suite Setup       Launch Browser
# Suite Teardown    Close All Browsers

*** Test Cases ***
PRIMARY_CLIENT TL Regression
    [Documentation]    PRIMARY_CLIENT Term Loan UI Regression reads CUSTOMER_ID / Mobile / Email
    ...                from Excel and runs the full TL flow for each row.

    Open Excel Document    ${EXCEL_PATH}    sheetname=${SHEET_NAME}

    ${customer_ids}=    Read Excel Column    1    sheet_name=${SHEET_NAME}    # Column A : CUSTOMER_ID
    ${mobile_nos}=      Read Excel Column    2    sheet_name=${SHEET_NAME}    # Column B : Mobile_No
    ${PAN_Nos}=         Read Excel Column    3    sheet_name=${SHEET_NAME}    # Column C : PAN Number

    ${total}=    Get Length    ${customer_ids}
    Log To Console    \nTotal customers found in Excel: ${total}

    FOR    ${i}    IN RANGE    0    ${total}

        ${customer_id}=    Get From List    ${customer_ids}    ${i}
        ${mobile_no}=      Get From List    ${mobile_nos}      ${i}
        ${PAN_Number}=     Get From List    ${PAN_Nos}         ${i}

        Log To Console    \nRunning → Customer ID: ${customer_id} | Mobile: ${mobile_no} | Email: ${PAN_Number}

        ${status}    ${result}=    Run Keyword And Ignore Error
        ...     PRIMARY_CLIENT TL Flow    ${customer_id}

        IF    '${status}' == 'FAIL'
            Run Keyword And Ignore Error    Force API Logout
            ELSE IF    "Customer already exists" in "${result}"
                Fail    Customer already exists for Customer ID: ${customer_id} | Error: ${result}
            ELSE
                Fail    Testcase failed for Customer ID: ${customer_id} | Error: ${result}
            END
        END

*** Keywords ***
Launch Browser
    [Documentation]    Fetch API credentials from DB, then open Chrome and navigate to the PRIMARY_CLIENT application.
    Fetch API Credentials
    Set Selenium Speed    value=0.05s
    Open Browser          ${UI_URL}    Chrome
    Maximize Browser Window

PRIMARY_CLIENT TL Flow
    [Documentation]    Executes the complete PRIMARY_CLIENT Term Loan UI flow for a single customer.
    ...                Each iteration starts with a fresh login so the new customer ID
    ...                gets a clean session.
    [Arguments]        ${customer_id}
    [Teardown]         UI Logout    ${customer_id}

    # Step 1 – Login
    UI Login

    # Step 2 – Customer Verification
    Customer Verification    ${customer_id}
    Enter OTP    ${LOGIN_OTP}
    Click Element    xpath://button[@type='submit']

    # Step 3 – Initiate Loan Application
    Apply TL Loan

    # Step 4 – Email OTP Verification
    Email Verification

    # Step 5 – Update Loan (purpose, etc.)
    Update Loan Application

    # Step 6 – Bank Account Integration
    Bank Integration

    # Step 7 – CAMS: Fetch → Opt MF → Pledge
    CAMS Fetch And OTP Verification
    CAMS Opt Mutual Funds
    CAMS Pledge

    # Step 8 – KFintech: Fetch → Opt MF → Pledge
    KFIN Fetch And OTP Verification
    KFIN Opt Mutual Funds
    KFIN Pledge

    # Step 9 – Checkout & Proceed
    Update Tenure and Interest

    # Step 10 – Digital Signature & Disbursement
    Digital Signature And Disbursement

    # Step 11 - E-Mandate
    E-Mandate

    Log To Console    Term Loan Disbursed Successfully! Customer ID: ${customer_id}

