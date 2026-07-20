*** Settings ***
Documentation    Keywords for validating the accounts.yaml data against
...              Swag Labs' own documented set of accounts and shared password.
Library          OperatingSystem
Library          ../../../Library/ui/helpers/account_validation.py

*** Keywords ***
Accounts Data Should Match Documented Credentials
    ${content} =    Get File    ${CURDIR}/../data/accounts.yaml
    ${accounts data} =  Evaluate    yaml.safe_load('''${content}''')    yaml
    Validate All Accounts Match Documented Credentials    ${accounts data}
