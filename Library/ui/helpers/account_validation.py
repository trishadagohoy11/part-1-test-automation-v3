from robot.api.deco import keyword

# The six usernames Swag Labs documents as "Accepted usernames" on its own
# login page, plus the single shared password it documents. This is the
# source of truth this library checks accounts.yaml against - if either
# list ever drifts from the other, this keyword fails loudly instead of
# quietly testing the wrong (or an incomplete) set of accounts.
DOCUMENTED_USERNAMES = {
    "standard_user",
    "locked_out_user",
    "problem_user",
    "performance_glitch_user",
    "error_user",
    "visual_user",
}
DOCUMENTED_PASSWORD = "secret_sauce"


@keyword('Validate All Accounts Match Documented Credentials')
def validate_all_accounts_match_documented_credentials(accounts_data):
    """Asserts that accounts_data (as loaded from accounts.yaml) exactly
    matches Swag Labs' documented accounts - same usernames, same shared
    password - and fails with a specific message if not."""
    shared_password = accounts_data["shared_password"]
    accounts = accounts_data["accounts"]

    assert shared_password == DOCUMENTED_PASSWORD, (
        f"accounts.yaml's shared_password is '{shared_password}', "
        f"but Swag Labs documents '{DOCUMENTED_PASSWORD}'"
    )

    found_usernames = {account["username"] for account in accounts}

    missing = DOCUMENTED_USERNAMES - found_usernames
    assert not missing, (
        f"accounts.yaml is missing documented account(s): {sorted(missing)}"
    )

    unexpected = found_usernames - DOCUMENTED_USERNAMES
    assert not unexpected, (
        f"accounts.yaml lists undocumented account(s): {sorted(unexpected)} "
        f"- not in Swag Labs' documented 'Accepted usernames' list"
    )

    for username in sorted(found_usernames):
        print(f"Validated: {username} / {shared_password}")
