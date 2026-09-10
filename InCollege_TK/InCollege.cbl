       IDENTIFICATION DIVISION.
       PROGRAM-ID. InCollege.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.

      * File control statements for input, output, and account files
           SELECT INPUT-FILE
               ASSIGN TO "InCollege-Input.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS INPUT-FILE-STATUS.

           SELECT OUTPUT-FILE
               ASSIGN TO "InCollege-Output.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS OUTPUT-FILE-STATUS.

           SELECT ACCOUNT-FILE
               ASSIGN TO "accounts.dat"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS ACCOUNT-FILE-STATUS.

           SELECT PROFILE-FILE
               ASSIGN TO DYNAMIC WS-PROFILE-FILENAME
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS PROFILE-FILE-STATUS.

       DATA DIVISION.
       FILE SECTION.

       FD  INPUT-FILE.
       01  INPUT-RECORD             PIC X(80).

       FD  OUTPUT-FILE.
       01  OUTPUT-RECORD            PIC X(80).

       FD  ACCOUNT-FILE.
       01  ACCOUNT-RECORD.
           05  ACC-USERNAME         PIC X(20).
           05  ACC-PASSWORD         PIC X(12).

       FD  PROFILE-FILE.
       01  PROFILE-RECORD           PIC X.

       WORKING-STORAGE SECTION.

       01  INPUT-FILE-STATUS        PIC XX.
       01  OUTPUT-FILE-STATUS       PIC XX.
       01  ACCOUNT-FILE-STATUS      PIC XX.
       01  PROFILE-FILE-STATUS      PIC XX.
       01  WS-PROFILE-FILENAME      PIC X(128).

       01  PROGRAM-DONE             PIC X VALUE "N".
       01  LOGIN-OK                 PIC X VALUE "N".
       01  CREATE-OK                PIC X VALUE "N".
       01  USERNAME-TAKEN           PIC X VALUE "N".
       01  PASSWORD-OK              PIC X VALUE "N".

       01  OUTPUT-MESSAGE           PIC X(80).
       01  INPUT-LINE               PIC X(80).
       01  MENU-CHOICE              PIC X(20).
       01  PROFILE-CHOICE           PIC X(20).
       01  PROFILE-STATE            PIC X.

       01  WS-USERNAME              PIC X(20).
       01  WS-PASSWORD              PIC X(12).
       01  PASS-WORK                PIC X(80).
       01  ONE-CHAR                 PIC X.

       01  ACCOUNT-COUNT            PIC 9 VALUE 0.
       01  ACCOUNT-TABLE.
           05  ACCOUNT-ENTRY OCCURS 5 TIMES.
               10  T-USERNAME       PIC X(20).
               10  T-PASSWORD       PIC X(12).

       01  IDX                      PIC 9.
       01  CHAR-IDX                 PIC 99.
       01  PASS-LEN                 PIC 99.
       01  HAS-UPPER                PIC 9.
       01  HAS-DIGIT                PIC 9.
       01  HAS-SPECIAL              PIC 9.

       PROCEDURE DIVISION.

       MAIN-PROCEDURE.
           PERFORM OPEN-INPUT-FILE
           PERFORM OPEN-OUTPUT-FILE
           PERFORM LOAD-ACCOUNTS

           PERFORM UNTIL PROGRAM-DONE = "Y"
               PERFORM SHOW-WELCOME-MENU
               PERFORM READ-NEXT-INPUT
               IF PROGRAM-DONE = "Y"
                   CONTINUE
               ELSE
                   MOVE FUNCTION TRIM(INPUT-LINE TRAILING)
                       TO MENU-CHOICE
                   EVALUATE MENU-CHOICE
                       WHEN "1"
                           PERFORM LOGIN-USER
                       WHEN "2"
                           PERFORM CREATE-ACCOUNT
                       WHEN OTHER
                           MOVE "Invalid choice, please try again."
                               TO OUTPUT-MESSAGE
                           PERFORM WRITE-OUTPUT
                   END-EVALUATE
               END-IF
           END-PERFORM

           MOVE "--- END_OF_PROGRAM_EXECUTION ---" TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           PERFORM SAVE-ACCOUNTS
           PERFORM CLOSE-INPUT-FILE
           PERFORM CLOSE-OUTPUT-FILE
           STOP RUN.

       OPEN-INPUT-FILE.
           OPEN INPUT INPUT-FILE
           IF INPUT-FILE-STATUS NOT = "00"
               DISPLAY "Error opening input file."
               STOP RUN
           END-IF.

       OPEN-OUTPUT-FILE.
           OPEN OUTPUT OUTPUT-FILE
           IF OUTPUT-FILE-STATUS NOT = "00"
               DISPLAY "Error opening output file."
               STOP RUN
           END-IF.

       CLOSE-INPUT-FILE.
           CLOSE INPUT-FILE.

       CLOSE-OUTPUT-FILE.
           CLOSE OUTPUT-FILE.

       WRITE-OUTPUT.
           DISPLAY FUNCTION TRIM(OUTPUT-MESSAGE TRAILING)
           MOVE OUTPUT-MESSAGE TO OUTPUT-RECORD
           WRITE OUTPUT-RECORD
           MOVE SPACES TO OUTPUT-MESSAGE.

       READ-NEXT-INPUT.
           READ INPUT-FILE
               AT END
                   MOVE "Y" TO PROGRAM-DONE
                   MOVE SPACES TO INPUT-LINE
               NOT AT END
                   MOVE INPUT-RECORD TO INPUT-LINE
                   MOVE INPUT-RECORD TO OUTPUT-MESSAGE
                   PERFORM WRITE-OUTPUT
           END-READ.

       LOAD-ACCOUNTS.
           MOVE 0 TO ACCOUNT-COUNT
           OPEN INPUT ACCOUNT-FILE
           IF ACCOUNT-FILE-STATUS = "00"
               PERFORM UNTIL ACCOUNT-FILE-STATUS NOT = "00"
                   READ ACCOUNT-FILE
                       AT END
                           MOVE "10" TO ACCOUNT-FILE-STATUS
                       NOT AT END
                           IF ACCOUNT-COUNT < 5
                               ADD 1 TO ACCOUNT-COUNT
                               MOVE ACC-USERNAME
                                   TO T-USERNAME(ACCOUNT-COUNT)
                               MOVE ACC-PASSWORD
                                   TO T-PASSWORD(ACCOUNT-COUNT)
                           END-IF
                   END-READ
               END-PERFORM
               CLOSE ACCOUNT-FILE
           END-IF.

       SAVE-ACCOUNTS.
           OPEN OUTPUT ACCOUNT-FILE
           IF ACCOUNT-FILE-STATUS = "00"
               PERFORM VARYING IDX FROM 1 BY 1
                   UNTIL IDX > ACCOUNT-COUNT
                   MOVE T-USERNAME(IDX) TO ACC-USERNAME
                   MOVE T-PASSWORD(IDX) TO ACC-PASSWORD
                   WRITE ACCOUNT-RECORD
               END-PERFORM
           END-IF
           CLOSE ACCOUNT-FILE.

       SHOW-WELCOME-MENU.
           MOVE "Welcome to InCollege!" TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           MOVE "Log In" TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           MOVE "Create New Account" TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           MOVE "Enter your choice:" TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT.

       CREATE-ACCOUNT.
           IF ACCOUNT-COUNT >= 5
               MOVE SPACES TO OUTPUT-MESSAGE
               STRING
                   "All permitted accounts have been created, "
                   "please come back later"
                   DELIMITED BY SIZE
                   INTO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
           ELSE
               MOVE "N" TO CREATE-OK
               PERFORM UNTIL CREATE-OK = "Y" OR PROGRAM-DONE = "Y"
                   PERFORM PROMPT-NEW-USERNAME
                   IF PROGRAM-DONE = "Y"
                       CONTINUE
                   ELSE
                       IF USERNAME-TAKEN = "Y"
                           MOVE "Username already exists, "
                               TO OUTPUT-MESSAGE
                           STRING
                               "Username already exists, "
                               "please try another."
                               DELIMITED BY SIZE
                               INTO OUTPUT-MESSAGE
                           PERFORM WRITE-OUTPUT
                       ELSE
                           PERFORM PROMPT-NEW-PASSWORD
                           IF PROGRAM-DONE = "Y"
                               CONTINUE
                           ELSE
                               IF PASSWORD-OK = "Y"
                                   ADD 1 TO ACCOUNT-COUNT
                                   MOVE WS-USERNAME
                                       TO T-USERNAME(ACCOUNT-COUNT)
                                   MOVE WS-PASSWORD
                                       TO T-PASSWORD(ACCOUNT-COUNT)
                                   PERFORM SAVE-ACCOUNTS
                                   IF ACCOUNT-FILE-STATUS = "00"
                                       PERFORM CREATE-PROFILE-FILE
                                   END-IF
                                   MOVE
                                       "Account created successfully."
                                       TO OUTPUT-MESSAGE
                                   PERFORM WRITE-OUTPUT
                                   MOVE "Y" TO CREATE-OK
                               END-IF
                           END-IF
                       END-IF
                   END-IF
               END-PERFORM
           END-IF.

       CREATE-PROFILE-FILE.
           CALL "CBL_CREATE_DIR" USING Z"Profiles"
               RETURNING OMITTED
           PERFORM SET-PROFILE-FILENAME
           OPEN OUTPUT PROFILE-FILE
           IF PROFILE-FILE-STATUS = "00"
               CLOSE PROFILE-FILE
           END-IF.

       SET-PROFILE-FILENAME.
           MOVE FUNCTION CONCATENATE("Profiles/"
               FUNCTION TRIM(WS-USERNAME TRAILING) ".dat")
               TO WS-PROFILE-FILENAME.

       PROMPT-NEW-USERNAME.
           MOVE "Please enter your username:" TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           PERFORM READ-NEXT-INPUT
           IF PROGRAM-DONE = "Y"
               CONTINUE
           ELSE
               MOVE FUNCTION TRIM(INPUT-LINE TRAILING) TO WS-USERNAME
               MOVE "N" TO USERNAME-TAKEN
               PERFORM VARYING IDX FROM 1 BY 1
                   UNTIL IDX > ACCOUNT-COUNT
                   IF FUNCTION TRIM(T-USERNAME(IDX) TRAILING) =
                      FUNCTION TRIM(WS-USERNAME TRAILING)
                       MOVE "Y" TO USERNAME-TAKEN
                   END-IF
               END-PERFORM
           END-IF.

       PROMPT-NEW-PASSWORD.
           MOVE "N" TO PASSWORD-OK
           PERFORM UNTIL PASSWORD-OK = "Y" OR PROGRAM-DONE = "Y"
               MOVE "Please enter your password:" TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               PERFORM READ-NEXT-INPUT
               IF PROGRAM-DONE = "Y"
                   CONTINUE
               ELSE
                   MOVE FUNCTION TRIM(INPUT-LINE TRAILING)
                       TO PASS-WORK
                   MOVE PASS-WORK TO WS-PASSWORD
                   PERFORM VALIDATE-PASSWORD
               END-IF
           END-PERFORM.

       VALIDATE-PASSWORD.
           MOVE FUNCTION LENGTH(FUNCTION TRIM(PASS-WORK TRAILING))
               TO PASS-LEN
           MOVE 0 TO HAS-UPPER
           MOVE 0 TO HAS-DIGIT
           MOVE 0 TO HAS-SPECIAL
           PERFORM VARYING CHAR-IDX FROM 1 BY 1
               UNTIL CHAR-IDX > PASS-LEN
               MOVE PASS-WORK(CHAR-IDX:1) TO ONE-CHAR
               IF ONE-CHAR >= "A" AND ONE-CHAR <= "Z"
                   MOVE 1 TO HAS-UPPER
               ELSE
                   IF ONE-CHAR >= "0" AND ONE-CHAR <= "9"
                       MOVE 1 TO HAS-DIGIT
                   ELSE
                       IF ONE-CHAR >= "a" AND ONE-CHAR <= "z"
                           CONTINUE
                       ELSE
                           MOVE 1 TO HAS-SPECIAL
                       END-IF
                   END-IF
               END-IF
           END-PERFORM
           MOVE "Y" TO PASSWORD-OK
           IF PASS-LEN < 8 OR PASS-LEN > 12
               MOVE "Password must be 8-12 characters."
                   TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               MOVE "N" TO PASSWORD-OK
           END-IF
           IF HAS-UPPER = 0
               MOVE "Password must contain a capital letter."
                   TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               MOVE "N" TO PASSWORD-OK
           END-IF
           IF HAS-DIGIT = 0
               MOVE "Password must contain a digit."
                   TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               MOVE "N" TO PASSWORD-OK
           END-IF
           IF HAS-SPECIAL = 0
               MOVE "Password must contain a special character."
                   TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               MOVE "N" TO PASSWORD-OK
           END-IF.

       LOGIN-USER.
           MOVE "N" TO LOGIN-OK

           PERFORM UNTIL LOGIN-OK = "Y" OR PROGRAM-DONE = "Y"
               MOVE "Please enter your username:"
                   TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT

               PERFORM READ-NEXT-INPUT

               IF PROGRAM-DONE = "Y"
                   CONTINUE
               ELSE
                   MOVE FUNCTION TRIM(INPUT-LINE TRAILING)
                       TO WS-USERNAME

                   MOVE "Please enter your password:"
                       TO OUTPUT-MESSAGE
                   PERFORM WRITE-OUTPUT

                   PERFORM READ-NEXT-INPUT

                   IF PROGRAM-DONE = "Y"
                       CONTINUE
                   ELSE
                       MOVE FUNCTION LENGTH(
                           FUNCTION TRIM(INPUT-LINE TRAILING))
                           TO PASS-LEN

                       IF PASS-LEN > 12
                           MOVE SPACES TO WS-PASSWORD
                       ELSE
                           MOVE FUNCTION TRIM(
                               INPUT-LINE TRAILING)
                               TO WS-PASSWORD
                       END-IF

                       PERFORM CHECK-CREDENTIALS

                       IF LOGIN-OK = "Y"
                           MOVE
                               "You have successfully logged in."
                               TO OUTPUT-MESSAGE
                           PERFORM WRITE-OUTPUT

                           MOVE SPACES TO OUTPUT-MESSAGE
                           STRING
                               "Welcome, "
                                   DELIMITED BY SIZE
                               FUNCTION TRIM(
                                   WS-USERNAME TRAILING)
                                   DELIMITED BY SIZE
                               "!"
                                   DELIMITED BY SIZE
                               INTO OUTPUT-MESSAGE
                           END-STRING
                           PERFORM WRITE-OUTPUT

                           PERFORM LOGGED-IN-MENU
                       ELSE
                           MOVE SPACES TO OUTPUT-MESSAGE
                           STRING
                               "Incorrect username/password, "
                                   DELIMITED BY SIZE
                               "please try again"
                                   DELIMITED BY SIZE
                               INTO OUTPUT-MESSAGE
                           END-STRING
                           PERFORM WRITE-OUTPUT
                       END-IF
                   END-IF
               END-IF
           END-PERFORM.

       CHECK-CREDENTIALS.
           MOVE "N" TO LOGIN-OK
           PERFORM VARYING IDX FROM 1 BY 1
               UNTIL IDX > ACCOUNT-COUNT
               IF FUNCTION TRIM(T-USERNAME(IDX) TRAILING) =
                  FUNCTION TRIM(WS-USERNAME TRAILING)
                  AND FUNCTION TRIM(T-PASSWORD(IDX) TRAILING) =
                  FUNCTION TRIM(WS-PASSWORD TRAILING)
                   MOVE "Y" TO LOGIN-OK
               END-IF
           END-PERFORM.

       LOGGED-IN-MENU.
           PERFORM UNTIL PROGRAM-DONE = "Y"
               PERFORM CHECK-PROFILE
               MOVE "1. Search for a job" TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               MOVE "2. Find someone you know" TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               MOVE "3. Learn a new skill" TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               IF PROFILE-STATE = "Y"
                   MOVE "4. View My Profile" TO OUTPUT-MESSAGE
                   PERFORM WRITE-OUTPUT
                   MOVE "5. Edit My Profile" TO OUTPUT-MESSAGE
               ELSE
                   MOVE "4. Create My Profile" TO OUTPUT-MESSAGE
               END-IF
               PERFORM WRITE-OUTPUT
               MOVE "6. Logout" TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               MOVE "Enter your choice:" TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               PERFORM READ-NEXT-INPUT
               IF PROGRAM-DONE = "Y"
                   CONTINUE
               ELSE
                   MOVE FUNCTION TRIM(INPUT-LINE TRAILING)
                       TO MENU-CHOICE
                   EVALUATE MENU-CHOICE
                       WHEN "1"
                           MOVE SPACES TO OUTPUT-MESSAGE
                           STRING
                               "Job search/internship is "
                               "under construction."
                               DELIMITED BY SIZE
                               INTO OUTPUT-MESSAGE
                           PERFORM WRITE-OUTPUT
                       WHEN "2"
                           MOVE SPACES TO OUTPUT-MESSAGE
                           STRING
                               "Find someone you know is "
                               "under construction."
                               DELIMITED BY SIZE
                               INTO OUTPUT-MESSAGE
                           PERFORM WRITE-OUTPUT
                       WHEN "3"
                           PERFORM SKILLS-MENU
                       WHEN "4"
                           IF PROFILE-STATE = "Y"
                               PERFORM VIEW-PROFILE
                           ELSE
                               PERFORM CREATE-PROFILE
                           END-IF
                       WHEN "5"
                           PERFORM EDIT-PROFILE
                       WHEN "6"
                           MOVE "Y" TO PROGRAM-DONE
                       WHEN OTHER
                           MOVE "Invalid choice, please try again."
                               TO OUTPUT-MESSAGE
                           PERFORM WRITE-OUTPUT
                   END-EVALUATE
               END-IF
           END-PERFORM.

       CHECK-PROFILE.
           MOVE "N" TO PROFILE-STATE
           PERFORM SET-PROFILE-FILENAME
           OPEN INPUT PROFILE-FILE
           IF PROFILE-FILE-STATUS = "00"
               PERFORM UNTIL PROFILE-FILE-STATUS NOT = "00"
                   OR PROFILE-STATE = "Y"
                   READ PROFILE-FILE
                   INSPECT PROFILE-RECORD
                       CONVERTING X"090A0D" TO "   "
                   IF PROFILE-FILE-STATUS = "00"
                       AND PROFILE-RECORD NOT = SPACE
                       MOVE "Y" TO PROFILE-STATE
                   END-IF
               END-PERFORM
               CLOSE PROFILE-FILE
           END-IF.

       VIEW-PROFILE.
           PERFORM SHOW-PROFILE.

       CREATE-PROFILE.
           MOVE "Profile creation is under construction."
               TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT.

       EDIT-PROFILE.
           IF PROFILE-STATE = "Y"
               MOVE "Profile editing is under construction."
                   TO OUTPUT-MESSAGE
           ELSE
               MOVE "Please create your profile first."
                   TO OUTPUT-MESSAGE
           END-IF
           PERFORM WRITE-OUTPUT.

       SHOW-PROFILE.
      * Keep values blank until profile data capture is implemented.
           MOVE "------------- My Profile -------------"
               TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           MOVE "Username:" TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           MOVE "Name:" TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           MOVE "University:" TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           MOVE "Major:" TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           MOVE "Graduation Year:" TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           PERFORM WRITE-OUTPUT
           MOVE "About Me:" TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           PERFORM WRITE-OUTPUT
           MOVE "Experience:" TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           MOVE "1." TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           MOVE "Company:" TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           MOVE "Dates:" TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           MOVE "Description:" TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           PERFORM WRITE-OUTPUT
           MOVE "Education:" TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           PERFORM WRITE-OUTPUT
           MOVE "1. Degree:" TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           MOVE "   University:" TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           MOVE "   Years Attended:" TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           PERFORM WRITE-OUTPUT
           MOVE "---" TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           PERFORM WRITE-OUTPUT.

       SKILLS-MENU.
           PERFORM UNTIL PROGRAM-DONE = "Y" OR MENU-CHOICE = "6"
               MOVE "Learn a New Skill:" TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               MOVE "Python Programming" TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               MOVE "Resume Writing" TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               MOVE "Interview Preparation" TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               MOVE "Public Speaking" TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               MOVE "Time Management" TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               MOVE "Go Back" TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               MOVE "Enter your choice:" TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               PERFORM READ-NEXT-INPUT
               IF PROGRAM-DONE = "Y"
                   CONTINUE
               ELSE
                   MOVE FUNCTION TRIM(INPUT-LINE TRAILING)
                       TO MENU-CHOICE
                   EVALUATE MENU-CHOICE
                       WHEN "1"
                       WHEN "2"
                       WHEN "3"
                       WHEN "4"
                       WHEN "5"
                           MOVE "This skill is under construction."
                               TO OUTPUT-MESSAGE
                           PERFORM WRITE-OUTPUT
                       WHEN "6"
                           CONTINUE
                       WHEN OTHER
                           MOVE "Invalid choice, please try again."
                               TO OUTPUT-MESSAGE
                           PERFORM WRITE-OUTPUT
                   END-EVALUATE
               END-IF
           END-PERFORM
           IF MENU-CHOICE = "6"
               MOVE SPACES TO MENU-CHOICE
           END-IF.
