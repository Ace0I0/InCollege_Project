# InCollege

InCollege is a terminal-based COBOL application developed by:

- Rafael Velecela
- Adil Vellappillil Biju
- Shubhi Verma
- Elyssa Waite-Ulett
- Benjamin Walker

The project uses GnuCOBOL and a Visual Studio Code Dev Container in order to provide a more consistent development environment for all users.

## Development Environment

The project is configured to use:

- Ubuntu 22.04
- GnuCOBOL
- Visual Studio Code
- Docker
- Visual Studio Code Dev Containers

The development environment is defined in:

[`InCollege_TK/.devcontainer/devcontainer.json`](InCollege_TK/.devcontainer/devcontainer.json)

When the Dev Container is created, it automatically installs GnuCOBOL and the required build tools.

## Prerequisites

Before opening the project, install:

- [Git](https://git-scm.com/install/)
- [Docker Desktop](https://docs.docker.com/get-started/get-docker/)
- [Visual Studio Code](https://code.visualstudio.com/download?_exp_download=fb315fc982)
- [Visual Studio Code Dev Containers extension](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers)

Docker Desktop must be running before opening the project inside the Dev Container.

## Clone the Repository

Clone the repository using Git:

```bash
git clone https://github.com/Ace0I0/InCollege_Project
cd InCollege_Project/InCollege_TK
```

Open the `InCollege_TK` folder in Visual Studio Code and select **Dev Containers: Reopen in Container** from the Command Palette. Wait for the container setup to finish.

## Compile and Run

From the folder containing `InCollege.cbl` and `InCollege-Input.txt`, run these commands in the container terminal:

```bash
cobc -x -o InCollege InCollege.cbl
./InCollege
```

Compile before running: the included executable targets ARM64 and may not run on your computer.

Alternatively, inside the Dev Container, open and save `InCollege.cbl`, then click the **Run Code** play button in the top-right corner of the editor. Code Runner is configured to compile the file and run it in the terminal.

## Prepare the Input File

All credentials and menu choices are read from `InCollege-Input.txt`, not typed into the terminal. Put each response on its own line in the order the program requests it.

| Menu | Input choices |
| --- | --- |
| Welcome | `1` Log In; `2` Create New Account |
| After login | `1` Search for a job; `2` Find someone you know; `3` Learn a new skill; `4` Logout |
| Skills | `1` Python Programming; `2` Resume Writing; `3` Interview Preparation; `4` Public Speaking; `5` Time Management; `6` Go Back |

Registration requires a unique username and a password of 8–12 characters containing at least one capital letter, one digit, and one special character. A duplicate username prompts for another username; an invalid password prompts for another password. Failed login prompts for both credentials again. Account creation is refused once five accounts exist.

The included input and output files show a registration-and-login example for `TestUser`, followed by job search, finding someone, Python Programming, and returning to the post-login menu. That input ends after `6`, so the recorded run terminates at end-of-file rather than by selecting Logout.

The included `accounts.dat` already contains `TestUser`. Repeating the unchanged registration input will encounter a duplicate username and will not reproduce the recorded output. To use the saved account and explicitly log out, replace the input file contents with:

```text
1
TestUser
Passw0rd!
1
2
3
1
6
4
```

To test registration, use `2` followed by a new username and valid password, then supply the next menu choices. Accounts are loaded from and saved to `accounts.dat` in the working directory, so later runs retain existing accounts.

## Output and Verification

`InCollege-Output.txt` is created or overwritten in the working directory on each run. Normal console messages and consumed input, including credentials, are written to this file. A login-only run replaces the included output with a transcript without registration steps.

Epic 1 requires console and output-file contents to match. After preparing the input for the current saved accounts, capture and compare a run:

```bash
./InCollege > console-output.txt
diff -u console-output.txt InCollege-Output.txt
```

No differences should be reported for a normal run.

