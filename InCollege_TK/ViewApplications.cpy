
       VIEW-MY-APPLICATIONS.
           PERFORM LOAD-APPLICATIONS
           MOVE "--- Your Job Applications ---" TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           MOVE SPACES TO OUTPUT-MESSAGE
           STRING "Application Summary for " DELIMITED BY SIZE
               FUNCTION TRIM(WS-USERNAME TRAILING)
                   DELIMITED BY SIZE
               INTO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           MOVE "------------------------------" TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT

           IF APPLICATION-COUNT = 0
               MOVE "You have not applied for any jobs."
                   TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
           ELSE
               PERFORM VARYING WS-REPORT-IDX FROM 1 BY 1
                   UNTIL WS-REPORT-IDX > APPLICATION-COUNT
                   MOVE T-APPLICATION-JOB-ID(WS-REPORT-IDX)
                       TO WS-LOOKUP-JOB-ID
                   PERFORM RETRIEVE-JOB-BY-ID
                   EVALUATE TRUE
                       WHEN WS-JOB-READ-OK NOT = "Y"
                           MOVE "Unable to read job postings."
                               TO OUTPUT-MESSAGE
                           PERFORM WRITE-OUTPUT
                           EXIT PERFORM
                       WHEN WS-JOB-FOUND = "Y"
                           PERFORM DISPLAY-APPLICATION-DETAILS
                       WHEN OTHER
                           PERFORM DISPLAY-MISSING-APPLICATION
                   END-EVALUATE
               END-PERFORM
           END-IF

           MOVE APPLICATION-COUNT TO WS-REPORT-TOTAL
           MOVE SPACES TO OUTPUT-MESSAGE
           STRING "Total Applications: " DELIMITED BY SIZE
               FUNCTION TRIM(WS-REPORT-TOTAL LEADING)
                   DELIMITED BY SIZE
               INTO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           MOVE "------------------------------" TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT.

       DISPLAY-APPLICATION-DETAILS.
           MOVE SPACES TO OUTPUT-MESSAGE
           STRING "Job Title: " DELIMITED BY SIZE
               FUNCTION TRIM(WS-RETRIEVED-TITLE TRAILING)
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
           MOVE "---" TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT.

       DISPLAY-MISSING-APPLICATION.
           MOVE SPACES TO OUTPUT-MESSAGE
           STRING "Job ID: " DELIMITED BY SIZE
               WS-LOOKUP-JOB-ID DELIMITED BY SIZE
               INTO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           MOVE "This listing is no longer available."
               TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           MOVE "---" TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT.
