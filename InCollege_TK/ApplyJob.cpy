      * APPLYJOB_SRC - Source code for applying to a job.
      * SCRUM-242 - As a logged-in user, I want to apply for a job
      * or internship posting.

      * Build the per-user path shared by load and save operations.
       SET-APPLICATION-FILENAME.
           MOVE SPACES TO WS-APPLICATION-FILENAME
           STRING "Applications/" DELIMITED BY SIZE
               FUNCTION TRIM(WS-USERNAME TRAILING) DELIMITED BY SIZE
               ".dat" DELIMITED BY SIZE
               INTO WS-APPLICATION-FILENAME.

      * SCRUM-282 - Load the logged-in user's persisted applications.
       LOAD-APPLICATIONS.
           MOVE 0 TO APPLICATION-COUNT
           INITIALIZE APPLICATION-TABLE
           IF FUNCTION TRIM(WS-USERNAME TRAILING) = SPACES
               EXIT PARAGRAPH
           END-IF
           PERFORM SET-APPLICATION-FILENAME
           OPEN INPUT APPLICATION-FILE
           IF APPLICATION-FILE-STATUS = "00"
               OR APPLICATION-FILE-STATUS = "05"
               PERFORM UNTIL APPLICATION-FILE-STATUS = "10"
                   READ APPLICATION-FILE
                       AT END
                           MOVE "10" TO APPLICATION-FILE-STATUS
                       NOT AT END
                           IF APPLICATION-COUNT < 50
                               IF APPLICATION-JOB-ID IS NUMERIC
                                   ADD 1 TO APPLICATION-COUNT
                                   MOVE APPLICATION-JOB-ID
                                       TO T-APPLICATION-JOB-ID(
                                           APPLICATION-COUNT)
                               END-IF
                           END-IF
                   END-READ
               END-PERFORM
               CLOSE APPLICATION-FILE
           END-IF.

       FIND-APPLICATION.
           MOVE "N" TO WS-APPLICATION-FOUND
           PERFORM VARYING WS-APPLICATION-IDX FROM 1 BY 1
               UNTIL WS-APPLICATION-IDX > APPLICATION-COUNT
               IF T-APPLICATION-JOB-ID(WS-APPLICATION-IDX) =
                   WS-RETRIEVED-ID
                   MOVE "Y" TO WS-APPLICATION-FOUND
               END-IF
           END-PERFORM.

      * SCRUM-279 - Register the logged-in user's selected application.
       APPLY-JOB-PROCESS.
           PERFORM FIND-APPLICATION
           IF WS-APPLICATION-FOUND = "Y"
               MOVE "You have already applied for this job."
                   TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               EXIT PARAGRAPH
           END-IF
           IF APPLICATION-COUNT >= 50
               MOVE "Application list is full." TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               EXIT PARAGRAPH
           END-IF
           
      * SCRUM-258 - Persist the selected job ID for this user.
           CALL "CBL_CREATE_DIR" USING Z"Applications"
               RETURNING OMITTED
           PERFORM SET-APPLICATION-FILENAME
           OPEN EXTEND APPLICATION-FILE
           IF APPLICATION-FILE-STATUS = "00"
               OR APPLICATION-FILE-STATUS = "05"
               MOVE WS-RETRIEVED-ID TO APPLICATION-JOB-ID
               WRITE APPLICATION-RECORD
               IF APPLICATION-FILE-STATUS = "00"
                   ADD 1 TO APPLICATION-COUNT
                   MOVE WS-RETRIEVED-ID
                       TO T-APPLICATION-JOB-ID(APPLICATION-COUNT)
                   MOVE SPACES TO OUTPUT-MESSAGE
                   STRING "Your application for " DELIMITED BY SIZE
                       FUNCTION TRIM(WS-RETRIEVED-TITLE TRAILING)
                           DELIMITED BY SIZE
                       " at " DELIMITED BY SIZE
                       FUNCTION TRIM(WS-RETRIEVED-EMPLOYER TRAILING)
                           DELIMITED BY SIZE
                       " has been submitted." DELIMITED BY SIZE
                       INTO OUTPUT-MESSAGE
                   PERFORM WRITE-OUTPUT
               ELSE
                   PERFORM APPLICATION-STORAGE-ERROR
               END-IF
               CLOSE APPLICATION-FILE
           ELSE
               PERFORM APPLICATION-STORAGE-ERROR
           END-IF.

       APPLICATION-STORAGE-ERROR.
           MOVE "Unable to save job application." TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT.
