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
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS PROFILE-FILE-STATUS.

           SELECT CONNECTION-FILE
               ASSIGN TO "connections.dat"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS CONNECTION-FILE-STATUS.

           SELECT OPTIONAL JOB-FILE
               ASSIGN TO "jobs.dat"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS JOB-FILE-STATUS.

           SELECT OPTIONAL SAVED-JOB-FILE
               ASSIGN TO DYNAMIC WS-SAVED-JOB-FILENAME
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS SAVED-JOB-FILE-STATUS.

       DATA DIVISION.
       FILE SECTION.

       FD  INPUT-FILE.
       01  INPUT-RECORD             PIC X(250).

       FD  OUTPUT-FILE.
       01  OUTPUT-RECORD            PIC X(300).

       FD  ACCOUNT-FILE.
       01  ACCOUNT-RECORD.
           05  ACC-USERNAME         PIC X(20).
           05  ACC-PASSWORD         PIC X(12).

       FD  PROFILE-FILE.
       01  PROFILE-RECORD           PIC X(250).

       FD  CONNECTION-FILE.
       01  CONNECTION-RECORD.
           05  CONN-SENDER          PIC X(20).
           05  CONN-RECIPIENT       PIC X(20).
           05  CONN-STATUS          PIC X.

       FD  JOB-FILE.
       01  JOB-RECORD.
           05  JOB-ID               PIC 9(6).
           05  JOB-POSTER           PIC X(20).
           05  JOB-TITLE            PIC X(100).
           05  JOB-DESCRIPTION      PIC X(200).
           05  JOB-EMPLOYER         PIC X(100).
           05  JOB-LOCATION         PIC X(100).
           05  JOB-SALARY           PIC X(50).

       FD  SAVED-JOB-FILE.
       01  SAVED-JOB-RECORD.
           05  SAVED-JOB-USER       PIC X(20).
           05  SAVED-JOB-ID         PIC 9(6).

       WORKING-STORAGE SECTION.

       01  INPUT-FILE-STATUS        PIC XX.
       01  OUTPUT-FILE-STATUS       PIC XX.
       01  ACCOUNT-FILE-STATUS      PIC XX.
       01  PROFILE-FILE-STATUS      PIC XX.

       01  CONNECTION-FILE-STATUS   PIC XX.
       01  JOB-FILE-STATUS          PIC XX.
       01  SAVED-JOB-FILE-STATUS    PIC XX.
       01  WS-PROFILE-FILENAME      PIC X(128).
       01  WS-SAVED-JOB-FILENAME    PIC X(128).

       01  WS-LAST-JOB-ID           PIC 9(6) VALUE ZERO.
       01  WS-JOB-EOF               PIC X.
       01  WS-JOB-IO-OK             PIC X.
       01  WS-JOB-VALID             PIC X.
       01  WS-JOB-PROMPT            PIC X(80).
       01  WS-JOB-LIMIT             PIC 9(3).
       01  WS-JOB-INPUT             PIC X(250).
       01  WS-JOB-MENU-CHOICE       PIC X(20).

       01  WS-JOB-DATA.
           05  WS-JOB-TITLE         PIC X(100).
           05  WS-JOB-DESCRIPTION   PIC X(200).
           05  WS-JOB-EMPLOYER      PIC X(100).
           05  WS-JOB-LOCATION      PIC X(100).
           05  WS-JOB-SALARY        PIC X(50).


       01  WS-LOOKUP-JOB-ID         PIC 9(6) VALUE ZERO.
       01  WS-JOB-FOUND            PIC X VALUE "N".
       01  WS-JOB-READ-OK          PIC X VALUE "Y".
       01  WS-RETRIEVED-JOB.
           05  WS-RETRIEVED-ID      PIC 9(6).
           05  WS-RETRIEVED-POSTER  PIC X(20).
           05  WS-RETRIEVED-TITLE   PIC X(100).
           05  WS-RETRIEVED-DESC    PIC X(200).
           05  WS-RETRIEVED-EMPLOYER PIC X(100).
           05  WS-RETRIEVED-LOCATION PIC X(100).
           05  WS-RETRIEVED-SALARY  PIC X(50).

      * SCRUM-228/229/230/231 - Saved jobs per user, persisted on disk
       01  WS-JOB-ID-OK             PIC X VALUE "N".
       01  WS-SAVED-FOUND           PIC X VALUE "N".
       01  WS-SAVED-HIT             PIC 99 VALUE 0.
       01  WS-SAVED-IDX             PIC 99.
       01  WS-SAVED-SHIFT           PIC 99.
       01  WS-SAVED-LIST-COUNT      PIC 99 VALUE 0.
       01  WS-UNSAVE-CHOICE         PIC X(20).
       01  SAVED-JOB-COUNT          PIC 99 VALUE 0.
       01  SAVED-JOB-TABLE.
           05  SAVED-JOB-ENTRY OCCURS 50 TIMES.
               10  T-SAVED-USER     PIC X(20).
               10  T-SAVED-JOB-ID   PIC 9(6).

       01  PROGRAM-DONE             PIC X VALUE "N".
       01  LOGIN-OK                 PIC X VALUE "N".
       01  CREATE-OK                PIC X VALUE "N".
       01  USERNAME-TAKEN           PIC X VALUE "N".
       01  PASSWORD-OK              PIC X VALUE "N".

       01  OUTPUT-MESSAGE           PIC X(300).
       01  INPUT-LINE               PIC X(250).
       01  MENU-CHOICE              PIC X(20).
       01  WS-SEARCH-MENU-CHOICE    PIC X(20).
       01  WS-PROFILE-MENU-CHOICE   PIC X(20).
       01  WS-SEND-CHOICE           PIC X(20).
       01  WS-REQUEST-OK            PIC X.
       01  PROFILE-STATE            PIC X.

       01  WS-USERNAME              PIC X(20).

      * Variables for saving searched username
       01  WS-SEARCH-USERNAME       PIC X(20).
       01  WS-USER-SEARCH-FIRST-NAME  PIC X(50).
       01  WS-USER-SEARCH-LAST-NAME   PIC X(50).
       01  WS-PASSWORD              PIC X(12).
       01  PASS-WORK                PIC X(250).
       01  ONE-CHAR                 PIC X.

       01  ACCOUNT-COUNT            PIC 99 VALUE 0.
       01  ACCOUNT-TABLE.
           05  ACCOUNT-ENTRY OCCURS 10 TIMES.
               10  T-USERNAME       PIC X(20).
               10  T-PASSWORD       PIC X(12).

       01  CONNECTION-COUNT         PIC 99 VALUE 0.
       01  CONNECTION-TABLE.
           05  CONNECTION-ENTRY OCCURS 20 TIMES.
               10  T-CONN-SENDER    PIC X(20).
               10  T-CONN-RECIPIENT PIC X(20).
               10  T-CONN-STATUS    PIC X.

       01  IDX                      PIC 99.
       01  WS-IDX                   PIC 9(2).
       01  WS-PENDING-COUNT         PIC 9(2).
       01  WS-CONN-IDX              PIC 99.
       01  WS-REQUEST-FOUND      PIC X(1).
       01  WS-PENDING-INDEX    OCCURS 20 TIMES PIC 9(4).
       01  WS-PENDING-CHOICE   PIC 9(2).
       01  WS-PENDING-ACTION   PIC X(1).
       01  WS-NETWORK-COUNT        PIC 99 VALUE 0.
       01  WS-PEER-USERNAME        PIC X(20).
       01  CHAR-IDX                 PIC 9(3).
       01  PASS-LEN                 PIC 9(3).
       01  HAS-UPPER                PIC 9.
       01  HAS-DIGIT                PIC 9.
       01  HAS-SPECIAL              PIC 9.
       01  ABOUT-ME-LEN             PIC 9(3).
       01  ABOUT-ME-OK              PIC X VALUE "N".
       01  PROFILE-PROMPT           PIC X(80).
       01  PROFILE-FIELD-LIMIT      PIC 9(3).
       01  WS-PROFILE-DATA.
           05  WS-ABOUT-ME              PIC X(200).

           05  WS-FIRST-NAME            PIC X(50).
           05  WS-LAST-NAME             PIC X(50).
           05  WS-PROFILE-UNIVERSITY    PIC X(100).
           05  WS-PROFILE-MAJOR         PIC X(100).
           05  WS-GRADUATION-YEAR       PIC X(4).

           05  EXPERIENCE-COUNT         PIC 9 VALUE 0.

           05  EXPERIENCE-TABLE.
               10  EXPERIENCE-ENTRY OCCURS 3 TIMES.
                   15  EXP-TITLE       PIC X(250).
                   15  EXP-COMPANY     PIC X(250).
                   15  EXP-DATES       PIC X(250).
                   15  EXP-DESCRIPTION PIC X(100).

           05  EDUCATION-COUNT          PIC 9 VALUE 0.

           05  EDUCATION-TABLE.
               10  EDUCATION-ENTRY OCCURS 3 TIMES.
                   15  EDU-DEGREE      PIC X(250).
                   15  EDU-UNIVERSITY  PIC X(250).
                   15  EDU-YEARS       PIC X(250).

       01  WS-SEARCH-IDX            PIC 99.
       01  WS-SEARCH-FULL-NAME      PIC X(250).
       01  WS-CANDIDATE-FULL-NAME   PIC X(101).
       01  WS-NAME-FOUND            PIC X.

      * Added more variables for saving searched profile information
      * NOTE: Use WS-SEARCH-USERNAME to idenify which profile to search
      * for.
       01  WS-SEARCH-PROFILE-DATA.
           05  WS-SEARCH-ABOUT-ME          PIC X(200).
           05  WS-SEARCH-FIRST-NAME        PIC X(50).
           05  WS-SEARCH-LAST-NAME         PIC X(50).
           05  WS-SEARCH-UNIVERSITY        PIC X(100).
           05  WS-SEARCH-MAJOR             PIC X(100).
           05  WS-SEARCH-GRADUATION-YEAR   PIC X(4).

           05  SEARCH-EXPERIENCE-COUNT     PIC 9 VALUE 0.

           05  SEARCH-EXPERIENCE-TABLE.
               10  SEARCH-EXPERIENCE-ENTRY OCCURS 3 TIMES.
                   15  SEARCH-EXP-TITLE       PIC X(250).
                   15  SEARCH-EXP-COMPANY     PIC X(250).
                   15  SEARCH-EXP-DATES       PIC X(250).
                   15  SEARCH-EXP-DESCRIPTION PIC X(100).

           05  SEARCH-EDUCATION-COUNT      PIC 9 VALUE 0.

           05  SEARCH-EDUCATION-TABLE.
               10  SEARCH-EDUCATION-ENTRY OCCURS 3 TIMES.
                   15  SEARCH-EDU-DEGREE      PIC X(250).
                   15  SEARCH-EDU-UNIVERSITY  PIC X(250).
                   15  SEARCH-EDU-YEARS       PIC X(250).

       PROCEDURE DIVISION.

       MAIN-PROCEDURE.
           PERFORM OPEN-INPUT-FILE
           PERFORM OPEN-OUTPUT-FILE
           PERFORM LOAD-ACCOUNTS
           PERFORM LOAD-CONNECTIONS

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
           PERFORM SAVE-CONNECTIONS
           PERFORM SAVE-SAVED-JOBS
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
                           IF ACCOUNT-COUNT < 10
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

       LOAD-CONNECTIONS.
           MOVE 0 TO CONNECTION-COUNT
           OPEN INPUT CONNECTION-FILE
           IF CONNECTION-FILE-STATUS = "00"
               PERFORM UNTIL CONNECTION-FILE-STATUS NOT = "00"
                   READ CONNECTION-FILE
                       AT END
                           MOVE "10" TO CONNECTION-FILE-STATUS
                       NOT AT END
                           IF CONNECTION-COUNT < 20
                               ADD 1 TO CONNECTION-COUNT
                               MOVE CONN-SENDER
                                   TO T-CONN-SENDER(CONNECTION-COUNT)
                               MOVE CONN-RECIPIENT
                                   TO T-CONN-RECIPIENT(CONNECTION-COUNT)
                               MOVE CONN-STATUS
                                   TO T-CONN-STATUS(CONNECTION-COUNT)
                           END-IF
                   END-READ
               END-PERFORM
               CLOSE CONNECTION-FILE
           END-IF.

       SAVE-CONNECTIONS.
           OPEN OUTPUT CONNECTION-FILE
           IF CONNECTION-FILE-STATUS = "00"
               PERFORM VARYING WS-CONN-IDX FROM 1 BY 1
                   UNTIL WS-CONN-IDX > CONNECTION-COUNT
                   MOVE T-CONN-SENDER(WS-CONN-IDX) TO CONN-SENDER
                   MOVE T-CONN-RECIPIENT(WS-CONN-IDX) TO CONN-RECIPIENT
                   MOVE T-CONN-STATUS(WS-CONN-IDX) TO CONN-STATUS
                   WRITE CONNECTION-RECORD
               END-PERFORM
           END-IF
           CLOSE CONNECTION-FILE.

       PROMPT-SEND-CONNECTION.
           MOVE SPACES TO WS-SEND-CHOICE
           PERFORM UNTIL PROGRAM-DONE = "Y"
               OR WS-SEND-CHOICE = "1"
               OR WS-SEND-CHOICE = "2"
               MOVE "1. Send a connection request" TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               MOVE "2. Do not send a request" TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               MOVE "Enter your choice:" TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               PERFORM READ-NEXT-INPUT
               IF PROGRAM-DONE NOT = "Y"
                   MOVE FUNCTION TRIM(INPUT-LINE TRAILING)
                       TO WS-SEND-CHOICE
                   IF WS-SEND-CHOICE = "1"
                       PERFORM SEND-CONNECTION-REQUEST
                   ELSE
                       IF WS-SEND-CHOICE NOT = "2"
                           MOVE "Invalid choice, please try again."
                               TO OUTPUT-MESSAGE
                           PERFORM WRITE-OUTPUT
                       END-IF
                   END-IF
               END-IF
           END-PERFORM.

       SEND-CONNECTION-REQUEST.
           PERFORM CHECK-CONNECTION-RULES
           IF WS-REQUEST-OK = "Y"
               ADD 1 TO CONNECTION-COUNT
               MOVE WS-USERNAME
                   TO T-CONN-SENDER(CONNECTION-COUNT)
               MOVE WS-SEARCH-USERNAME
                   TO T-CONN-RECIPIENT(CONNECTION-COUNT)
               MOVE "P" TO T-CONN-STATUS(CONNECTION-COUNT)
               PERFORM SAVE-CONNECTIONS
               MOVE "Connection request sent." TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
           END-IF.

       CHECK-CONNECTION-RULES.
           MOVE "Y" TO WS-REQUEST-OK
           PERFORM VARYING WS-CONN-IDX FROM 1 BY 1
               UNTIL WS-CONN-IDX > CONNECTION-COUNT
               OR WS-REQUEST-OK = "N"
               IF T-CONN-STATUS(WS-CONN-IDX) = "C"
                   IF FUNCTION TRIM(
                      T-CONN-SENDER(WS-CONN-IDX) TRAILING) =
                      FUNCTION TRIM(WS-USERNAME TRAILING)
                      AND FUNCTION TRIM(
                      T-CONN-RECIPIENT(WS-CONN-IDX) TRAILING) =
                      FUNCTION TRIM(WS-SEARCH-USERNAME TRAILING)
                       MOVE
                           "You are already connected with this user."
                           TO OUTPUT-MESSAGE
                       PERFORM WRITE-OUTPUT
                       MOVE "N" TO WS-REQUEST-OK
                   ELSE
                       IF FUNCTION TRIM(
                          T-CONN-SENDER(WS-CONN-IDX) TRAILING) =
                          FUNCTION TRIM(WS-SEARCH-USERNAME TRAILING)
                          AND FUNCTION TRIM(
                          T-CONN-RECIPIENT(WS-CONN-IDX) TRAILING) =
                          FUNCTION TRIM(WS-USERNAME TRAILING)
                           MOVE
                           "You are already connected with this user."
                               TO OUTPUT-MESSAGE
                           PERFORM WRITE-OUTPUT
                           MOVE "N" TO WS-REQUEST-OK
                       END-IF
                   END-IF
               END-IF
               IF WS-REQUEST-OK = "Y"
                   AND T-CONN-STATUS(WS-CONN-IDX) = "P"
                   IF FUNCTION TRIM(
                      T-CONN-SENDER(WS-CONN-IDX) TRAILING) =
                      FUNCTION TRIM(WS-SEARCH-USERNAME TRAILING)
                      AND FUNCTION TRIM(
                      T-CONN-RECIPIENT(WS-CONN-IDX) TRAILING) =
                      FUNCTION TRIM(WS-USERNAME TRAILING)
                       MOVE SPACES TO OUTPUT-MESSAGE
                       STRING
                           "This user has already sent you a "
                           "connection request."
                           DELIMITED BY SIZE
                           INTO OUTPUT-MESSAGE
                       PERFORM WRITE-OUTPUT
                       MOVE "N" TO WS-REQUEST-OK
                   END-IF
               END-IF
               IF WS-REQUEST-OK = "Y"
                   AND T-CONN-STATUS(WS-CONN-IDX) = "P"
                   IF FUNCTION TRIM(
                      T-CONN-SENDER(WS-CONN-IDX) TRAILING) =
                      FUNCTION TRIM(WS-USERNAME TRAILING)
                      AND FUNCTION TRIM(
                      T-CONN-RECIPIENT(WS-CONN-IDX) TRAILING) =
                      FUNCTION TRIM(WS-SEARCH-USERNAME TRAILING)
                       MOVE SPACES TO OUTPUT-MESSAGE
                       STRING
                           "You have already sent a connection "
                           "request to this user."
                           DELIMITED BY SIZE
                           INTO OUTPUT-MESSAGE
                       PERFORM WRITE-OUTPUT
                       MOVE "N" TO WS-REQUEST-OK
                   END-IF
               END-IF
               IF WS-REQUEST-OK = "Y"
                   AND T-CONN-STATUS(WS-CONN-IDX) = "D"
                   IF FUNCTION TRIM(
                      T-CONN-SENDER(WS-CONN-IDX) TRAILING) =
                      FUNCTION TRIM(WS-USERNAME TRAILING)
                      AND FUNCTION TRIM(
                      T-CONN-RECIPIENT(WS-CONN-IDX) TRAILING) =
                      FUNCTION TRIM(WS-SEARCH-USERNAME TRAILING)
                       MOVE SPACES TO OUTPUT-MESSAGE
                       STRING
                           "This user has already rejected your "
                           "connection request."
                           DELIMITED BY SIZE
                           INTO OUTPUT-MESSAGE
                       PERFORM WRITE-OUTPUT
                       MOVE "N" TO WS-REQUEST-OK
                   END-IF
               END-IF
           END-PERFORM
           IF WS-REQUEST-OK = "Y"
               AND CONNECTION-COUNT >= 20
               MOVE SPACES TO OUTPUT-MESSAGE
               STRING
                   "No more connection requests can be stored."
                   DELIMITED BY SIZE
                   INTO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               MOVE "N" TO WS-REQUEST-OK
           END-IF.

       PENDING-REQUESTS.
           MOVE 0 TO WS-PENDING-COUNT
           MOVE "Pending Connection Requests:" TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT

           PERFORM VARYING WS-IDX FROM 1 BY 1
               UNTIL WS-IDX > CONNECTION-COUNT

               IF T-CONN-RECIPIENT(WS-IDX) = WS-USERNAME
                   AND T-CONN-STATUS(WS-IDX) = "P"

                   ADD 1 TO WS-PENDING-COUNT
                   MOVE WS-IDX TO WS-PENDING-INDEX(WS-PENDING-COUNT)
                   STRING
                       WS-PENDING-COUNT      DELIMITED BY SIZE
                       ". Request from: "    DELIMITED BY SIZE
                       T-CONN-SENDER(WS-IDX) DELIMITED BY SIZE
                       INTO OUTPUT-MESSAGE
                   END-STRING
                   PERFORM WRITE-OUTPUT

               END-IF

           END-PERFORM

           IF WS-PENDING-COUNT = 0
               MOVE "No pending requests found."
                   TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
           ELSE
               MOVE SPACES TO OUTPUT-MESSAGE
               STRING
                   "Enter the number of a request to respond to "
                   "(0 to cancel): "
                   DELIMITED BY SIZE
                   INTO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               PERFORM READ-NEXT-INPUT
               MOVE FUNCTION TRIM(INPUT-LINE TRAILING)
                   TO WS-PENDING-CHOICE

               IF WS-PENDING-CHOICE > 0
                   AND WS-PENDING-CHOICE <= WS-PENDING-COUNT

                   MOVE WS-PENDING-INDEX(WS-PENDING-CHOICE)
                       TO WS-CONN-IDX
                   MOVE T-CONN-SENDER(WS-CONN-IDX)
                       TO WS-SEARCH-USERNAME

                   MOVE "Enter A to Accept or R to Reject: "
                       TO OUTPUT-MESSAGE
                   PERFORM WRITE-OUTPUT
                   PERFORM READ-NEXT-INPUT
                   MOVE FUNCTION TRIM(INPUT-LINE TRAILING)
                       TO WS-PENDING-ACTION

                   EVALUATE WS-PENDING-ACTION
                       WHEN "A"
                       WHEN "a"
                           PERFORM ACCEPT-CONNECTION-REQUEST
                       WHEN "R"
                       WHEN "r"
                           PERFORM REJECT-CONNECTION-REQUEST
                       WHEN OTHER
                           MOVE "Invalid option. No action taken."
                               TO OUTPUT-MESSAGE
                           PERFORM WRITE-OUTPUT
                   END-EVALUATE

               END-IF
           END-IF.


      * updates connection request status to "c" if accepted.
       ACCEPT-CONNECTION-REQUEST.
           MOVE "N" TO WS-REQUEST-FOUND
           PERFORM VARYING WS-CONN-IDX FROM 1 BY 1
               UNTIL WS-CONN-IDX > CONNECTION-COUNT
               OR WS-REQUEST-FOUND = "Y"

               IF T-CONN-STATUS(WS-CONN-IDX) = "P"
                   AND FUNCTION TRIM(
                      T-CONN-SENDER(WS-CONN-IDX) TRAILING) =
                      FUNCTION TRIM(WS-SEARCH-USERNAME TRAILING)
                   AND FUNCTION TRIM(
                      T-CONN-RECIPIENT(WS-CONN-IDX) TRAILING) =
                      FUNCTION TRIM(WS-USERNAME TRAILING)

                   MOVE "C" TO T-CONN-STATUS(WS-CONN-IDX)
                   MOVE "Y" TO WS-REQUEST-FOUND

               END-IF

           END-PERFORM

           IF WS-REQUEST-FOUND = "Y"
               PERFORM SAVE-CONNECTIONS
               MOVE SPACES TO OUTPUT-MESSAGE
               STRING
                   "You are now connected with "
                   DELIMITED BY SIZE
                   FUNCTION TRIM(WS-SEARCH-USERNAME TRAILING)
                   DELIMITED BY SIZE
                   "."
                   DELIMITED BY SIZE
                   INTO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
           ELSE
               MOVE "No pending request found from this user."
                   TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
           END-IF.

      * updates connection request status to "d" if rejected.
       REJECT-CONNECTION-REQUEST.
           MOVE "N" TO WS-REQUEST-FOUND
           PERFORM VARYING WS-CONN-IDX FROM 1 BY 1
               UNTIL WS-CONN-IDX > CONNECTION-COUNT
               OR WS-REQUEST-FOUND = "Y"

               IF T-CONN-STATUS(WS-CONN-IDX) = "P"
                   AND FUNCTION TRIM(
                      T-CONN-SENDER(WS-CONN-IDX) TRAILING) =
                      FUNCTION TRIM(WS-SEARCH-USERNAME TRAILING)
                   AND FUNCTION TRIM(
                      T-CONN-RECIPIENT(WS-CONN-IDX) TRAILING) =
                      FUNCTION TRIM(WS-USERNAME TRAILING)

                   MOVE "D" TO T-CONN-STATUS(WS-CONN-IDX)
                   MOVE "Y" TO WS-REQUEST-FOUND

               END-IF

           END-PERFORM

           IF WS-REQUEST-FOUND = "Y"
               PERFORM SAVE-CONNECTIONS
               MOVE SPACES TO OUTPUT-MESSAGE
               STRING
                   "Connection request from "
                   DELIMITED BY SIZE
                   FUNCTION TRIM(WS-SEARCH-USERNAME TRAILING)
                   DELIMITED BY SIZE
                   " has been declined."
                   DELIMITED BY SIZE
                   INTO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
           ELSE
               MOVE "No pending request found from this user."
                   TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
           END-IF.

           COPY "ViewNetwork.cpy".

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
           IF ACCOUNT-COUNT >= 10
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
      * Create the Profiles directory if it doesn't exist
               RETURNING OMITTED
           PERFORM SET-PROFILE-FILENAME
           OPEN OUTPUT PROFILE-FILE
           IF PROFILE-FILE-STATUS = "00"
               CLOSE PROFILE-FILE
           END-IF.

       SET-PROFILE-FILENAME.
      * Set the profile filename based on the username
           MOVE FUNCTION CONCATENATE("Profiles/"
               FUNCTION TRIM(WS-USERNAME TRAILING) ".dat")
               TO WS-PROFILE-FILENAME.

       SET-SEARCH-PROFILE-FILENAME.
           MOVE FUNCTION CONCATENATE("Profiles/"
               FUNCTION TRIM(WS-SEARCH-USERNAME TRAILING) ".dat")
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

                           PERFORM LOAD-SAVED-JOBS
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
               MOVE "6. View Connection Requests" TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               MOVE "7. View My Network" TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               MOVE "8. Logout" TO OUTPUT-MESSAGE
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
                           PERFORM JOB-SEARCH-MENU
                       WHEN "2"
                           PERFORM FIND-SOMEONE
                       WHEN "3"
                           PERFORM SKILLS-MENU
                       WHEN "4"
      * Check if the profile exists before viewing or creating it
                           IF PROFILE-STATE = "Y"
                               PERFORM VIEW-PROFILE
                           ELSE
                               PERFORM CREATE-PROFILE
                           END-IF
                       WHEN "5"
                           PERFORM EDIT-PROFILE
                       WHEN "6"
                           PERFORM PENDING-REQUESTS
                       WHEN "7"
                           PERFORM VIEW-NETWORK
                       WHEN "8"
                           PERFORM SAVE-SAVED-JOBS
                           MOVE "Y" TO PROGRAM-DONE
                       WHEN OTHER
                           MOVE "Invalid choice, please try again."
                               TO OUTPUT-MESSAGE
                           PERFORM WRITE-OUTPUT
                   END-EVALUATE
               END-IF
           END-PERFORM.

      * SCRUM-136 - Prompt for searched first and last name
      * Moves the user input for both first and last name to the
      * WS-USER-SEARCH-FIRST-NAME and WS-USER-SEARCH-LAST-NAME variables
      * So you can use that to search for the profile if it exists.
       USER-SEARCH-NAME.
           INITIALIZE WS-USER-SEARCH-FIRST-NAME
               WS-USER-SEARCH-LAST-NAME
           MOVE "Enter the first name to search for:"
               TO PROFILE-PROMPT
           MOVE 50 TO PROFILE-FIELD-LIMIT
           PERFORM NAME-INPUT-RECEIVER
           IF PROGRAM-DONE = "Y"
               EXIT PARAGRAPH
           END-IF
           MOVE FUNCTION TRIM(INPUT-LINE TRAILING)
               TO WS-USER-SEARCH-FIRST-NAME
           MOVE "Enter the last name to search for:"
               TO PROFILE-PROMPT
           MOVE 50 TO PROFILE-FIELD-LIMIT
           PERFORM NAME-INPUT-RECEIVER
           IF PROGRAM-DONE NOT = "Y"
               MOVE FUNCTION TRIM(INPUT-LINE TRAILING)
                   TO WS-USER-SEARCH-LAST-NAME
           END-IF.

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
           PERFORM LOAD-PROFILE
           PERFORM SHOW-PROFILE
           PERFORM PROFILE-RETURN-MENU.

       LOAD-PROFILE.
           INITIALIZE WS-PROFILE-DATA
           PERFORM SET-PROFILE-FILENAME
           OPEN INPUT PROFILE-FILE
           IF PROFILE-FILE-STATUS NOT = "00"
               EXIT PARAGRAPH
           END-IF
           PERFORM READ-PROFILE-FIELD
           MOVE PROFILE-RECORD TO WS-ABOUT-ME
           PERFORM READ-PROFILE-FIELD
           MOVE PROFILE-RECORD TO WS-FIRST-NAME
           PERFORM READ-PROFILE-FIELD
           MOVE PROFILE-RECORD TO WS-LAST-NAME
           PERFORM READ-PROFILE-FIELD
           MOVE PROFILE-RECORD TO WS-PROFILE-UNIVERSITY
           PERFORM READ-PROFILE-FIELD
           MOVE PROFILE-RECORD TO WS-PROFILE-MAJOR
           PERFORM READ-PROFILE-FIELD
           MOVE PROFILE-RECORD TO WS-GRADUATION-YEAR
           PERFORM READ-PROFILE-FIELD
           MOVE PROFILE-RECORD TO EXPERIENCE-COUNT
           PERFORM VARYING IDX FROM 1 BY 1 UNTIL IDX > 3
               PERFORM READ-PROFILE-FIELD
               MOVE PROFILE-RECORD TO EXP-TITLE(IDX)
               PERFORM READ-PROFILE-FIELD
               MOVE PROFILE-RECORD TO EXP-COMPANY(IDX)
               PERFORM READ-PROFILE-FIELD
               MOVE PROFILE-RECORD TO EXP-DATES(IDX)
               PERFORM READ-PROFILE-FIELD
               MOVE PROFILE-RECORD TO EXP-DESCRIPTION(IDX)
           END-PERFORM
           PERFORM READ-PROFILE-FIELD
           MOVE PROFILE-RECORD TO EDUCATION-COUNT
           PERFORM VARYING IDX FROM 1 BY 1 UNTIL IDX > 3
               PERFORM READ-PROFILE-FIELD
               MOVE PROFILE-RECORD TO EDU-DEGREE(IDX)
               PERFORM READ-PROFILE-FIELD
               MOVE PROFILE-RECORD TO EDU-UNIVERSITY(IDX)
               PERFORM READ-PROFILE-FIELD
               MOVE PROFILE-RECORD TO EDU-YEARS(IDX)
           END-PERFORM
           IF PROFILE-FILE-STATUS NOT = "00"
               INITIALIZE WS-PROFILE-DATA
           END-IF
           CLOSE PROFILE-FILE
           IF EXPERIENCE-COUNT IS NOT NUMERIC
               OR EDUCATION-COUNT IS NOT NUMERIC
               INITIALIZE WS-PROFILE-DATA
           ELSE
               IF EXPERIENCE-COUNT > 3 OR EDUCATION-COUNT > 3
                   INITIALIZE WS-PROFILE-DATA
               END-IF
           END-IF.

       CREATE-PROFILE.
           IF PROFILE-STATE = "Y"
               MOVE "------------- Edit Profile -------------"
                   TO OUTPUT-MESSAGE
           ELSE
               MOVE "------------- Create Profile -------------"
                   TO OUTPUT-MESSAGE
           END-IF
           PERFORM WRITE-OUTPUT
           INITIALIZE WS-PROFILE-DATA
           PERFORM PROMPT-PROFILE-NAME
           MOVE "Enter University/College:" TO PROFILE-PROMPT
           MOVE 100 TO PROFILE-FIELD-LIMIT
           PERFORM PROMPT-PROFILE-FIELD
           MOVE INPUT-LINE TO WS-PROFILE-UNIVERSITY
           MOVE "Enter Major:" TO PROFILE-PROMPT
           PERFORM PROMPT-PROFILE-FIELD
           MOVE INPUT-LINE TO WS-PROFILE-MAJOR
           PERFORM PROMPT-GRADUATION-YEAR
           IF PROGRAM-DONE NOT = "Y"
               PERFORM PROMPT-ABOUT-ME
               PERFORM PROMPT-EXPERIENCE
               PERFORM PROMPT-EDUCATION
           END-IF
           IF PROGRAM-DONE NOT = "Y"
               PERFORM SAVE-PROFILE
               PERFORM PROFILE-RETURN-MENU
           END-IF.

      * SCRUM-142 - Search again or return to the logged-in menu
       PROFILE-SEARCH-RETURN-MENU.
           MOVE SPACES TO WS-SEARCH-MENU-CHOICE
           PERFORM UNTIL PROGRAM-DONE = "Y"
               OR WS-SEARCH-MENU-CHOICE = "1"
               OR WS-SEARCH-MENU-CHOICE = "2"
               MOVE "1. Search again" TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               MOVE "2. Return to main menu" TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               MOVE "Enter your choice:" TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               PERFORM READ-NEXT-INPUT
               IF PROGRAM-DONE NOT = "Y"
                   MOVE FUNCTION TRIM(INPUT-LINE TRAILING)
                       TO WS-SEARCH-MENU-CHOICE
                   IF WS-SEARCH-MENU-CHOICE NOT = "1"
                       AND WS-SEARCH-MENU-CHOICE NOT = "2"
                       MOVE "Invalid choice, please try again."
                           TO OUTPUT-MESSAGE
                       PERFORM WRITE-OUTPUT
                   END-IF
               END-IF
           END-PERFORM.

      * SCRUM-143 - Return to main menu function (can be reused)
       PROFILE-RETURN-MENU.
           MOVE SPACES TO WS-PROFILE-MENU-CHOICE
           PERFORM UNTIL PROGRAM-DONE = "Y"
               OR WS-PROFILE-MENU-CHOICE = "2"
               MOVE "Press 2 to return to the main menu:"
                   TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               PERFORM READ-NEXT-INPUT
               IF PROGRAM-DONE NOT = "Y"
                   MOVE FUNCTION TRIM(INPUT-LINE TRAILING)
                       TO WS-PROFILE-MENU-CHOICE
                   IF WS-PROFILE-MENU-CHOICE NOT = "2"
                       MOVE "Invalid choice, please try again."
                           TO OUTPUT-MESSAGE
                       PERFORM WRITE-OUTPUT
                   END-IF
               END-IF
           END-PERFORM.

      * SCRUM-146 - Validate first and last name search input
      * Copy of PROMPT-PROFILE-FIELD with a different
      * error message
       NAME-INPUT-RECEIVER.
           PERFORM UNTIL PROGRAM-DONE = "Y"
               MOVE PROFILE-PROMPT TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               PERFORM READ-NEXT-INPUT
               IF PROGRAM-DONE = "Y" EXIT PERFORM END-IF
               IF INPUT-LINE = SPACES
                   MOVE "Name is required." TO OUTPUT-MESSAGE
                   PERFORM WRITE-OUTPUT
               ELSE
                   IF FUNCTION LENGTH(
                       FUNCTION TRIM(INPUT-LINE TRAILING)) >
                       PROFILE-FIELD-LIMIT
                       MOVE "Character limit exceeded."
                           TO OUTPUT-MESSAGE
                       PERFORM WRITE-OUTPUT
                   ELSE
                       EXIT PERFORM
                   END-IF
               END-IF
           END-PERFORM.
       PROMPT-PROFILE-NAME.
           MOVE "Enter First Name:"
               TO PROFILE-PROMPT
           MOVE 50 TO PROFILE-FIELD-LIMIT
           PERFORM PROMPT-PROFILE-FIELD
           MOVE INPUT-LINE TO WS-FIRST-NAME
           MOVE "Enter Last Name:" TO PROFILE-PROMPT
           PERFORM PROMPT-PROFILE-FIELD
           MOVE INPUT-LINE TO WS-LAST-NAME.

       PROMPT-PROFILE-FIELD.
           PERFORM UNTIL PROGRAM-DONE = "Y"
               MOVE PROFILE-PROMPT TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               PERFORM READ-NEXT-INPUT
               IF PROGRAM-DONE = "Y" EXIT PERFORM END-IF
               IF INPUT-LINE NOT = SPACES AND FUNCTION LENGTH(
                   FUNCTION TRIM(INPUT-LINE TRAILING))
                   <= PROFILE-FIELD-LIMIT
                   EXIT PERFORM
               END-IF
               MOVE "Required field is blank or too long."
                   TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
           END-PERFORM.

       PROMPT-GRADUATION-YEAR.
           MOVE "Enter Graduation Year (2026-2033):"
               TO PROFILE-PROMPT
           MOVE 4 TO PROFILE-FIELD-LIMIT
           PERFORM UNTIL PROGRAM-DONE = "Y"
               PERFORM PROMPT-PROFILE-FIELD
               IF PROGRAM-DONE = "Y" EXIT PERFORM END-IF
               MOVE INPUT-LINE TO WS-GRADUATION-YEAR
               IF WS-GRADUATION-YEAR IS NUMERIC
                   AND WS-GRADUATION-YEAR >= "2026"
                   AND WS-GRADUATION-YEAR <= "2033"
                   EXIT PERFORM
               END-IF
               MOVE "Enter a four-digit year from 2026 to 2033."
                   TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
           END-PERFORM.

       SAVE-PROFILE.
           PERFORM SET-PROFILE-FILENAME
           CALL "CBL_CREATE_DIR" USING Z"Profiles"
               RETURNING OMITTED
           OPEN OUTPUT PROFILE-FILE
           IF PROFILE-FILE-STATUS NOT = "00"
               EXIT PARAGRAPH
           END-IF
           MOVE WS-ABOUT-ME TO PROFILE-RECORD
           PERFORM WRITE-PROFILE-FIELD
           MOVE WS-FIRST-NAME TO PROFILE-RECORD
           PERFORM WRITE-PROFILE-FIELD
           MOVE WS-LAST-NAME TO PROFILE-RECORD
           PERFORM WRITE-PROFILE-FIELD
           MOVE WS-PROFILE-UNIVERSITY TO PROFILE-RECORD
           PERFORM WRITE-PROFILE-FIELD
           MOVE WS-PROFILE-MAJOR TO PROFILE-RECORD
           PERFORM WRITE-PROFILE-FIELD
           MOVE WS-GRADUATION-YEAR TO PROFILE-RECORD
           PERFORM WRITE-PROFILE-FIELD
           MOVE EXPERIENCE-COUNT TO PROFILE-RECORD
           PERFORM WRITE-PROFILE-FIELD
           PERFORM VARYING IDX FROM 1 BY 1 UNTIL IDX > 3
               MOVE EXP-TITLE(IDX) TO PROFILE-RECORD
               PERFORM WRITE-PROFILE-FIELD
               MOVE EXP-COMPANY(IDX) TO PROFILE-RECORD
               PERFORM WRITE-PROFILE-FIELD
               MOVE EXP-DATES(IDX) TO PROFILE-RECORD
               PERFORM WRITE-PROFILE-FIELD
               MOVE EXP-DESCRIPTION(IDX) TO PROFILE-RECORD
               PERFORM WRITE-PROFILE-FIELD
           END-PERFORM
           MOVE EDUCATION-COUNT TO PROFILE-RECORD
           PERFORM WRITE-PROFILE-FIELD
           PERFORM VARYING IDX FROM 1 BY 1 UNTIL IDX > 3
               MOVE EDU-DEGREE(IDX) TO PROFILE-RECORD
               PERFORM WRITE-PROFILE-FIELD
               MOVE EDU-UNIVERSITY(IDX) TO PROFILE-RECORD
               PERFORM WRITE-PROFILE-FIELD
               MOVE EDU-YEARS(IDX) TO PROFILE-RECORD
               PERFORM WRITE-PROFILE-FIELD
           END-PERFORM
           IF PROFILE-FILE-STATUS = "00"
               MOVE "Profile saved successfully." TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
           END-IF
           CLOSE PROFILE-FILE.

       READ-PROFILE-FIELD.
           IF PROFILE-FILE-STATUS = "00"
               READ PROFILE-FILE
           END-IF.

       FIND-SOMEONE.
           MOVE "1" TO WS-SEARCH-MENU-CHOICE
           PERFORM UNTIL PROGRAM-DONE = "Y"
               OR WS-SEARCH-MENU-CHOICE = "2"
               PERFORM USER-SEARCH-NAME
               IF PROGRAM-DONE NOT = "Y"
                   MOVE FUNCTION CONCATENATE(
                       FUNCTION TRIM(
                           WS-USER-SEARCH-FIRST-NAME TRAILING) " "
                       FUNCTION TRIM(
                           WS-USER-SEARCH-LAST-NAME TRAILING))
                       TO WS-SEARCH-FULL-NAME
                   MOVE "N" TO WS-NAME-FOUND
                   PERFORM SCAN-STORED-NAMES
                   IF WS-NAME-FOUND NOT = "Y"
                       MOVE "No one by that name could be found."
                           TO OUTPUT-MESSAGE
                       PERFORM WRITE-OUTPUT
                   ELSE
                       PERFORM SHOW-SEARCHED-PROFILE
                       PERFORM PROMPT-SEND-CONNECTION
                   END-IF
                   PERFORM PROFILE-SEARCH-RETURN-MENU
               END-IF
           END-PERFORM.

       SCAN-STORED-NAMES.
           PERFORM VARYING WS-SEARCH-IDX FROM 1 BY 1
               UNTIL WS-SEARCH-IDX > ACCOUNT-COUNT
               OR WS-NAME-FOUND = "Y"
               IF FUNCTION TRIM(T-USERNAME(WS-SEARCH-IDX) TRAILING) =
                  FUNCTION TRIM(WS-USERNAME TRAILING)
                   CONTINUE
               ELSE
                   MOVE T-USERNAME(WS-SEARCH-IDX)
                       TO WS-SEARCH-USERNAME
                   PERFORM LOAD-SEARCH-NAME
                   PERFORM COMPARE-SEARCH-NAME
               END-IF
           END-PERFORM.

       COMPARE-SEARCH-NAME.
           IF WS-SEARCH-FIRST-NAME = SPACES
               OR WS-SEARCH-LAST-NAME = SPACES
               EXIT PARAGRAPH
           END-IF
           MOVE FUNCTION CONCATENATE(
               FUNCTION TRIM(WS-SEARCH-FIRST-NAME TRAILING) " "
               FUNCTION TRIM(WS-SEARCH-LAST-NAME TRAILING))
               TO WS-CANDIDATE-FULL-NAME
           IF FUNCTION TRIM(WS-SEARCH-FULL-NAME TRAILING) =
              FUNCTION TRIM(WS-CANDIDATE-FULL-NAME TRAILING)
               MOVE "Y" TO WS-NAME-FOUND
           END-IF.

       LOAD-SEARCH-NAME.
           INITIALIZE WS-SEARCH-PROFILE-DATA
           PERFORM SET-SEARCH-PROFILE-FILENAME
           OPEN INPUT PROFILE-FILE
           IF PROFILE-FILE-STATUS NOT = "00"
               PERFORM SET-PROFILE-FILENAME
               EXIT PARAGRAPH
           END-IF
           PERFORM READ-PROFILE-FIELD
           MOVE PROFILE-RECORD TO WS-SEARCH-ABOUT-ME
           PERFORM READ-PROFILE-FIELD
           MOVE PROFILE-RECORD TO WS-SEARCH-FIRST-NAME
           PERFORM READ-PROFILE-FIELD
           MOVE PROFILE-RECORD TO WS-SEARCH-LAST-NAME
           PERFORM READ-PROFILE-FIELD
           MOVE PROFILE-RECORD TO WS-SEARCH-UNIVERSITY
           PERFORM READ-PROFILE-FIELD
           MOVE PROFILE-RECORD TO WS-SEARCH-MAJOR
           PERFORM READ-PROFILE-FIELD
           MOVE PROFILE-RECORD TO WS-SEARCH-GRADUATION-YEAR
           PERFORM READ-PROFILE-FIELD
           MOVE PROFILE-RECORD TO SEARCH-EXPERIENCE-COUNT
           PERFORM VARYING IDX FROM 1 BY 1 UNTIL IDX > 3
               PERFORM READ-PROFILE-FIELD
               MOVE PROFILE-RECORD TO SEARCH-EXP-TITLE(IDX)
               PERFORM READ-PROFILE-FIELD
               MOVE PROFILE-RECORD TO SEARCH-EXP-COMPANY(IDX)
               PERFORM READ-PROFILE-FIELD
               MOVE PROFILE-RECORD TO SEARCH-EXP-DATES(IDX)
               PERFORM READ-PROFILE-FIELD
               MOVE PROFILE-RECORD TO SEARCH-EXP-DESCRIPTION(IDX)
           END-PERFORM
           PERFORM READ-PROFILE-FIELD
           MOVE PROFILE-RECORD TO SEARCH-EDUCATION-COUNT
           PERFORM VARYING IDX FROM 1 BY 1 UNTIL IDX > 3
               PERFORM READ-PROFILE-FIELD
               MOVE PROFILE-RECORD TO SEARCH-EDU-DEGREE(IDX)
               PERFORM READ-PROFILE-FIELD
               MOVE PROFILE-RECORD TO SEARCH-EDU-UNIVERSITY(IDX)
               PERFORM READ-PROFILE-FIELD
               MOVE PROFILE-RECORD TO SEARCH-EDU-YEARS(IDX)
           END-PERFORM
           IF PROFILE-FILE-STATUS NOT = "00"
               INITIALIZE WS-SEARCH-PROFILE-DATA
           END-IF
           CLOSE PROFILE-FILE
           IF SEARCH-EXPERIENCE-COUNT IS NOT NUMERIC
               OR SEARCH-EDUCATION-COUNT IS NOT NUMERIC
               INITIALIZE WS-SEARCH-PROFILE-DATA
           ELSE
               IF SEARCH-EXPERIENCE-COUNT > 3
                   OR SEARCH-EDUCATION-COUNT > 3
                   INITIALIZE WS-SEARCH-PROFILE-DATA
               END-IF
           END-IF
           PERFORM SET-PROFILE-FILENAME.

       WRITE-PROFILE-FIELD.
           IF PROFILE-FILE-STATUS = "00"
               WRITE PROFILE-RECORD
           END-IF.

       PROMPT-ABOUT-ME.
               MOVE "N" TO ABOUT-ME-OK

               PERFORM UNTIL ABOUT-ME-OK = "Y"
                   MOVE
                       "Enter About Me (optional, max 200 chars, "
                       TO OUTPUT-MESSAGE

                   STRING
                       FUNCTION TRIM(OUTPUT-MESSAGE TRAILING)
                           DELIMITED BY SIZE
                       "enter blank line to skip):"
                           DELIMITED BY SIZE
                       INTO OUTPUT-MESSAGE
                   END-STRING

                   PERFORM WRITE-OUTPUT
                   PERFORM READ-NEXT-INPUT

                   IF PROGRAM-DONE = "Y"
                       MOVE "Y" TO ABOUT-ME-OK
                   ELSE
                       MOVE FUNCTION LENGTH(
                           FUNCTION TRIM(INPUT-LINE TRAILING))
                           TO ABOUT-ME-LEN

                       IF ABOUT-ME-LEN = 0
                           MOVE SPACES TO WS-ABOUT-ME
                           MOVE "Y" TO ABOUT-ME-OK
                       ELSE
                           IF ABOUT-ME-LEN <= 200
                               MOVE FUNCTION TRIM(
                                   INPUT-LINE TRAILING)
                                   TO WS-ABOUT-ME
                               MOVE "Y" TO ABOUT-ME-OK
                           ELSE
                               MOVE
                                   "Must be 200 characters or less."
                                   TO OUTPUT-MESSAGE
                               PERFORM WRITE-OUTPUT
                           END-IF
                       END-IF
                   END-IF
               END-PERFORM.

       PROMPT-EXPERIENCE.
           MOVE 0 TO EXPERIENCE-COUNT
           INITIALIZE EXPERIENCE-TABLE
           PERFORM UNTIL EXPERIENCE-COUNT >= 3
               OR PROGRAM-DONE = "Y"
               MOVE "Experience: enter ADD or DONE (max 3 entries)."
                   TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               PERFORM READ-NEXT-INPUT
               IF PROGRAM-DONE = "Y" EXIT PERFORM END-IF
               EVALUATE FUNCTION UPPER-CASE(
                   FUNCTION TRIM(INPUT-LINE))
                   WHEN "DONE"
                       EXIT PERFORM
                   WHEN "ADD"
                       ADD 1 TO EXPERIENCE-COUNT
                       PERFORM PROMPT-EXPERIENCE-TITLE
                       PERFORM PROMPT-EXPERIENCE-COMPANY
                       PERFORM PROMPT-EXPERIENCE-DATES
                       PERFORM PROMPT-EXPERIENCE-DESC
                   WHEN OTHER
                       MOVE "Please enter ADD or DONE."
                           TO OUTPUT-MESSAGE
                       PERFORM WRITE-OUTPUT
               END-EVALUATE
           END-PERFORM.

       PROMPT-EXPERIENCE-TITLE.
           MOVE SPACES TO
               EXP-TITLE(EXPERIENCE-COUNT)

           PERFORM UNTIL
               EXP-TITLE(EXPERIENCE-COUNT)
                   NOT = SPACES
               OR PROGRAM-DONE = "Y"

               MOVE SPACES TO OUTPUT-MESSAGE

               STRING
                   "Experience #"
                       DELIMITED BY SIZE
                   EXPERIENCE-COUNT
                       DELIMITED BY SIZE
                   " - Title:"
                       DELIMITED BY SIZE
                   INTO OUTPUT-MESSAGE
               END-STRING

               PERFORM WRITE-OUTPUT
               PERFORM READ-NEXT-INPUT

               IF PROGRAM-DONE NOT = "Y"
                   MOVE FUNCTION TRIM(
                       INPUT-LINE TRAILING)
                       TO EXP-TITLE(
                           EXPERIENCE-COUNT)

                   IF EXP-TITLE(
                       EXPERIENCE-COUNT) = SPACES
                       MOVE "Title is required."
                           TO OUTPUT-MESSAGE
                       PERFORM WRITE-OUTPUT
                   END-IF
               END-IF
           END-PERFORM.

       PROMPT-EXPERIENCE-COMPANY.
           MOVE SPACES TO
               EXP-COMPANY(EXPERIENCE-COUNT)

           PERFORM UNTIL
               EXP-COMPANY(EXPERIENCE-COUNT)
                   NOT = SPACES
               OR PROGRAM-DONE = "Y"

               MOVE SPACES TO OUTPUT-MESSAGE

               STRING
                   "Experience #"
                       DELIMITED BY SIZE
                   EXPERIENCE-COUNT
                       DELIMITED BY SIZE
                   " - Company/Organization:"
                       DELIMITED BY SIZE
                   INTO OUTPUT-MESSAGE
               END-STRING

               PERFORM WRITE-OUTPUT
               PERFORM READ-NEXT-INPUT

               IF PROGRAM-DONE NOT = "Y"
                   MOVE FUNCTION TRIM(
                       INPUT-LINE TRAILING)
                       TO EXP-COMPANY(
                           EXPERIENCE-COUNT)

                   IF EXP-COMPANY(
                       EXPERIENCE-COUNT) = SPACES
                       MOVE "Company/Organization is required."
                           TO OUTPUT-MESSAGE
                       PERFORM WRITE-OUTPUT
                   END-IF
               END-IF
           END-PERFORM.

       PROMPT-EXPERIENCE-DATES.
           MOVE SPACES TO
               EXP-DATES(EXPERIENCE-COUNT)

           PERFORM UNTIL
               EXP-DATES(EXPERIENCE-COUNT)
                   NOT = SPACES
               OR PROGRAM-DONE = "Y"

               MOVE SPACES TO OUTPUT-MESSAGE

               STRING
                   "Experience #"
                       DELIMITED BY SIZE
                   EXPERIENCE-COUNT
                       DELIMITED BY SIZE
                   " - Dates:"
                       DELIMITED BY SIZE
                   INTO OUTPUT-MESSAGE
               END-STRING

               PERFORM WRITE-OUTPUT
               PERFORM READ-NEXT-INPUT

               IF PROGRAM-DONE NOT = "Y"
                   MOVE FUNCTION TRIM(
                       INPUT-LINE TRAILING)
                       TO EXP-DATES(
                           EXPERIENCE-COUNT)

                   IF EXP-DATES(
                       EXPERIENCE-COUNT) = SPACES
                       MOVE "Dates are required."
                           TO OUTPUT-MESSAGE
                       PERFORM WRITE-OUTPUT
                   END-IF
               END-IF
           END-PERFORM.

       PROMPT-EXPERIENCE-DESC.
           PERFORM UNTIL PROGRAM-DONE = "Y"
               MOVE "Description (optional, max 100 chars):"
                   TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               PERFORM READ-NEXT-INPUT
               IF PROGRAM-DONE = "Y" EXIT PERFORM END-IF
               IF FUNCTION LENGTH(
                   FUNCTION TRIM(INPUT-LINE TRAILING)) <= 100
                   MOVE INPUT-LINE TO
                       EXP-DESCRIPTION(EXPERIENCE-COUNT)
                   EXIT PERFORM
               END-IF
               MOVE "Description must be 100 characters or less."
                   TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
           END-PERFORM.

       PROMPT-EDUCATION.
           MOVE 0 TO EDUCATION-COUNT
           INITIALIZE EDUCATION-TABLE
           PERFORM UNTIL EDUCATION-COUNT >= 3
               OR PROGRAM-DONE = "Y"
               MOVE "Education: enter ADD or DONE (max 3 entries)."
                   TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               PERFORM READ-NEXT-INPUT
               IF PROGRAM-DONE = "Y" EXIT PERFORM END-IF
               EVALUATE FUNCTION UPPER-CASE(
                   FUNCTION TRIM(INPUT-LINE))
                   WHEN "DONE"
                       EXIT PERFORM
                   WHEN "ADD"
                       ADD 1 TO EDUCATION-COUNT
                       PERFORM PROMPT-EDUCATION-DEGREE
                       PERFORM PROMPT-EDUCATION-UNIVERSITY
                       PERFORM PROMPT-EDUCATION-YEARS
                   WHEN OTHER
                       MOVE "Please enter ADD or DONE."
                           TO OUTPUT-MESSAGE
                       PERFORM WRITE-OUTPUT
               END-EVALUATE
           END-PERFORM.

       PROMPT-EDUCATION-DEGREE.
           MOVE SPACES TO
               EDU-DEGREE(EDUCATION-COUNT)

           PERFORM UNTIL
               EDU-DEGREE(EDUCATION-COUNT)
                   NOT = SPACES
               OR PROGRAM-DONE = "Y"

               MOVE SPACES TO OUTPUT-MESSAGE

               STRING
                   "Education #"
                       DELIMITED BY SIZE
                   EDUCATION-COUNT
                       DELIMITED BY SIZE
                   " - Degree:"
                       DELIMITED BY SIZE
                   INTO OUTPUT-MESSAGE
               END-STRING

               PERFORM WRITE-OUTPUT
               PERFORM READ-NEXT-INPUT

               IF PROGRAM-DONE NOT = "Y"
                   MOVE FUNCTION TRIM(
                       INPUT-LINE TRAILING)
                       TO EDU-DEGREE(
                           EDUCATION-COUNT)

                   IF EDU-DEGREE(
                       EDUCATION-COUNT) = SPACES
                       MOVE "Degree is required."
                           TO OUTPUT-MESSAGE
                       PERFORM WRITE-OUTPUT
                   END-IF
               END-IF
           END-PERFORM.

       PROMPT-EDUCATION-UNIVERSITY.
           MOVE SPACES TO
               EDU-UNIVERSITY(EDUCATION-COUNT)

           PERFORM UNTIL
               EDU-UNIVERSITY(EDUCATION-COUNT)
                   NOT = SPACES
               OR PROGRAM-DONE = "Y"

               MOVE SPACES TO OUTPUT-MESSAGE

               STRING
                   "Education #"
                       DELIMITED BY SIZE
                   EDUCATION-COUNT
                       DELIMITED BY SIZE
                   " - University/College:"
                       DELIMITED BY SIZE
                   INTO OUTPUT-MESSAGE
               END-STRING

               PERFORM WRITE-OUTPUT
               PERFORM READ-NEXT-INPUT

               IF PROGRAM-DONE NOT = "Y"
                   MOVE FUNCTION TRIM(
                       INPUT-LINE TRAILING)
                       TO EDU-UNIVERSITY(
                           EDUCATION-COUNT)

                   IF EDU-UNIVERSITY(
                       EDUCATION-COUNT) = SPACES
                       MOVE "University/College is required."
                           TO OUTPUT-MESSAGE
                       PERFORM WRITE-OUTPUT
                   END-IF
               END-IF
           END-PERFORM.

       PROMPT-EDUCATION-YEARS.
           MOVE SPACES TO
               EDU-YEARS(EDUCATION-COUNT)

           PERFORM UNTIL
               EDU-YEARS(EDUCATION-COUNT)
                   NOT = SPACES
               OR PROGRAM-DONE = "Y"

               MOVE SPACES TO OUTPUT-MESSAGE

               STRING
                   "Education #"
                       DELIMITED BY SIZE
                   EDUCATION-COUNT
                       DELIMITED BY SIZE
                   " - Years Attended:"
                       DELIMITED BY SIZE
                   INTO OUTPUT-MESSAGE
               END-STRING

               PERFORM WRITE-OUTPUT
               PERFORM READ-NEXT-INPUT

               IF PROGRAM-DONE NOT = "Y"
                   MOVE FUNCTION TRIM(
                       INPUT-LINE TRAILING)
                       TO EDU-YEARS(
                           EDUCATION-COUNT)

                   IF EDU-YEARS(
                       EDUCATION-COUNT) = SPACES
                       MOVE "Years Attended is required."
                           TO OUTPUT-MESSAGE
                       PERFORM WRITE-OUTPUT
                   END-IF
               END-IF
           END-PERFORM.


       EDIT-PROFILE.
           IF PROFILE-STATE = "Y"
               PERFORM CREATE-PROFILE
           END-IF.

      * Show the profile (we can call this same one for view and edit)
      * Useful for Epic 3
       SHOW-PROFILE.
      * Old Header, will remove if needed
           MOVE "------------- My Profile -------------"
               TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
      * Display the new Profile Header for Scrum-127/133
           MOVE FUNCTION CONCATENATE("==== Profile for "
               FUNCTION TRIM(WS-FIRST-NAME TRAILING) " "
               FUNCTION TRIM(WS-LAST-NAME TRAILING))
               TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           MOVE FUNCTION CONCATENATE("Username: "
               FUNCTION TRIM(WS-USERNAME TRAILING))
               TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           MOVE FUNCTION CONCATENATE("Name: "
               FUNCTION TRIM(WS-FIRST-NAME TRAILING) " "
               FUNCTION TRIM(WS-LAST-NAME TRAILING))
               TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           PERFORM WRITE-OUTPUT
           MOVE FUNCTION CONCATENATE("University: "
               FUNCTION TRIM(WS-PROFILE-UNIVERSITY TRAILING))
               TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           MOVE FUNCTION CONCATENATE("Major: "
               FUNCTION TRIM(WS-PROFILE-MAJOR TRAILING))
               TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           MOVE FUNCTION CONCATENATE("Graduation Year: "
               FUNCTION TRIM(WS-GRADUATION-YEAR TRAILING))
               TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           PERFORM WRITE-OUTPUT
           MOVE FUNCTION CONCATENATE("About Me: "
               FUNCTION TRIM(WS-ABOUT-ME TRAILING))
               TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           PERFORM WRITE-OUTPUT
           MOVE "Experience:" TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           PERFORM VARYING IDX FROM 1 BY 1
               UNTIL IDX > EXPERIENCE-COUNT
               MOVE FUNCTION CONCATENATE(IDX ". Title: "
                   FUNCTION TRIM(EXP-TITLE(IDX) TRAILING))
                   TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               MOVE FUNCTION CONCATENATE("Company: "
                   FUNCTION TRIM(EXP-COMPANY(IDX) TRAILING))
                   TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               MOVE FUNCTION CONCATENATE("Dates: "
                   FUNCTION TRIM(EXP-DATES(IDX) TRAILING))
                   TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               MOVE FUNCTION CONCATENATE("Description: "
                   FUNCTION TRIM(EXP-DESCRIPTION(IDX) TRAILING))
                   TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               PERFORM WRITE-OUTPUT
           END-PERFORM
           MOVE "Education:" TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           PERFORM VARYING IDX FROM 1 BY 1
               UNTIL IDX > EDUCATION-COUNT
               MOVE FUNCTION CONCATENATE(IDX ". Degree: "
                   FUNCTION TRIM(EDU-DEGREE(IDX) TRAILING))
                   TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               MOVE FUNCTION CONCATENATE("   University: "
                   FUNCTION TRIM(EDU-UNIVERSITY(IDX) TRAILING))
                   TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               MOVE FUNCTION CONCATENATE("   Years Attended: "
                   FUNCTION TRIM(EDU-YEARS(IDX) TRAILING))
                   TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               PERFORM WRITE-OUTPUT
           END-PERFORM
           MOVE "---" TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           PERFORM WRITE-OUTPUT.

      * SCRUM-138 - Print profile data retrieved by the search routine
      * Uses the same format as the SHOW-PROFILE routine,
      * but uses the search variables defined above in the var seaction
      * Call file once conditional (found user) is true
       SHOW-SEARCHED-PROFILE.
           MOVE "--- Found User Profile ---" TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           MOVE FUNCTION CONCATENATE("==== Profile for "
               FUNCTION TRIM(WS-SEARCH-FIRST-NAME TRAILING) " "
               FUNCTION TRIM(WS-SEARCH-LAST-NAME TRAILING))
               TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           MOVE FUNCTION CONCATENATE("Username: "
               FUNCTION TRIM(WS-SEARCH-USERNAME TRAILING))
               TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           MOVE FUNCTION CONCATENATE("Name: "
               FUNCTION TRIM(WS-SEARCH-FIRST-NAME TRAILING) " "
               FUNCTION TRIM(WS-SEARCH-LAST-NAME TRAILING))
               TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           PERFORM WRITE-OUTPUT
           MOVE FUNCTION CONCATENATE("University: "
               FUNCTION TRIM(WS-SEARCH-UNIVERSITY TRAILING))
               TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           MOVE FUNCTION CONCATENATE("Major: "
               FUNCTION TRIM(WS-SEARCH-MAJOR TRAILING))
               TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           MOVE FUNCTION CONCATENATE("Graduation Year: "
               FUNCTION TRIM(WS-SEARCH-GRADUATION-YEAR TRAILING))
               TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           PERFORM WRITE-OUTPUT
           MOVE FUNCTION CONCATENATE("About Me: "
               FUNCTION TRIM(WS-SEARCH-ABOUT-ME TRAILING))
               TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           PERFORM WRITE-OUTPUT
           MOVE "Experience:" TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           PERFORM VARYING IDX FROM 1 BY 1
               UNTIL IDX > SEARCH-EXPERIENCE-COUNT
               MOVE FUNCTION CONCATENATE(IDX ". Title: "
                   FUNCTION TRIM(SEARCH-EXP-TITLE(IDX) TRAILING))
                   TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               MOVE FUNCTION CONCATENATE("Company: "
                   FUNCTION TRIM(SEARCH-EXP-COMPANY(IDX) TRAILING))
                   TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               MOVE FUNCTION CONCATENATE("Dates: "
                   FUNCTION TRIM(SEARCH-EXP-DATES(IDX) TRAILING))
                   TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               MOVE FUNCTION CONCATENATE("Description: "
                   FUNCTION TRIM(
                       SEARCH-EXP-DESCRIPTION(IDX) TRAILING))
                   TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               PERFORM WRITE-OUTPUT
           END-PERFORM
           MOVE "Education:" TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           PERFORM VARYING IDX FROM 1 BY 1
               UNTIL IDX > SEARCH-EDUCATION-COUNT
               MOVE FUNCTION CONCATENATE(IDX ". Degree: "
                   FUNCTION TRIM(SEARCH-EDU-DEGREE(IDX) TRAILING))
                   TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               MOVE FUNCTION CONCATENATE("   University: "
                   FUNCTION TRIM(
                       SEARCH-EDU-UNIVERSITY(IDX) TRAILING))
                   TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               MOVE FUNCTION CONCATENATE("   Years Attended: "
                   FUNCTION TRIM(SEARCH-EDU-YEARS(IDX) TRAILING))
                   TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               PERFORM WRITE-OUTPUT
           END-PERFORM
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

           COPY "Jobs.cpy".
           COPY "BrowseJobs.cpy".
           COPY "SavedJobs.cpy".
