      * VIEWMESSAGES_SRC - Epic 9: View messages received by the
      * logged-in user.
      * messages.dat is append-only (SAVE-MESSAGE uses OPEN EXTEND), so
      * it is already in chronological order (oldest first). It is read
      * once, front to back, and each record addressed to the current
      * user is displayed as it is found. No table is built, so the
      * number of stored messages is not limited by working storage.
      * All output goes through WRITE-OUTPUT, which writes to both the
      * screen and the output file.
       VIEW-MY-MESSAGES.
           MOVE 0 TO WS-VIEW-MSG-COUNT
           MOVE "N" TO WS-VIEW-MSG-EOF
           OPEN INPUT MESSAGE-FILE
      * "05" means the optional file does not exist yet: no messages.
           IF MESSAGE-FILE-STATUS NOT = "00" AND NOT = "05"
               MOVE "Error reading messages. Please try again later."
                   TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               EXIT PARAGRAPH
           END-IF
           PERFORM UNTIL WS-VIEW-MSG-EOF = "Y"
               READ MESSAGE-FILE
                   AT END
                       MOVE "Y" TO WS-VIEW-MSG-EOF
                   NOT AT END
                       IF FUNCTION TRIM(MESSAGE-RECIPIENT TRAILING) =
                          FUNCTION TRIM(WS-USERNAME TRAILING)
                           PERFORM DISPLAY-ONE-MESSAGE
                       END-IF
               END-READ
      * Any non-successful status (end of file or an I/O error) stops
      * the loop so a read failure cannot cause an endless loop.
               IF MESSAGE-FILE-STATUS(1:1) NOT = "0"
                   MOVE "Y" TO WS-VIEW-MSG-EOF
               END-IF
           END-PERFORM
           CLOSE MESSAGE-FILE
           IF WS-VIEW-MSG-COUNT = 0
               MOVE "You have no messages at this time."
                   TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
           ELSE
               MOVE "-----------------------" TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
           END-IF.

      * Format and display the message currently in MESSAGE-RECORD:
      *   --- Your Messages ---   (once, before the first message)
      *   From: <sender>
      *   Sent: YYYY-MM-DD HH:MM
      *   Message: <content>
       DISPLAY-ONE-MESSAGE.
           IF WS-VIEW-MSG-COUNT = 0
               MOVE "--- Your Messages ---" TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
           ELSE
               MOVE "-----------------------" TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
           END-IF
           ADD 1 TO WS-VIEW-MSG-COUNT
           MOVE SPACES TO OUTPUT-MESSAGE
           STRING "From: "
               FUNCTION TRIM(MESSAGE-SENDER TRAILING)
               DELIMITED BY SIZE
               INTO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
      * MESSAGE-TIMESTAMP holds FUNCTION CURRENT-DATE (YYYYMMDDHHMMSS..)
           MOVE SPACES TO OUTPUT-MESSAGE
           STRING "Sent: "
               MESSAGE-TIMESTAMP(1:4) "-"
               MESSAGE-TIMESTAMP(5:2) "-"
               MESSAGE-TIMESTAMP(7:2) " "
               MESSAGE-TIMESTAMP(9:2) ":"
               MESSAGE-TIMESTAMP(11:2)
               DELIMITED BY SIZE
               INTO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           MOVE SPACES TO OUTPUT-MESSAGE
           STRING "Message: "
               FUNCTION TRIM(MESSAGE-CONTENT TRAILING)
               DELIMITED BY SIZE
               INTO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT.
