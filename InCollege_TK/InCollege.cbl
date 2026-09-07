       IDENTIFICATION DIVISION.
       PROGRAM-ID. InCollege.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.

           SELECT INPUT-FILE
               ASSIGN TO "InCollege-Input.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS INPUT-FILE-STATUS.

           SELECT OUTPUT-FILE
               ASSIGN TO "InCollege-Output.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS OUTPUT-FILE-STATUS.

       DATA DIVISION.
       FILE SECTION.

       FD  INPUT-FILE.
       01  INPUT-RECORD             PIC X(100).

       FD  OUTPUT-FILE.
       01  OUTPUT-RECORD            PIC X(100).

       WORKING-STORAGE SECTION.

       01  INPUT-FILE-STATUS        PIC XX.
       01  OUTPUT-FILE-STATUS       PIC XX.
       01  END-OF-INPUT             PIC X VALUE "N".
       01  OUTPUT-MESSAGE           PIC X(100).

       PROCEDURE DIVISION.

       MAIN-PROCEDURE.
           PERFORM OPEN-INPUT-FILE
           PERFORM OPEN-OUTPUT-FILE

           PERFORM UNTIL END-OF-INPUT = "Y"
               PERFORM READ-NEXT-INPUT
           END-PERFORM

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

       READ-NEXT-INPUT.
           READ INPUT-FILE
               AT END
                   MOVE "Y" TO END-OF-INPUT
               NOT AT END
                   MOVE INPUT-RECORD TO OUTPUT-MESSAGE
                   PERFORM WRITE-OUTPUT
           END-READ.

       WRITE-OUTPUT.
           DISPLAY FUNCTION TRIM(OUTPUT-MESSAGE)
           MOVE OUTPUT-MESSAGE TO OUTPUT-RECORD
           WRITE OUTPUT-RECORD.

       CLOSE-INPUT-FILE.
           CLOSE INPUT-FILE.

       CLOSE-OUTPUT-FILE.
           CLOSE OUTPUT-FILE.
           