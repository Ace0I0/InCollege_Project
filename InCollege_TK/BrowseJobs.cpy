      * BROWSEJOBS_SRC - Job Search/Internship submenu (SCRUM-210,
      * SCRUM-211). Browse stays under construction this week.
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
                           MOVE SPACES TO OUTPUT-MESSAGE
                           STRING
                               "Browse Jobs/Internships is "
                               "under construction."
                               DELIMITED BY SIZE
                               INTO OUTPUT-MESSAGE
                           PERFORM WRITE-OUTPUT
                       WHEN "3"
                           CONTINUE
                       WHEN "4"
                           PERFORM SAVE-A-JOB
                       WHEN "5"
                           PERFORM VIEW-SAVED-JOBS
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
