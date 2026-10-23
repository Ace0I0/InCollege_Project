
       POST-NEW-JOB.
           INITIALIZE WS-JOB-DATA
           MOVE "--- Post a New Job/Internship ---"
               TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT

           MOVE "Enter Job Title:" TO WS-JOB-PROMPT
           MOVE 100 TO WS-JOB-LIMIT
           PERFORM READ-REQUIRED-JOB-FIELD
           IF PROGRAM-DONE = "Y" EXIT PARAGRAPH END-IF
           MOVE WS-JOB-INPUT TO WS-JOB-TITLE

           MOVE "Enter Description (max 200 chars):"
               TO WS-JOB-PROMPT
           MOVE 200 TO WS-JOB-LIMIT
           PERFORM READ-REQUIRED-JOB-FIELD
           IF PROGRAM-DONE = "Y" EXIT PARAGRAPH END-IF
           MOVE WS-JOB-INPUT TO WS-JOB-DESCRIPTION

           MOVE "Enter Employer Name:" TO WS-JOB-PROMPT
           MOVE 100 TO WS-JOB-LIMIT
           PERFORM READ-REQUIRED-JOB-FIELD
           IF PROGRAM-DONE = "Y" EXIT PARAGRAPH END-IF
           MOVE WS-JOB-INPUT TO WS-JOB-EMPLOYER

           MOVE "Enter Location:" TO WS-JOB-PROMPT
           MOVE 100 TO WS-JOB-LIMIT
           PERFORM READ-REQUIRED-JOB-FIELD
           IF PROGRAM-DONE = "Y" EXIT PARAGRAPH END-IF
           MOVE WS-JOB-INPUT TO WS-JOB-LOCATION

           PERFORM READ-OPTIONAL-JOB-SALARY
           IF PROGRAM-DONE = "Y" EXIT PARAGRAPH END-IF
           PERFORM SAVE-JOB-POSTING.

       READ-REQUIRED-JOB-FIELD.
           MOVE "N" TO WS-JOB-VALID
           PERFORM UNTIL WS-JOB-VALID = "Y"
               OR PROGRAM-DONE = "Y"
               MOVE WS-JOB-PROMPT TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               PERFORM READ-NEXT-INPUT
               IF PROGRAM-DONE NOT = "Y"
                   EVALUATE TRUE
                       WHEN FUNCTION TRIM(INPUT-LINE) = SPACES
                           MOVE "This field is required."
                               TO OUTPUT-MESSAGE
                           PERFORM WRITE-OUTPUT
                       WHEN FUNCTION LENGTH(FUNCTION TRIM(
                           INPUT-LINE TRAILING)) > WS-JOB-LIMIT
                           MOVE "Input is too long. Try again."
                               TO OUTPUT-MESSAGE
                           PERFORM WRITE-OUTPUT
                       WHEN OTHER
                           MOVE INPUT-LINE TO WS-JOB-INPUT
                           MOVE "Y" TO WS-JOB-VALID
                   END-EVALUATE
               END-IF
           END-PERFORM.

       READ-OPTIONAL-JOB-SALARY.
           MOVE "N" TO WS-JOB-VALID
           PERFORM UNTIL WS-JOB-VALID = "Y"
               OR PROGRAM-DONE = "Y"
               MOVE "Enter Salary (optional, enter 'NONE' to skip):"
                   TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               PERFORM READ-NEXT-INPUT
               IF PROGRAM-DONE NOT = "Y"
                   EVALUATE TRUE
                       WHEN FUNCTION TRIM(INPUT-LINE) = SPACES
                           MOVE SPACES TO WS-JOB-SALARY
                           MOVE "Y" TO WS-JOB-VALID
                       WHEN FUNCTION UPPER-CASE(
                           FUNCTION TRIM(INPUT-LINE)) = "NONE"
                           MOVE SPACES TO WS-JOB-SALARY
                           MOVE "Y" TO WS-JOB-VALID
                       WHEN FUNCTION LENGTH(FUNCTION TRIM(
                           INPUT-LINE TRAILING)) > 50
                           MOVE "Salary is too long. Try again."
                               TO OUTPUT-MESSAGE
                           PERFORM WRITE-OUTPUT
                       WHEN OTHER
                           MOVE INPUT-LINE TO WS-JOB-SALARY
                           MOVE "Y" TO WS-JOB-VALID
                   END-EVALUATE
               END-IF
           END-PERFORM.

      * Find highest persisted ID before each append.
       FIND-LAST-JOB-ID.
           MOVE ZERO TO WS-LAST-JOB-ID
           MOVE "Y" TO WS-JOB-IO-OK
           OPEN INPUT JOB-FILE
           IF JOB-FILE-STATUS = "00" OR "05"
               MOVE "N" TO WS-JOB-EOF
               PERFORM UNTIL WS-JOB-EOF = "Y"
                   READ JOB-FILE
                   EVALUATE JOB-FILE-STATUS
                       WHEN "00"
                           IF JOB-ID IS NUMERIC
                               IF JOB-ID > WS-LAST-JOB-ID
                                   MOVE JOB-ID TO WS-LAST-JOB-ID
                               END-IF
                           END-IF
                       WHEN "10"
                           MOVE "Y" TO WS-JOB-EOF
                       WHEN OTHER
                           MOVE "N" TO WS-JOB-IO-OK
                           MOVE "Y" TO WS-JOB-EOF
                   END-EVALUATE
               END-PERFORM
               CLOSE JOB-FILE
           ELSE
               MOVE "N" TO WS-JOB-IO-OK
           END-IF.

      * Retrieve one complete posting by its numeric job ID.
      * Input:  WS-LOOKUP-JOB-ID
      * Output: WS-JOB-FOUND (Y/N), WS-JOB-READ-OK (Y/N),
      *         WS-RETRIEVED-JOB (populated when found).
       RETRIEVE-JOB-BY-ID.
           INITIALIZE WS-RETRIEVED-JOB
           MOVE "N" TO WS-JOB-FOUND
           MOVE "Y" TO WS-JOB-READ-OK
           MOVE "N" TO WS-JOB-EOF
           OPEN INPUT JOB-FILE
           EVALUATE JOB-FILE-STATUS
               WHEN "00"
               WHEN "05"
                   PERFORM UNTIL WS-JOB-EOF = "Y"
                       READ JOB-FILE
                       EVALUATE JOB-FILE-STATUS
                           WHEN "00"
                               IF JOB-ID IS NUMERIC
                                   IF JOB-ID = WS-LOOKUP-JOB-ID
                                       MOVE JOB-ID
                                           TO WS-RETRIEVED-ID
                                       MOVE JOB-POSTER
                                           TO WS-RETRIEVED-POSTER
                                       MOVE JOB-TITLE
                                           TO WS-RETRIEVED-TITLE
                                       MOVE JOB-DESCRIPTION
                                           TO WS-RETRIEVED-DESC
                                       MOVE JOB-EMPLOYER
                                           TO WS-RETRIEVED-EMPLOYER
                                       MOVE JOB-LOCATION
                                           TO WS-RETRIEVED-LOCATION
                                       MOVE JOB-SALARY
                                           TO WS-RETRIEVED-SALARY
                                       MOVE "Y" TO WS-JOB-FOUND
                                       MOVE "Y" TO WS-JOB-EOF
                                   END-IF
                               END-IF
                           WHEN "10"
                               MOVE "Y" TO WS-JOB-EOF
                           WHEN OTHER
                               MOVE "N" TO WS-JOB-READ-OK
                               MOVE "Y" TO WS-JOB-EOF
                       END-EVALUATE
                   END-PERFORM
                   CLOSE JOB-FILE
                   IF JOB-FILE-STATUS NOT = "00"
                       MOVE "N" TO WS-JOB-READ-OK
                   END-IF
               WHEN OTHER
                   MOVE "N" TO WS-JOB-READ-OK
           END-EVALUATE.

       SAVE-JOB-POSTING.
           PERFORM FIND-LAST-JOB-ID
           IF WS-JOB-IO-OK NOT = "Y"
               PERFORM JOB-STORAGE-ERROR
               EXIT PARAGRAPH
           END-IF
           IF WS-LAST-JOB-ID = 999999
               PERFORM JOB-STORAGE-ERROR
               EXIT PARAGRAPH
           END-IF
           OPEN EXTEND JOB-FILE
           IF JOB-FILE-STATUS = "00" OR "05"
               COMPUTE JOB-ID = WS-LAST-JOB-ID + 1
               MOVE WS-USERNAME TO JOB-POSTER
               MOVE WS-JOB-TITLE TO JOB-TITLE
               MOVE WS-JOB-DESCRIPTION TO JOB-DESCRIPTION
               MOVE WS-JOB-EMPLOYER TO JOB-EMPLOYER
               MOVE WS-JOB-LOCATION TO JOB-LOCATION
               MOVE WS-JOB-SALARY TO JOB-SALARY
               WRITE JOB-RECORD
               IF JOB-FILE-STATUS = "00"
                   MOVE "Job posted successfully!"
                       TO OUTPUT-MESSAGE
                   PERFORM WRITE-OUTPUT
               ELSE
                   PERFORM JOB-STORAGE-ERROR
               END-IF
               CLOSE JOB-FILE
           ELSE
               PERFORM JOB-STORAGE-ERROR
           END-IF.

       JOB-STORAGE-ERROR.
           MOVE "Unable to save job posting."
               TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT.
