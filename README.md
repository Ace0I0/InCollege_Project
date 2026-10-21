# InCollege

InCollege is a COBOL console application that supports account registration, profiles, user search, connection requests, connection management, and viewing an established network. All user input is read from `InCollege-Input.txt`, and the same program output shown in the terminal is written to `InCollege-Output.txt`.

Developed by:

- Rafael Velecela
- Adil Vellappillil Biju
- Shubhi Verma
- Elyssa Waite-Ulett
- Benjamin Walker

## Program Files

The application files are in `InCollege_TK/`.

| File | Purpose |
| --- | --- |
| `InCollege.cbl` | COBOL source, including account, menu, profile, and input/output routines. |
| `InCollege` | Compiled executable. Recompile after source changes. |
| `InCollege-Input.txt` | One answer per line, in the order the program requests it. |
| `InCollege-Output.txt` | Transcript generated during a run; overwritten on the next run. |
| `accounts.dat` | Saved usernames and passwords. |
| `Profiles/<username>.dat` | Profile information belonging to that username. |


## Setup and Run

The supplied VS Code Dev Container installs GnuCOBOL and build tools.

From the `InCollege_TK` directory, compile and run with:

```bash
cobc -x -o InCollege InCollege.cob
./InCollege
```


If GnuCOBOL and build tools are already installed, the same commands work
from the `InCollege_TK` directory without the container. Run from that
directory so the program finds its input, account, and profile files.

In the configured Dev Container, you can also open `InCollege.cbl` and use
**Run Code** to compile and run it. Running `./InCollege` alone does not
recompile the source.

## Input and Menus

Edit `InCollege-Input.txt` before running the program. Enter one response per line in the order requested by the menus and prompts. Do not include comments or menu labels.

For Epic 5, input can include choices to:

- View pending connection requests.
- Accept or reject individual requests.
- View the user's established network.

Accepted and rejected requests are removed from the pending list. Accepted users appear in the network view, while rejected users do not.

## Connection Management

After logging in, the main menu includes:

- `6` View Connection Requests
- `7` View My Network
- `8` Logout

When viewing pending requests, the user can accept or reject each request. Accepted connections are stored persistently and are shown when either connected user selects **View My Network**.

The network display includes the connected user's name, university, and major. If no established connections exist, the program displays a message indicating that the user has no connections yet.

## Output

All normal program output is displayed in the terminal and written to:

```text
InCollege-Output.txt
```

The file is overwritten on each run.


## Test Files

Test cases for each Epic can be found in separate folders - `Epic_x_Tests`

For Epic 5, the tests cover accepting and rejecting requests, pending-request updates, persistent connections, network display, and related edge cases.


## Requirements and Verification

All prompts, typed answers, confirmations, and displayed profiles are
copied to `InCollege-Output.txt`. After a clean run of the sample input,
the terminal transcript should match that file:

```bash
./InCollege > console-output.txt
diff -u console-output.txt InCollege-Output.txt
```

A matching run reports no differences.



