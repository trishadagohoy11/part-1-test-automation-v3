# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with
code in this repository. Its purpose is to ensure the assistant does not need to
guess, explore, or make incorrect assumptions when assisting with a task.

## Project Overview

Robot Framework test automation suite covering two independent targets:
**Swag Labs** (a UI-only demo shopping app, driven with the Browser library /
Playwright) and **restful-booker** (a CRUD REST API, driven with
RequestsLibrary). They don't share any backend, so the two suites never
interact - they're grouped in one repo purely to demonstrate a UI + API
automation split in one place.

## Commands

```bash
# Install deps (one-time)
pip install -r requirements.txt
rfbrowser init                                        # installs the Playwright browser Browser Library drives

# Run everything
robot -d Results Tests/

# Run only the UI suite / only the API suite
robot -d Results Tests/ui/
robot -d Results Tests/api/

# Run by tag
robot -d Results -i happy_path Tests/
robot -d Results -i negative_test Tests/

# Run a single suite file
robot -d Results Tests/ui/tests_sauce_demo_web.robot

# Run a single test case by name
robot -d Results -t "Validate That A Locked Out User Cannot Log In" Tests/ui/tests_sauce_demo_web.robot

# Sanity-check a resource/keyword file without a browser or a live site
# (useful for anything that only touches Library/ui/helpers/*.py or *.yaml)
robot -d /tmp/rf_check <path-to-a-throwaway-.robot-file-that-imports-it>
```

## Architecture

Tests are organized in three layers per target (`ui/`, `api/`):

1. **`Tests/ui/`, `Tests/api/`** — Test suites (`.robot` files). One file per
   target: `tests_sauce_demo_web.robot` is a single end-to-end UI flow
   (login → cart → checkout → PDF download → logout) plus two negative
   tests, not one file per page - keep it that way rather than
   re-fragmenting into per-page suites unless the flow itself needs to
   branch. `tests_booking_api.robot` is the restful-booker CRUD lifecycle
   plus negative cases, chained via a suite-level `${BOOKING_ID}` variable
   (see the "test isolation" note in README's "what I'd add" section before
   assuming these tests are independent of each other).
2. **`Resources/<target>/keywords/keywords_<page>.resource`** — Higher-level
   actions/assertions a test calls directly (e.g. `Login To Sauce Demo Web
   App`, `Checkout Should Be Complete`). These call into navigation
   resources for locators and into `Library/ui/helpers/*.py` for logic
   that's awkward in Robot syntax (YAML loading + dict validation).
3. **`Resources/ui/navigation/navigation_<page>.resource`** — Locators and
   low-level per-page variables only. `navigation_common_elements.resource`
   holds cross-page locators (hamburger menu, cart badge/link) shared by
   more than one page's keyword file.

`Library/ui/helpers/` holds the supporting Python:

- `account_validation.py` — `Validate All Accounts Match Documented
  Credentials`, a real assertion checking `Resources/ui/data/accounts.yaml`
  against Swag Labs' documented accounts/password. Raises `AssertionError`
  (which Robot surfaces as a normal keyword failure) on any mismatch.
- `inventory_validation.py` — `Validate Inventory Details` /
  `Validate Buttons Details`. These only `print()` - no assertions. Treat
  as logging aids, not real coverage, if you're deciding whether a bug
  would actually be caught by them.

`Resources/ui/data/` holds YAML test data (`accounts.yaml`, and any product
data) - the intent is that nobody should need to hunt through a `.resource`
file to find or update a credential or expected price.

## Git Conventions

Commit messages must follow `TED-<ticket number> <type>: <message>`
(`<type>` is one of build/chore/feature/fix/refactor/test/WIP) - see
README's "Commit Messages" section for the full list and an example.
Enforced via the `.githooks/commit-msg` hook once `core.hooksPath` is
pointed at `.githooks` (not active by default - see README's Installation
section). No CI is set up yet - if adding it, a GitHub Actions workflow
running `robot -d Results Tests/` on push is the natural first addition.
