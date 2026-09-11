# InCollege

InCollege is a COBOL application for registering accounts and creating,
viewing, and editing personal profiles. All answers come from an input
file. The program displays its prompts and results in the terminal and
writes the same output to a file, as required by Epic 2.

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

Job search, finding people, and the five skill options currently display
under-construction messages. Account and profile features are implemented.

## Setup and Run

The supplied VS Code Dev Container installs GnuCOBOL and build tools.
To use it, install Git, VS Code, Docker Desktop, and the VS Code
Dev Containers extension. Start Docker Desktop, then clone the project:

```bash
git clone https://github.com/Ace0I0/InCollege_Project
cd InCollege_Project/InCollege_TK
```

Open `InCollege_TK` in VS Code and select **Dev Containers: Reopen in
Container** from the Command Palette. Once setup finishes, use the
container terminal to compile and run:

```bash
cobc -x -o InCollege InCollege.cbl
./InCollege
```

If GnuCOBOL and build tools are already installed, the same commands work
from the `InCollege_TK` directory without the container. Run from that
directory so the program finds its input, account, and profile files.

In the configured Dev Container, you can also open `InCollege.cbl` and use
**Run Code** to compile and run it. Running `./InCollege` alone does not
recompile the source.

## Input and Menus

Edit `InCollege-Input.txt` before running. Enter one response on each line;
do not add comments or menu labels. Leave an actual empty line when skipping
an optional text field. If validation rejects an answer, the next line must
contain the replacement answer. The program ends at the end of input or
when Logout is selected.

| Menu | Choices |
| --- | --- |
| Welcome | `1` Log In; `2` Create New Account |
| After login | `1` Search for a job; `2` Find someone you know; `3` Learn a new skill; profile options below; `6` Logout |
| No saved profile | `4` Create My Profile |
| Saved profile | `4` View My Profile; `5` Edit My Profile |
| After creating, viewing, or editing | `2` Return to the main menu |
| Skills | `1` Python Programming; `2` Resume Writing; `3` Interview Preparation; `4` Public Speaking; `5` Time Management; `6` Go Back |

An empty, missing, or whitespace-only profile file shows Create. A file
containing nonblank data shows View and Edit. This checks for content,
not whether every saved field is valid. Logout is always option `6` and
ends the program.

### Accounts

Registration accepts up to five accounts. Passwords must be 8–12 characters
and include an uppercase letter, a digit, and a special character.
Duplicate usernames and invalid passwords prompt for another answer.

Registration returns to the welcome menu; a separate login is required.
For example, to register a new username, log in, and log out:

```text
2
NewStudent
Student123!
1
NewStudent
Student123!
6
```

Use a username that is not already in `accounts.dat`. On subsequent runs,
remove the three registration lines and start with login. Failed login
prompts for both username and password again.

Registration currently creates an empty profile file using the username.
If you manually remove an account and register the same username again,
its existing profile file is cleared. For fresh registration tests, use a
separate test directory containing the executable and input file, rather
than removing saved accounts from your working directory.

## Create and Edit a Profile

Create and Edit use the same prompts and validation. Supply answers in this
order:

| Field | Input rules |
| --- | --- |
| First name | Required; up to 50 characters. |
| Last name | Required; up to 50 characters. |
| University/college | Required; up to 100 characters. |
| Major | Required; up to 100 characters. |
| Graduation year | Required; exactly four digits, from **2026 through 2033**. |
| About Me | Optional; up to 200 characters. Use an empty line to skip. |
| Experience | Optional; up to three entries using `ADD` or `DONE`. |
| Education | Optional; up to three entries using `ADD` or `DONE`. |

The PDF explicitly requires graduation years greater than 2025 and less
than 2034. Those bounds take precedence over its conflicting 2025 example.
The name and university/major length limits are implementation limits;
the About Me and description limits follow the PDF's sample prompts.

For each experience entry, enter `ADD`, followed by:

1. Title.
2. Company/organization.
3. Dates, such as `Summer 2027`.
4. Description, up to 100 characters, or an empty line to skip.

For each education entry, enter `ADD`, followed by:

1. Degree.
2. University/college.
3. Years attended, such as `2026-2030`.

The title, company, dates, degree, university, and years are required when
adding an entry. Each accepts up to 250 characters; keep input within that
size. Dates and years attended are text fields.

Enter `DONE` to finish a section or skip it entirely. After the third entry,
the program automatically advances; do not add another `DONE` for that
section. Invalid `ADD`/`DONE` answers are prompted again.

Once capture finishes, the program saves the profile and prompts for `2`
to return to the main menu. Editing replaces the entire profile: re-enter
values you want to keep. Blank optional text and omitted entries clear the
previous values. If input ends during capture, the program does not save
the incomplete profile.

## View and Save Profiles

View My Profile loads the user's saved file and displays username, full
name, university, major, graduation year, About Me, and all saved experience
and education entries. It uses the `My Profile` heading, field labels,
numbered entries, and a return-to-menu prompt. Editing is selected from the
main menu, not from the viewer.

Profile files store one field per line in this order:

1. About Me, first name, last name, university, major, graduation year.
2. Experience count, followed by three slots containing title, company,
   dates, and description each.
3. Education count, followed by three slots containing degree, university,
   and years attended each.

Each saved profile has 29 lines, including blank lines for unused fields
and slots. Keep those blank lines because loading uses this order. The
viewer adds labels and formatting; the saved file contains the values.
Profiles remain available after restarting the application.

Files written by the earlier single-line format need conversion before
this version can load them. The populated profile present during the
format change was converted to the current layout.

## Included Input Example

The current [InCollege-Input.txt](InCollege_TK/InCollege-Input.txt) performs:

1. Log in as `ProfileTest1` using `Profile123!`.
2. View the existing profile and return with `2`.
3. Select Edit with `5` and enter replacement profile information.
4. Return with `2`, view the updated profile with `4`, and return with `2`.
5. Log out with `6`.

The account and a populated profile must already exist for this sequence.
The edit supplies John Doe, Computer Science, graduation year 2030, an
About Me description, one experience entry, and two education entries.
There is no registration or profile-creation step in this input. Repeating
it saves the same replacement details again.

## Requirements and Verification

Epic 2 requires profile capture and editing, required-field validation,
optional About Me and up to three experience/education entries, persistent
storage linked to the account, complete profile viewing, and file-based
input/output. These features are implemented in COBOL paragraphs in
`InCollege.cbl`.

All normal prompts, entered answers, confirmations, and displayed profiles
are echoed to `InCollege-Output.txt`. This includes the login answers.
After preparing input for the saved accounts, compare terminal output with
the generated file:

```bash
./InCollege > console-output.txt
diff -u console-output.txt InCollege-Output.txt
```

A normal run should report no differences. Expected profile values depend
on the saved data before the run. Regenerate the sample output when changing
the input or its starting data; an older output file may describe a different
run. The current input replaces the saved profile when its edit completes.

Test creation, viewing, and editing with optional fields present and omitted;
blank required answers; invalid and boundary graduation years; three entries
in each section; and loading after restart. Check console/file equality for
each scenario. Run tests against copies when you want to preserve saved data.

The PDF also requires team submission materials: `Roles.txt`, sample input
and output, story test input/output ZIPs, Jira records and a board screenshot,
and a GitHub commit-history screenshot. These need separate team review;
implemented program features alone do not complete the submission.
