*** Settings ***
Documentation    Keywords for the Cart page: contents assertions and navigating
...              on to checkout or back to shopping.
Library          Browser
Library          String
Resource         ../navigation/navigation_cart_page.resource
Resource         ../navigation/navigation_common_elements.resource

*** Keywords ***
Cart Should Contain
    [Documentation]    Finds that exact product's row in the cart.
    [Arguments]    ${product name}
    ${item container} =    Replace String    ${COMMON ELEMENTS - ITEM CONTAINER}    {item name}    ${product name}
    Get Text    ${item container}${COMMON ELEMENTS - ITEM NAME}    ==    ${product name}

Continue Shopping
    Click    ${CART PAGE - CONTINUE SHOPPING BUTTON}

Begin Checkout
    Click    ${CART PAGE - CHECKOUT BUTTON}
