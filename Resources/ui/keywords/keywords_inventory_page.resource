*** Settings ***
Documentation    Keywords for the Inventory page: item counts and adding
...              items to the cart by name.
Library          Browser
Library          Collections
Library          OperatingSystem
Library          String
Library          ../../../Library/ui/helpers/product_validation.py
Resource         ../navigation/navigation_common_elements.resource
Resource         ../navigation/navigation_inventory_page.resource

*** Keywords ***
Add Product To Cart
    [Documentation]    Given a product's displayed name, finds that exact
    ...                product's card on the inventory page, validates its
    ...                displayed description/price/add-to-cart button against
    ...                products.yaml (failing on any mismatch), then clicks
    ...                that item's own "Add to cart" button.
    [Arguments]    ${item name}
    ${item container} =    Replace String    ${COMMON ELEMENTS - ITEM CONTAINER}    {item name}    ${item name}
    ${add to cart button} =    Set Variable    ${item container}${INVENTORY PAGE - ADD TO CART BUTTON}
    ${description} =    Get Text         ${item container}${INVENTORY PAGE - ITEM DESCRIPTION}
    ${price} =          Get Text         ${item container}${INVENTORY PAGE - ITEM PRICE}
    ${button} =         Get Attribute    ${add to cart button}    data-test
    ${products data} =  Get Documented Products
    Validate Product Details    ${item name}    ${description}    ${price}    ${button}    ${products data}
    Click    ${add to cart button}

Get Documented Products
    ${content} =        Get File    ${CURDIR}/../data/products.yaml
    ${products data} =  Evaluate    yaml.safe_load('''${content}''')    yaml
    RETURN    ${products data}

Get Documented Product Names
    [Documentation]    Every product name in products.yaml, so callers can
    ...                drive a test across all real Swag Labs products
    ...                without hardcoding the list a second time.
    ${products data} =    Get Documented Products
    @{names} =    Create List
    FOR    ${product}    IN    @{products data}[products]
        Append To List    ${names}    ${product}[name]
    END
    RETURN    ${names}

Cart Badge Should Show
    [Arguments]    ${expected count}
    Get Text    ${COMMON ELEMENTS - CART BADGE}    ==    ${expected count}

Go To Cart
    Click    ${COMMON ELEMENTS - CART BUTTON}

Open Menu
    Click    ${COMMON ELEMENTS - OPEN MENU BUTTON}

Log Out Of Sauce Demo Web App
    Open Menu
    Click    ${COMMON ELEMENTS - LOGOUT BUTTON}
