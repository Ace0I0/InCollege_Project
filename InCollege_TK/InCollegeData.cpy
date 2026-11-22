       FILE SECTION.

       FD  INPUT-FILE.
       01  INPUT-RECORD             PIC X(250).

       FD  OUTPUT-FILE.
       01  OUTPUT-RECORD            PIC X(400).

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

       FD  APPLICATION-FILE.
       01  APPLICATION-RECORD.
           05  APPLICATION-JOB-ID   PIC 9(6).

       FD  MESSAGE-FILE.
       01  MESSAGE-RECORD.
           05  MESSAGE-SENDER       PIC X(20).
           05  MESSAGE-RECIPIENT    PIC X(20).
           05  MESSAGE-TIMESTAMP    PIC X(21).
           05  MESSAGE-SEPARATOR    PIC X.
           05  MESSAGE-CONTENT      PIC X(200).

       WORKING-STORAGE SECTION.

       01  MESSAGE-FILE-STATUS      PIC XX.
       01  WS-MESSAGE-RECIPIENT     PIC X(20).
       01  WS-MESSAGE-CONNECTED     PIC X.
       01  WS-MESSAGE-USER-FOUND    PIC X.
       01  WS-VIEW-MSG-COUNT        PIC 9(4) VALUE 0.
       01  WS-VIEW-MSG-EOF          PIC X VALUE "N".

       01  INPUT-FILE-STATUS        PIC XX.
       01  OUTPUT-FILE-STATUS       PIC XX.
       01  ACCOUNT-FILE-STATUS      PIC XX.
       01  PROFILE-FILE-STATUS      PIC XX.

       01  CONNECTION-FILE-STATUS   PIC XX.
       01  JOB-FILE-STATUS          PIC XX.
       01  SAVED-JOB-FILE-STATUS    PIC XX.
       01  APPLICATION-FILE-STATUS  PIC XX.
       01  WS-PROFILE-FILENAME      PIC X(128).
       01  WS-SAVED-JOB-FILENAME    PIC X(128).
       01  WS-APPLICATION-FILENAME  PIC X(128).

       01  WS-LAST-JOB-ID           PIC 9(6) VALUE ZERO.
       01  WS-JOB-EOF               PIC X.
       01  WS-JOB-IO-OK             PIC X.
       01  WS-JOB-VALID             PIC X.
       01  WS-JOB-PROMPT            PIC X(80).
       01  WS-JOB-LIMIT             PIC 9(3).
       01  WS-JOB-INPUT             PIC X(250).
       01  WS-JOB-MENU-CHOICE       PIC X(20).
       01  WS-BROWSE-JOB-COUNT      PIC 9(6) VALUE 0.
       01  WS-BROWSE-CHOICE         PIC X(20).
       01  WS-DETAIL-CHOICE         PIC X(20).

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

      * SCRUM-258/282 - Per-user persistent job applications.
       01  APPLICATION-COUNT        PIC 99 VALUE 0.
       01  WS-APPLICATION-IDX       PIC 99.
       01  WS-APPLICATION-FOUND     PIC X VALUE "N".
       01  WS-REPORT-IDX            PIC 99 VALUE 0.
       01  WS-REPORT-TOTAL          PIC Z9.
       01  APPLICATION-TABLE.
           05  T-APPLICATION-JOB-ID OCCURS 50 TIMES PIC 9(6).

       01  PROGRAM-DONE             PIC X VALUE "N".
       01  LOGIN-OK                 PIC X VALUE "N".
       01  CREATE-OK                PIC X VALUE "N".
       01  USERNAME-TAKEN           PIC X VALUE "N".
       01  PASSWORD-OK              PIC X VALUE "N".

       01  OUTPUT-MESSAGE           PIC X(400).
       01  INPUT-LINE               PIC X(250).
       01  MENU-CHOICE              PIC X(20).
       01  WS-MESSAGES-MENU-CHOICE   PIC X(20).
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
                   
