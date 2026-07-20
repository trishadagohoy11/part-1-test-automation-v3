*** Settings ***
Documentation    Keywords for interacting with and asserting against the Swag Labs login page.
Library          Browser
Resource         ../navigation/navigation_login_page.resource

*** Keywords ***
Open Test Browser
    New Browser    chromium    False    slowMo=500ms

Close Test Browser
    Close Browser

Start New Session
    New Context    acceptDownloads=True
    New Page    https://www.saucedemo.com

End Session
    Close Context

Login To Sauce Demo Web App
    [Arguments]    ${username}    ${password}
    Fill Text    ${LOGIN PAGE - USERNAME FIELD}    ${username}
    Fill Text    ${LOGIN PAGE - PASSWORD FIELD}    ${password}
    Click        ${LOGIN PAGE - LOGIN BUTTON}

Should Be Redirected To The Home Page
    Get Url    contains    inventory.html

Login Error Should Be
    [Arguments]    ${login error message}
    Get Text    ${LOGIN PAGE - ERROR MESSAGE}    contains    ${login error message}
