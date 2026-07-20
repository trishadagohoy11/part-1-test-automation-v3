*** Settings ***
Documentation    CRUD coverage for the restful-booker API. One booking record
...              is created in Suite Setup and carried through the lifecycle
...              (create -> read -> update -> delete) as a suite variable.
...              Negative cases are independent since they don't rely on that
...              shared record.
Resource         ../../Resources/api/keywords/keywords_booking_api.resource

Suite Setup      Prepare Booker Session

Test Tags        api    booking

*** Test Cases ***
Validate That Creating A Booking Returns A New Booking Id
    [Documentation]    Happy path: POST /booking with a valid payload returns
    ...                a bookingid and echoes back the submitted fields.
    [Tags]    happy_path
    ${payload} =      Build Booking Payload    firstname=Trisha    lastname=Dagohoy
    ${response} =     Create Booking    ${payload}
    Should Be Equal As Numbers    ${response.status_code}    200
    Should Not Be Equal As Strings    ${response.json()}[bookingid]    ${EMPTY}
    Should Be Equal    ${response.json()}[booking][firstname]    Trisha
    Should Be Equal    ${response.json()}[booking][lastname]    Dagohoy
    Set Suite Variable    ${BOOKING ID}    ${response.json()}[bookingid]

Validate That Getting A Booking Returns The Created Record
    [Documentation]    Happy path: GET /booking/{id} returns exactly what was created.
    [Tags]    happy_path
    [Setup]    Skip If    "${BOOKING ID}" == ""    A booking must exist first - run this suite in order
    ${response} =    Get Booking By Id    ${BOOKING ID}
    Should Be Equal As Numbers    ${response.status_code}    200
    Should Be Equal    ${response.json()}[firstname]    Trisha
    Should Be Equal    ${response.json()}[additionalneeds]    Breakfast

Validate That Updating A Booking With Valid Auth Changes The Record
    [Documentation]    Happy path: PUT /booking/{id} with a valid auth token
    ...                fully replaces the booking and the change is visible on
    ...                a subsequent GET.
    [Tags]    happy_path
    ${updated} =      Build Booking Payload    firstname=Grace    lastname=Hopper    totalprice=250
    ${put response} =    Update Booking    ${BOOKING ID}    ${updated}    ${TOKEN}
    Should Be Equal As Numbers    ${put response.status_code}    200
    Should Be Equal    ${put response.json()}[firstname]    Grace

    ${get response} =    Get Booking By Id    ${BOOKING ID}
    Should Be Equal    ${get response.json()}[firstname]    Grace
    Should Be Equal As Numbers    ${get response.json()}[totalprice]    250

Validate That Deleting A Booking With Valid Auth Removes The Record
    [Documentation]    Happy path: DELETE /booking/{id} with a valid token
    ...                succeeds, and the record is subsequently unavailable.
    [Tags]    happy_path
    Delete Booking    ${BOOKING ID}    ${TOKEN}    expected status=201
    Get Booking By Id    ${BOOKING ID}    expected status=404

Validate That Getting A Booking With An Invalid Id Returns Not Found
    [Documentation]    Negative case: an id that was never issued returns 404
    ...                rather than a 500 or an empty 200.
    [Tags]    negative_test
    Get Booking By Id    999999999    expected status=404

Validate That Deleting A Booking Without Auth Is Rejected
    [Documentation]    Negative case: missing/invalid auth on a write operation
    ...                must not be allowed to delete data. Creates its own
    ...                throwaway booking so it doesn't interfere with the
    ...                shared lifecycle record above.
    [Tags]    negative_test
    ${payload} =      Build Booking Payload
    ${created} =      Create Booking    ${payload}
    ${throwaway id} =    Set Variable    ${created.json()}[bookingid]
    Delete Booking    ${throwaway id}    not-a-real-token    expected status=403
    Get Booking By Id    ${throwaway id}    expected status=200

Validate That Auth With Bad Credentials Does Not Yield A Usable Token
    [Documentation]    Negative case: restful-booker responds 200 to /auth even
    ...                on bad credentials, signalling failure via a "reason"
    ...                field instead of a 4xx status.
    [Tags]    negative_test
    ${response} =    Get Auth Token    username=admin    password=definitely-wrong
    Should Be Equal As Numbers    ${response.status_code}    200
    Should Be Equal    ${response.json()}[reason]    Bad credentials
    Dictionary Should Not Contain Key    ${response.json()}    token