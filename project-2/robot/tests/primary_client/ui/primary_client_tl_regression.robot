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

