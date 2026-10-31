      * BROWSEJOBS_SRC - Job Search/Internship submenu and job browsing.
      * SCRUM-239 - Browse all available job and internship listings.
       JOB-SEARCH-MENU.
           MOVE SPACES TO WS-JOB-MENU-CHOICE
           PERFORM UNTIL PROGRAM-DONE = "Y"
               OR WS-JOB-MENU-CHOICE = "3"
               MOVE "--- Job Search/Internship Menu ---"
                   TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               MOVE "1. Post a Job/Internship" TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               MOVE "2. Browse Jobs/Internships" TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               MOVE "3. Back to Main Menu" TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               MOVE "4. Save a Job" TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               MOVE "5. View Saved Jobs" TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               MOVE "6. View My Applications" TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               MOVE "Enter your choice:" TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               PERFORM READ-NEXT-INPUT
               IF PROGRAM-DONE = "Y"
                   CONTINUE
               ELSE
                   MOVE FUNCTION TRIM(INPUT-LINE)
                       TO WS-JOB-MENU-CHOICE
                   EVALUATE WS-JOB-MENU-CHOICE
                       WHEN "1"
                           PERFORM POST-NEW-JOB
                       WHEN "2"
                           PERFORM BROWSE-AVAILABLE-JOBS
                       WHEN "3"
                           CONTINUE
                       WHEN "4"
                           PERFORM SAVE-A-JOB
                       WHEN "5"
                           PERFORM VIEW-SAVED-JOBS
                       WHEN "6"
                           PERFORM VIEW-MY-APPLICATIONS
                       WHEN OTHER
                           PERFORM HANDLE-INVALID-JOB-MENU
                   END-EVALUATE
               END-IF
           END-PERFORM
           MOVE SPACES TO WS-JOB-MENU-CHOICE.

      * SCRUM-212 - Invalid Job Search/Internship menu selections
      * stay on this submenu until the user enters 1-5.
       HANDLE-INVALID-JOB-MENU.
           MOVE "Invalid choice, please try again."
               TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           MOVE SPACES TO WS-JOB-MENU-CHOICE.

      * SCRUM-274 - Select a persisted job by its job ID.
       BROWSE-AVAILABLE-JOBS.
           MOVE SPACES TO WS-BROWSE-CHOICE
           PERFORM UNTIL PROGRAM-DONE = "Y"
               OR WS-BROWSE-CHOICE = "0"
      * SCRUM-272/274 - Display jobs, then select one by ID or go back.
               PERFORM DISPLAY-AVAILABLE-JOBS
               IF WS-BROWSE-JOB-COUNT = 0
                   MOVE "0" TO WS-BROWSE-CHOICE
               ELSE
                   MOVE "Enter Job ID to view details, or 0 to go back:"
                       TO OUTPUT-MESSAGE
                   PERFORM WRITE-OUTPUT
                   PERFORM READ-NEXT-INPUT
                   IF PROGRAM-DONE NOT = "Y"
                       IF FUNCTION TRIM(INPUT-LINE) = "0"
                           MOVE "0" TO WS-BROWSE-CHOICE
                       ELSE
      * SCRUM-274 - Validate the selected ID before retrieving the job.
                           PERFORM PARSE-JOB-ID-INPUT
                           IF WS-JOB-ID-OK = "Y"
                               PERFORM RETRIEVE-JOB-BY-ID
                               IF WS-JOB-READ-OK NOT = "Y"
                                   MOVE "Unable to read job postings."
                                       TO OUTPUT-MESSAGE
                                   PERFORM WRITE-OUTPUT
                               ELSE
                                   IF WS-JOB-FOUND = "Y"
      * SCRUM-275 - Display the details of the selected job.
                                       PERFORM DISPLAY-JOB-DETAILS
                                   ELSE
                                       MOVE "Job not found."
                                           TO OUTPUT-MESSAGE
                                       PERFORM WRITE-OUTPUT
                                   END-IF
                               END-IF
                           ELSE
                               MOVE "Invalid job ID." TO OUTPUT-MESSAGE
                               PERFORM WRITE-OUTPUT
                           END-IF
                       END-IF
                   END-IF
               END-IF
           END-PERFORM
           MOVE SPACES TO WS-BROWSE-CHOICE.

      * SCRUM-250/272 - Retrieve and display every persisted job.
       DISPLAY-AVAILABLE-JOBS.
           MOVE 0 TO WS-BROWSE-JOB-COUNT
           MOVE "--- Available Job Listings ---" TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           MOVE "N" TO WS-JOB-EOF
           OPEN INPUT JOB-FILE
           EVALUATE JOB-FILE-STATUS
               WHEN "00"
               WHEN "05"
      * SCRUM-250 - Read each job record until the end of the file.
                   PERFORM UNTIL WS-JOB-EOF = "Y"
                       READ JOB-FILE
                       EVALUATE JOB-FILE-STATUS
                           WHEN "00"
                               IF JOB-ID IS NUMERIC
                                   ADD 1 TO WS-BROWSE-JOB-COUNT
                                   MOVE SPACES TO OUTPUT-MESSAGE
                                   STRING JOB-ID DELIMITED BY SIZE
                                       ". " DELIMITED BY SIZE
                                       FUNCTION TRIM(JOB-TITLE TRAILING)
                                           DELIMITED BY SIZE
                                       " at " DELIMITED BY SIZE
                                       FUNCTION TRIM(
                                           JOB-EMPLOYER TRAILING)
                                           DELIMITED BY SIZE
                                       " (" DELIMITED BY SIZE
                                       FUNCTION TRIM(
                                           JOB-LOCATION TRAILING)
                                           DELIMITED BY SIZE
                                       ")" DELIMITED BY SIZE
                                       INTO OUTPUT-MESSAGE
                                   PERFORM WRITE-OUTPUT
                               END-IF
                           WHEN "10"
                               MOVE "Y" TO WS-JOB-EOF
                           WHEN OTHER
                               MOVE "Y" TO WS-JOB-EOF
                               MOVE "Unable to read job postings."
                                   TO OUTPUT-MESSAGE
                               PERFORM WRITE-OUTPUT
                       END-EVALUATE
                   END-PERFORM
                   CLOSE JOB-FILE
               WHEN OTHER
                   MOVE "Unable to read job postings."
                       TO OUTPUT-MESSAGE
                   PERFORM WRITE-OUTPUT
           END-EVALUATE
           IF WS-BROWSE-JOB-COUNT = 0
               MOVE "No job listings are currently available."
                   TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
           ELSE
               MOVE "-----------------------------" TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
           END-IF.

      * SCRUM-241/275 - Show all details for the selected job.
      * SCRUM-278 - Offer Apply for this Job from the details screen.
       DISPLAY-JOB-DETAILS.
           MOVE "--- Job Details ---" TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           PERFORM DISPLAY-SAVED-JOB-DETAILS
           MOVE "-------------------" TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           MOVE SPACES TO WS-DETAIL-CHOICE
           PERFORM UNTIL PROGRAM-DONE = "Y"
               OR WS-DETAIL-CHOICE = "2"
               MOVE "1. Apply for this Job" TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               MOVE "2. Back to Job List" TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               MOVE "Enter your choice:" TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               PERFORM READ-NEXT-INPUT
               IF PROGRAM-DONE NOT = "Y"
                   MOVE FUNCTION TRIM(INPUT-LINE)
                       TO WS-DETAIL-CHOICE
                   EVALUATE WS-DETAIL-CHOICE
                       WHEN "1"
      * SCRUM-278 - Apply to the job currently shown to the user.
                           PERFORM APPLY-JOB-PROCESS
                           MOVE "2" TO WS-DETAIL-CHOICE
                       WHEN "2"
                           CONTINUE
                       WHEN OTHER
                           MOVE "Invalid choice, please try again."
                               TO OUTPUT-MESSAGE
                           PERFORM WRITE-OUTPUT
                           MOVE SPACES TO WS-DETAIL-CHOICE
                   END-EVALUATE
               END-IF
           END-PERFORM
           MOVE SPACES TO WS-DETAIL-CHOICE.
