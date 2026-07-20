# Part 1: Test Automation (hands-on)

## Overview

This repository contains the automated test suite for **Swag Labs**
([saucedemo.com](https://www.saucedemo.com)) and the **restful-booker** API
([restful-booker.herokuapp.com](https://restful-booker.herokuapp.com)),
built to demonstrate a small, focused UI + API automation suite rather than
exhaustive coverage. This project utilizes Python, Robot Framework, and the
Browser Library for UI automation, plus RequestsLibrary for API automation.

## Project Structure

The project directory separates UI tests from API tests, and within each,
locators/keywords/Python helpers/test data from the test suites themselves.

### Automation Framework

Core directories for the test automation framework.

- `Tests/`: Robot Framework test suites (`.robot` files), split into `ui/`
  (Swag Labs, one end-to-end suite: `tests_sauce_demo_web.robot`) and `api/`
  (restful-booker CRUD suite: `tests_booking_api.robot`).
- `Resources/`: Reusable keywords, locators, and variables, mirroring the
  `ui/`/`api/` split, each further split into:
    - `keywords/keywords_<page>.resource` — higher-level actions/assertions
      (business-facing steps a test calls).
    - `navigation/navigation_<page>.resource` — locators and low-level
      per-page variables.
    - `data/*.yaml` (UI only) — test data (product details, account
      credentials) kept out of the test/keyword files themselves.
- `Library/ui/helpers/*.py` (UI only) — Python helper libraries for data
  validation logic used by the test suites (see below).

### Execution & Environment

Files related to running the tests and setting up the environment.

- `requirements.txt`: Python dependencies required to run the project.

### Project Files

General project-related files.

- `.gitignore`: Specifies which files and directories Git should ignore
  (results output, caches, IDE files, venv).
- `.githooks/commit-msg`: Enforces the commit message format described in
  "Commit Messages" below. Not active until `core.hooksPath` is pointed at
  it (see Installation).
- `README.md`: The file you are currently reading.
- `CLAUDE.md`: Guidance for Claude Code (or other AI coding assistant) working
  in this repository.

## Technologies Used

- **Python**: The core language behind the project's custom keyword
  libraries.
- **Robot Framework**: The test automation framework itself — keyword-driven
  syntax for readable tests, plus built-in HTML reporting. Ties the UI and API
  suites together under one runner.
- **Browser Library**: A Robot Framework library for browser automation,
  powered by Playwright. Used for all Swag Labs UI tests.
- **RequestsLibrary**: A Robot Framework library for making HTTP requests,
  built on Python's `requests`. Used for the restful-booker API suite.
- **PyYAML**: Used directly (via `Evaluate ... yaml`) to load test data from
  the `Resources/ui/data/*.yaml` files.

## Getting Started

### Prerequisites

- Python 3.10+
- Node.js (Browser Library uses it once, to install a Playwright-driven
  browser)

### Installation

1. Clone the repository, then navigate into it.
2. Install the Python dependencies:
   ```bash
   pip install -r requirements.txt
   ```
3. Install the browser binaries (one-time; Browser Library drives a real
   browser via Playwright):
   ```bash
   rfbrowser init
   ```
4. Enable the commit message hook (see "Commit Messages" below):
   ```bash
   git config core.hooksPath .githooks
   ```

### Executing Tests

To run the entire test suite, execute the following command from the
project root directory:

```bash
robot -d Results Tests/
```

Other useful variants:

```bash
robot -d Results Tests/ui/                       # just the UI suite
robot -d Results Tests/api/                       # just the API suite
robot -d Results -i happy_path Tests/
robot -d Results -i negative_test Tests/
```

Results (`log.html`, `report.html`, `output.xml`) land in `Results/`, which
is gitignored.

> This project was built and validated in a sandbox that can only reach
> package registries, not saucedemo.com or the restful-booker API directly.
> Every suite was checked with `robot --dryrun`, and the pieces that don't
> need a live site or browser (the YAML-backed Python assertions) were
> actually executed and confirmed to fail correctly when the underlying
> data is wrong - not just pass regardless. A full live run against both
> real sites is still the last step to confirm end-to-end.

### Dependencies and Libraries

This project relies on a small set of Robot Framework libraries and one
Python package to keep the suite focused rather than sprawling.

- **robotframework**: The foundation of the test suite. Provides the core
  engine and keyword-driven syntax.
- **robotframework-browser**: Browser automation built on Playwright — the
  primary tool for interacting with Swag Labs' UI in this project.
- **robotframework-requests**: Enables API testing by providing keywords to
  make HTTP(S) requests and verify responses, built on the `requests`
  library. Used for the restful-booker CRUD suite.
- **pyyaml**: Used to load `Resources/ui/data/products.yaml` /
  `accounts.yaml` inside Robot keywords, via `Evaluate ... modules=yaml`.

## UI layer vs. API layer

**General Principle:** Anything that's fundamentally a data/state transition
belongs at the API level - faster, more stable, and it asserts the thing
that actually matters without depending on DOM structure. Anything about
what a user sees and can do in the browser belongs at the UI level.

**UI (Swag Labs)** - one end-to-end flow in `tests_sauce_demo_web.robot`:
log in, add every documented product to the cart, complete checkout,
download the PDF order confirmation, and log out - plus two negative tests:
a locked-out account failing at login, and checkout blocking submission
when a required field is missing.

Swag Labs has no backend API of its own - it's a static demo app with
hardcoded data - so everything worth testing there (rendering, client-side
validation, cart/session state across pages) can only be tested through the
UI.

**API (restful-booker)** - full CRUD lifecycle (`POST` → `GET` → `PUT` →
`DELETE`) chained against one record, plus three negative cases: a
nonexistent booking id (404), a delete attempted without valid auth (403,
with a follow-up GET proving the record survived), and bad credentials
against `/auth`.

## Python keyword libraries

Two small Python libraries live in `Library/ui/helpers/`, imported directly
as `Library` files into the relevant resource file:

- **`product_validation.py`** - `Validate Product Details`, a real
  assertion: it checks a scraped inventory item's description/price/
  add-to-cart button against the matching entry in
  `Resources/ui/data/products.yaml` by name, and fails with a specific
  message on any mismatch or an undocumented product. Wired in via
  `Add Product To Cart` in `keywords_inventory_page.resource`.
- **`account_validation.py`** - `Validate All Accounts Match Documented
  Credentials`, a real assertion: it checks `Resources/ui/data/accounts.yaml`
  against the six usernames and one shared password Swag Labs documents on
  its own login page, and fails with a specific message if either list
  drifts from the other. Runs as the first step of the happy-path test (via
  `Accounts Data Should Match Documented Credentials`).

## Commit Messages

Commits must follow this format:

```
TED-<ticket number> <type>: <message>
```

`TED` is the author's initials, used as the ticket prefix. `<type>` is one
of:

- **build** - Changes that affect the build system or external dependencies.
- **chore** - General maintenance tasks that don't fit other categories.
- **feature** - Introducing a new feature.
- **fix** - Resolving a bug.
- **refactor** - Code changes that neither fix a bug nor add a feature.
- **test** - Adding or correcting tests.
- **WIP** - Work in progress changes that are not yet complete and may
  require further development, testing, or refinement before merging.

Example: `TED-123 feature: add login negative test for locked out user`

Enforced locally via the `.githooks/commit-msg` hook - see Installation
step 4 to enable it.

## Marked as TODO given more time

- **Test isolation for the API suite:** the CRUD lifecycle test chains via a
  suite variable (`${BOOKING_ID}`) set in one test and consumed by the next.
  A per-test create/teardown setup would let any test run alone or out of
  order, at the cost of the lifecycle reading as one obvious story.
- **PATCH coverage** for restful-booker's partial-update endpoint.
- **CI** - a GitHub Actions workflow running both suites on push.
- **Data-driven login/checkout tests** for more accounts and more missing
  fields, instead of one example each.

## Where AI tooling was used

This project was built with an AI assistant (Claude) pair-programming
throughout, so essentially all of the code was AI-drafted. Nothing was
accepted blindly - it was reviewed line-by-line, and a couple of real bugs
only surfaced once actually run live (not just checked with
`robot --dryrun`), which is part of why an actual live run against both
targets still matters even after everything parses cleanly. See
`CLAUDE.md` for the specifics: what got carried over as-is, what broke and
was fixed (and why `--dryrun` alone didn't catch it), and known gotchas
worth knowing before making further changes.
