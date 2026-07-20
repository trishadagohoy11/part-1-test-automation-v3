*** Settings ***
Documentation    Keywords for the restful-booker API suite: session setup,
...              authentication, and create/read/update/delete calls.
Library          RequestsLibrary
Library          Collections
Resource         ../navigation/navigation_booking_api.resource

*** Keywords ***
Prepare Booker Session
    Create Booker Session
    ${auth response} =    Get Auth Token
    Set Suite Variable    ${TOKEN}    ${auth response.json()}[token]
    Set Suite Variable    ${BOOKING ID}    ${EMPTY}

Create Booker Session
    Create Session    booker    ${BOOKER API BASE URL}

Get Auth Token
    [Documentation]    restful-booker returns HTTP 200 even for bad credentials -
    ...                failure is signalled in the body, not the status code.
    ...                Callers intentionally passing bad credentials should
    ...                assert on the body, not the status.
    [Arguments]    ${username}=${BOOKER API USERNAME}    ${password}=${BOOKER API PASSWORD}
    ${body} =        Create Dictionary    username=${username}    password=${password}
    ${response} =     POST On Session    booker    /auth    json=${body}
    RETURN    ${response}

Auth Cookie Header
    [Arguments]    ${token}
    ${headers} =    Create Dictionary    Cookie=token=${token}
    RETURN    ${headers}

Build Booking Payload
    [Arguments]    ${firstname}=Jim    ${lastname}=Brown    ${totalprice}=111
    ...            ${depositpaid}=${True}    ${checkin}=2026-01-01    ${checkout}=2026-01-05
    ...            ${additionalneeds}=Breakfast
    ${bookingdates} =    Create Dictionary    checkin=${checkin}    checkout=${checkout}
    ${payload} =         Create Dictionary
    ...    firstname=${firstname}
    ...    lastname=${lastname}
    ...    totalprice=${totalprice}
    ...    depositpaid=${depositpaid}
    ...    bookingdates=${bookingdates}
    ...    additionalneeds=${additionalneeds}
    RETURN    ${payload}

Create Booking
    [Arguments]    ${payload}
    ${response} =    POST On Session    booker    /booking    json=${payload}
    RETURN    ${response}

Get Booking By Id
    [Arguments]    ${booking id}    ${expected status}=200
    ${response} =    GET On Session    booker    /booking/${booking id}    expected_status=${expected status}
    RETURN    ${response}

Update Booking
    [Arguments]    ${booking id}    ${payload}    ${token}    ${expected status}=200
    ${headers} =      Auth Cookie Header    ${token}
    ${response} =     PUT On Session    booker    /booking/${booking id}    json=${payload}
    ...              headers=${headers}    expected_status=${expected status}
    RETURN    ${response}

Delete Booking
    [Arguments]    ${booking id}    ${token}    ${expected status}=201
    ${headers} =      Auth Cookie Header    ${token}
    ${response} =     DELETE On Session    booker    /booking/${booking id}
    ...              headers=${headers}    expected_status=${expected status}
    RETURN    ${response}
