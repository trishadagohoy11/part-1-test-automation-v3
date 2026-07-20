*** Settings ***
Documentation    Keywords for both checkout steps: filling in shipping info,
...              validating the review totals, and confirming order completion.
Library          Browser
Library          String
Library          OperatingSystem
Resource         ../navigation/navigation_checkout_page.resource

*** Keywords ***
Fill Checkout Information
    [Arguments]    ${first name}    ${last name}    ${postal code}
    Fill Text    ${CHECKOUT INFO PAGE - FIRST NAME FIELD}    ${first name}
    Fill Text    ${CHECKOUT INFO PAGE - LAST NAME FIELD}    ${last name}
    Fill Text    ${CHECKOUT INFO PAGE - POSTAL CODE FIELD}    ${postal code}

Continue Checkout
    Click    ${CHECKOUT INFO PAGE - CONTINUE BUTTON}

Cancel Checkout
    Click    ${CHECKOUT INFO PAGE - CANCEL BUTTON}

Checkout Error Should Be
    [Arguments]    ${checkout error message}
    Get Text    ${CHECKOUT INFO PAGE - ERROR MESSAGE}    contains    ${checkout error message}

Checkout Total Should Match Items Plus Tax
    [Documentation]    Sanity check that the review page's own displayed
    ...                subtotal, tax, and total are internally consistent.
    ${item total} =    Get Text    ${CHECKOUT OVERVIEW PAGE - SUBTOTAL LABEL}
    ${item total} =    Remove String    ${item total}    Item total: $
    ${tax} =    Get Text    ${CHECKOUT OVERVIEW PAGE - TAX LABEL}
    ${tax} =    Remove String    ${tax}    Tax: $
    ${total} =    Get Text    ${CHECKOUT OVERVIEW PAGE - TOTAL LABEL}
    ${total} =    Remove String    ${total}    Total: $
    ${expected} =    Evaluate    round(${item total} + ${tax}, 2)
    Should Be Equal As Numbers    ${expected}    ${total}

Finish Checkout
    Click    ${CHECKOUT OVERVIEW PAGE - FINISH BUTTON}

Checkout Should Be Complete
    Get Url    contains    checkout-complete.html
    Get Text    ${CHECKOUT COMPLETE PAGE - HEADER}    contains    Thank you for your order!

Generate PDF Order
    Click    ${CHECKOUT COMPLETE PAGE - GENERATE PDF BUTTON}

Download PDF Order
    ${download promise} =    Promise To Wait For Download
    Generate PDF Order
    ${download}=    Wait For    ${download promise}
    RETURN    ${download}[saveAs]

PDF Order Should Be Downloaded
    [Arguments]    ${file path}
    File Should Exist    ${file path}