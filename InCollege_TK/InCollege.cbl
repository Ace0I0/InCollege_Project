       IDENTIFICATION DIVISION.
       PROGRAM-ID. InCollege.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT INPUT-FILE
               ASSIGN TO "InCollege-Input.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS INPUT-FILE-STATUS.

       DATA DIVISION.
       FILE SECTION.

       FD  INPUT-FILE.
       01  INPUT-RECORD             PIC X(100).

       WORKING-STORAGE SECTION.

       01  INPUT-FILE-STATUS        PIC XX.
       01  END-OF-INPUT             PIC X VALUE "N".

       PROCEDURE DIVISION.

       MAIN-PROCEDURE.
           PERFORM OPEN-INPUT-FILE

           PERFORM UNTIL END-OF-INPUT = "Y"
               PERFORM READ-NEXT-INPUT
           END-PERFORM

           PERFORM CLOSE-INPUT-FILE

           STOP RUN.

       OPEN-INPUT-FILE.
           OPEN INPUT INPUT-FILE

           IF INPUT-FILE-STATUS NOT = "00"
               DISPLAY "Error opening input file."
               STOP RUN
           END-IF.

       READ-NEXT-INPUT.
           READ INPUT-FILE
               AT END
                   MOVE "Y" TO END-OF-INPUT
           END-READ.

       CLOSE-INPUT-FILE.
           CLOSE INPUT-FILE.

