      * SAVEDJOBS_SRC - Save, view, and remove saved jobs
      * (SCRUM-228, SCRUM-229, SCRUM-230).
      * SCRUM-231 - One SavedJobs/<username>.dat file per student so
      * the list survives logout, restart, and the next login.
       SET-SAVED-JOB-FILENAME.
           MOVE SPACES TO WS-SAVED-JOB-FILENAME
           STRING "SavedJobs/" DELIMITED BY SIZE
               FUNCTION TRIM(WS-USERNAME TRAILING) DELIMITED BY SIZE
               ".dat" DELIMITED BY SIZE
               INTO WS-SAVED-JOB-FILENAME.

       LOAD-SAVED-JOBS.
           MOVE 0 TO SAVED-JOB-COUNT
           IF FUNCTION TRIM(WS-USERNAME TRAILING) = SPACES
               EXIT PARAGRAPH
           END-IF
           PERFORM SET-SAVED-JOB-FILENAME
           OPEN INPUT SAVED-JOB-FILE
           IF SAVED-JOB-FILE-STATUS = "00"
               OR SAVED-JOB-FILE-STATUS = "05"
               PERFORM UNTIL SAVED-JOB-FILE-STATUS = "10"
                   READ SAVED-JOB-FILE
                       AT END
                           MOVE "10" TO SAVED-JOB-FILE-STATUS
                       NOT AT END
                           IF SAVED-JOB-COUNT < 50
                               IF SAVED-JOB-ID IS NUMERIC
                                   AND FUNCTION TRIM(
                                       SAVED-JOB-USER TRAILING) =
                                       FUNCTION TRIM(
                                           WS-USERNAME TRAILING)
                                   ADD 1 TO SAVED-JOB-COUNT
                                   MOVE SAVED-JOB-USER
                                       TO T-SAVED-USER(SAVED-JOB-COUNT)
                                   MOVE SAVED-JOB-ID
                                       TO T-SAVED-JOB-ID(
                                           SAVED-JOB-COUNT)
                               END-IF
                           END-IF
                   END-READ
               END-PERFORM
               CLOSE SAVED-JOB-FILE
           END-IF.

       SAVE-SAVED-JOBS.
           IF FUNCTION TRIM(WS-USERNAME TRAILING) = SPACES
               EXIT PARAGRAPH
           END-IF
           CALL "CBL_CREATE_DIR" USING Z"SavedJobs"
               RETURNING OMITTED
           PERFORM SET-SAVED-JOB-FILENAME
           OPEN OUTPUT SAVED-JOB-FILE
           IF SAVED-JOB-FILE-STATUS = "00"
               OR SAVED-JOB-FILE-STATUS = "05"
               PERFORM VARYING WS-SAVED-IDX FROM 1 BY 1
                   UNTIL WS-SAVED-IDX > SAVED-JOB-COUNT
                   IF FUNCTION TRIM(T-SAVED-USER(WS-SAVED-IDX)
                           TRAILING) =
                      FUNCTION TRIM(WS-USERNAME TRAILING)
                       MOVE T-SAVED-USER(WS-SAVED-IDX)
                           TO SAVED-JOB-USER
                       MOVE T-SAVED-JOB-ID(WS-SAVED-IDX)
                           TO SAVED-JOB-ID
                       WRITE SAVED-JOB-RECORD
                   END-IF
               END-PERFORM
               CLOSE SAVED-JOB-FILE
           ELSE
               MOVE "Unable to save job list." TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
           END-IF.

       PARSE-JOB-ID-INPUT.
           MOVE "N" TO WS-JOB-ID-OK
           MOVE ZERO TO WS-LOOKUP-JOB-ID
           IF FUNCTION TRIM(INPUT-LINE) = SPACES
               CONTINUE
           ELSE
               IF FUNCTION TEST-NUMVAL(FUNCTION TRIM(INPUT-LINE)) = 0
                   IF FUNCTION NUMVAL(FUNCTION TRIM(INPUT-LINE)) > 0
                       AND FUNCTION NUMVAL(FUNCTION TRIM(INPUT-LINE))
                           <= 999999
                       MOVE FUNCTION NUMVAL(FUNCTION TRIM(INPUT-LINE))
                           TO WS-LOOKUP-JOB-ID
                       MOVE "Y" TO WS-JOB-ID-OK
                   END-IF
               END-IF
           END-IF.

       FIND-SAVED-JOB.
           MOVE "N" TO WS-SAVED-FOUND
           MOVE 0 TO WS-SAVED-HIT
           PERFORM VARYING WS-SAVED-IDX FROM 1 BY 1
               UNTIL WS-SAVED-IDX > SAVED-JOB-COUNT
               IF FUNCTION TRIM(T-SAVED-USER(WS-SAVED-IDX) TRAILING) =
                  FUNCTION TRIM(WS-USERNAME TRAILING)
                  AND T-SAVED-JOB-ID(WS-SAVED-IDX) = WS-LOOKUP-JOB-ID
                   MOVE "Y" TO WS-SAVED-FOUND
                   MOVE WS-SAVED-IDX TO WS-SAVED-HIT
               END-IF
           END-PERFORM.

      * SCRUM-228 - Mark a job as saved for the current user.
       SAVE-A-JOB.
           MOVE "Enter Job ID to save:" TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           PERFORM READ-NEXT-INPUT
           IF PROGRAM-DONE = "Y"
               EXIT PARAGRAPH
           END-IF
           PERFORM PARSE-JOB-ID-INPUT
           IF WS-JOB-ID-OK NOT = "Y"
               MOVE "Invalid job ID." TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               EXIT PARAGRAPH
           END-IF
           PERFORM RETRIEVE-JOB-BY-ID
           IF WS-JOB-READ-OK NOT = "Y"
               MOVE "Unable to read job postings." TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               EXIT PARAGRAPH
           END-IF
           IF WS-JOB-FOUND NOT = "Y"
               MOVE "Job not found." TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               EXIT PARAGRAPH
           END-IF
           PERFORM FIND-SAVED-JOB
           IF WS-SAVED-FOUND = "Y"
               MOVE "This job is already saved." TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               EXIT PARAGRAPH
           END-IF
           IF SAVED-JOB-COUNT >= 50
               MOVE "Saved job list is full." TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               EXIT PARAGRAPH
           END-IF
           ADD 1 TO SAVED-JOB-COUNT
           MOVE WS-USERNAME TO T-SAVED-USER(SAVED-JOB-COUNT)
           MOVE WS-LOOKUP-JOB-ID TO T-SAVED-JOB-ID(SAVED-JOB-COUNT)
           PERFORM SAVE-SAVED-JOBS
           MOVE "Job saved successfully." TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT.

      * SCRUM-229 - List saved jobs with posting details.
      * SCRUM-230 - Unsave a listed job by ID.
       VIEW-SAVED-JOBS.
           MOVE SPACES TO WS-UNSAVE-CHOICE
           PERFORM UNTIL PROGRAM-DONE = "Y"
               OR WS-UNSAVE-CHOICE = "0"
               PERFORM DISPLAY-SAVED-JOB-LIST
               IF WS-SAVED-LIST-COUNT = 0
                   MOVE "0" TO WS-UNSAVE-CHOICE
               ELSE
                   MOVE "Enter Job ID to unsave, or 0 to go back:"
                       TO OUTPUT-MESSAGE
                   PERFORM WRITE-OUTPUT
                   PERFORM READ-NEXT-INPUT
                   IF PROGRAM-DONE = "Y"
                       CONTINUE
                   ELSE
                       IF FUNCTION TRIM(INPUT-LINE) = "0"
                           MOVE "0" TO WS-UNSAVE-CHOICE
                       ELSE
                           PERFORM PARSE-JOB-ID-INPUT
                           IF WS-JOB-ID-OK = "Y"
                               PERFORM REMOVE-SAVED-JOB
                           ELSE
                               MOVE "Invalid job ID."
                                   TO OUTPUT-MESSAGE
                               PERFORM WRITE-OUTPUT
                           END-IF
                       END-IF
                   END-IF
               END-IF
           END-PERFORM
           MOVE SPACES TO WS-UNSAVE-CHOICE.

       DISPLAY-SAVED-JOB-LIST.
           MOVE 0 TO WS-SAVED-LIST-COUNT
           MOVE "--- Saved Jobs ---" TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           PERFORM VARYING WS-SAVED-IDX FROM 1 BY 1
               UNTIL WS-SAVED-IDX > SAVED-JOB-COUNT
               IF FUNCTION TRIM(T-SAVED-USER(WS-SAVED-IDX) TRAILING) =
                  FUNCTION TRIM(WS-USERNAME TRAILING)
                   ADD 1 TO WS-SAVED-LIST-COUNT
                   MOVE T-SAVED-JOB-ID(WS-SAVED-IDX)
                       TO WS-LOOKUP-JOB-ID
                   PERFORM RETRIEVE-JOB-BY-ID
                   IF WS-JOB-FOUND = "Y"
                       PERFORM DISPLAY-SAVED-JOB-DETAILS
                   ELSE
                       MOVE SPACES TO OUTPUT-MESSAGE
                       STRING "Job ID: " DELIMITED BY SIZE
                           WS-LOOKUP-JOB-ID DELIMITED BY SIZE
                           INTO OUTPUT-MESSAGE
                       PERFORM WRITE-OUTPUT
                       MOVE "This listing is no longer available."
                           TO OUTPUT-MESSAGE
                       PERFORM WRITE-OUTPUT
                   END-IF
                   MOVE "----------------------------------"
                       TO OUTPUT-MESSAGE
                   PERFORM WRITE-OUTPUT
               END-IF
           END-PERFORM
           IF WS-SAVED-LIST-COUNT = 0
               MOVE "You have no saved jobs." TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
           END-IF.

       DISPLAY-SAVED-JOB-DETAILS.
           MOVE SPACES TO OUTPUT-MESSAGE
           STRING "Job ID: " DELIMITED BY SIZE
               WS-RETRIEVED-ID DELIMITED BY SIZE
               INTO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           MOVE SPACES TO OUTPUT-MESSAGE
           STRING "Title: " DELIMITED BY SIZE
               FUNCTION TRIM(WS-RETRIEVED-TITLE TRAILING)
               DELIMITED BY SIZE
               INTO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           MOVE SPACES TO OUTPUT-MESSAGE
           STRING "Description: " DELIMITED BY SIZE
               FUNCTION TRIM(WS-RETRIEVED-DESC TRAILING)
               DELIMITED BY SIZE
               INTO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           MOVE SPACES TO OUTPUT-MESSAGE
           STRING "Employer: " DELIMITED BY SIZE
               FUNCTION TRIM(WS-RETRIEVED-EMPLOYER TRAILING)
               DELIMITED BY SIZE
               INTO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           MOVE SPACES TO OUTPUT-MESSAGE
           STRING "Location: " DELIMITED BY SIZE
               FUNCTION TRIM(WS-RETRIEVED-LOCATION TRAILING)
               DELIMITED BY SIZE
               INTO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           IF FUNCTION TRIM(WS-RETRIEVED-SALARY TRAILING) = SPACES
               MOVE "Salary: Not specified" TO OUTPUT-MESSAGE
           ELSE
               MOVE SPACES TO OUTPUT-MESSAGE
               STRING "Salary: " DELIMITED BY SIZE
                   FUNCTION TRIM(WS-RETRIEVED-SALARY TRAILING)
                   DELIMITED BY SIZE
                   INTO OUTPUT-MESSAGE
           END-IF
           PERFORM WRITE-OUTPUT.

       REMOVE-SAVED-JOB.
           PERFORM FIND-SAVED-JOB
           IF WS-SAVED-FOUND NOT = "Y"
               MOVE "That job is not in your saved list."
                   TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               EXIT PARAGRAPH
           END-IF
           PERFORM VARYING WS-SAVED-SHIFT FROM WS-SAVED-HIT BY 1
               UNTIL WS-SAVED-SHIFT >= SAVED-JOB-COUNT
               ADD 1 TO WS-SAVED-SHIFT GIVING WS-SAVED-IDX
               MOVE T-SAVED-USER(WS-SAVED-IDX)
                   TO T-SAVED-USER(WS-SAVED-SHIFT)
               MOVE T-SAVED-JOB-ID(WS-SAVED-IDX)
                   TO T-SAVED-JOB-ID(WS-SAVED-SHIFT)
           END-PERFORM
           MOVE SPACES TO T-SAVED-USER(SAVED-JOB-COUNT)
           MOVE ZERO TO T-SAVED-JOB-ID(SAVED-JOB-COUNT)
           SUBTRACT 1 FROM SAVED-JOB-COUNT
           PERFORM SAVE-SAVED-JOBS
           MOVE "Job removed from saved list." TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT.
