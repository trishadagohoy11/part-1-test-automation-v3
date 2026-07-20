*** Settings ***
Documentation    End-to-end Swag Labs shopping flow: log in, add every
...              documented product to the cart, complete checkout, download
...              invoice, and log out.
...              Includes two negative tests - a locked-out account failing at
...              login, and checkout blocking submission when a required field
...              is missing.
Library          Browser
Resource         ../../Resources/ui/keywords/keywords_login_page.resource
Resource         ../../Resources/ui/keywords/keywords_inventory_page.resource
Resource         ../../Resources/ui/keywords/keywords_cart_page.resource
Resource         ../../Resources/ui/keywords/keywords_checkout_page.resource
Resource         ../../Resources/ui/keywords/keywords_accounts.resource

Suite Setup      Run Keywords    Open Test Browser    AND    Accounts Data Should Match Documented Credentials
Suite Teardown   Close Test Browser
Test Setup       Start New Session
Test Teardown    End Session

Test Tags        ui

*** Test Cases ***
Validate That A Standard User Can Log In, Add All Items, And Complete Checkout
    [Documentation]    Happy path: the full shopping flow end to end.
    [Tags]    happy_path
    Login To Sauce Demo Web App    standard_user    secret_sauce
    Should Be Redirected To The Home Page
    @{product names} =    Get Documented Product Names
    FOR    ${product name}    IN    @{product names}
        Add Product To Cart    ${product name}
    END
    ${expected count} =    Get Length    ${product names}
    ${expected count} =    Convert To String    ${expected count}
    Cart Badge Should Show    ${expected count}
    Go To Cart
    FOR    ${product name}    IN    @{product names}
        Cart Should Contain    ${product name}
    END
    Begin Checkout
    Fill Checkout Information    Trisha    Dagohoy    2500
    Continue Checkout
    Checkout Total Should Match Items Plus Tax
    Finish Checkout
    Checkout Should Be Complete
    ${pdf path} =    Download PDF Order
    PDF Order Should Be Downloaded    ${pdf path}
    Log Out Of Sauce Demo Web App

Validate That A Locked Out User Cannot Log In
    [Documentation]    Negative test: saucedemo.com deliberately blocks this
    ...                account at the very first step.
    [Tags]    negative_test
    Login To Sauce Demo Web App    locked_out_user    secret_sauce
    Login Error Should Be    Epic sadface: Sorry, this user has been locked out.

Validate That Checkout Is Blocked When Postal Code Is Missing
    [Documentation]    Negative test: a required field left blank should surface
    ...                a validation error and keep the user on the information
    ...                step rather than silently proceeding.
    [Tags]    negative_test
    Login To Sauce Demo Web App    standard_user    secret_sauce
    Add Product To Cart    Sauce Labs Backpack
    Cart Badge Should Show    1
    Go To Cart
    Begin Checkout
    Fill Checkout Information    Eunice    Garcia    ${EMPTY}
    Continue Checkout
    Checkout Error Should Be    Postal Code is required
