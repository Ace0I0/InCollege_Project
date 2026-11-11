      * SCRUM-287, SCRUM-288 / Epic 8: Validate connected recipients,
      * capture up to 200 characters, and report the save result.
       SEND-MESSAGE.
           MOVE "Enter recipient's username (must be a connection):"
               TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           PERFORM READ-NEXT-INPUT
           IF PROGRAM-DONE = "Y" EXIT PARAGRAPH END-IF
           MOVE "N" TO WS-MESSAGE-CONNECTED
           IF FUNCTION LENGTH(FUNCTION TRIM(
               INPUT-LINE TRAILING)) <= 20
               AND INPUT-LINE NOT = SPACES
               MOVE INPUT-LINE TO WS-MESSAGE-RECIPIENT
      * Loop through the connection table to see if the recipient 
      * is connected to the sender.
               PERFORM VARYING WS-CONN-IDX FROM 1 BY 1
                   UNTIL WS-CONN-IDX > CONNECTION-COUNT
                   OR WS-MESSAGE-CONNECTED = "Y"
                   IF T-CONN-STATUS(WS-CONN-IDX) = "C"
                       PERFORM IDENTIFY-NETWORK-PEER
                       IF WS-PEER-USERNAME = WS-MESSAGE-RECIPIENT
                           MOVE "Y" TO WS-MESSAGE-CONNECTED
                       END-IF
                   END-IF
               END-PERFORM
           END-IF
      * Non-connected users cannot send messages to each other.
           IF WS-MESSAGE-CONNECTED NOT = "Y"
               MOVE "You can only message users you are connected with."
                   TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               EXIT PARAGRAPH
           END-IF
      * Proceed to user input with max of 200 characters.
           PERFORM UNTIL PROGRAM-DONE = "Y"
               MOVE "Enter your message (max 200 chars):"
                   TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               PERFORM READ-NEXT-INPUT
      * Check for EoF if a user writes nothing else
               IF PROGRAM-DONE = "Y" EXIT PARAGRAPH END-IF
      * Check for message length and empty message, and save if valid.
               EVALUATE TRUE
                   WHEN INPUT-LINE = SPACES
                       MOVE "Message cannot be empty."
                           TO OUTPUT-MESSAGE
                       PERFORM WRITE-OUTPUT
                   WHEN FUNCTION LENGTH(FUNCTION TRIM(
                       INPUT-LINE TRAILING)) > 200
                       MOVE "Message exceeds 200 characters. Try again."
                           TO OUTPUT-MESSAGE
                       PERFORM WRITE-OUTPUT
                   WHEN OTHER
                       PERFORM SAVE-MESSAGE
                       EXIT PARAGRAPH
               END-EVALUATE
           END-PERFORM.

       SAVE-MESSAGE.
      * Open messages.dat in EXTEND mode to save the message to the file
           OPEN EXTEND MESSAGE-FILE
           IF MESSAGE-FILE-STATUS NOT = "00" AND NOT = "05"
               MOVE "Error saving message. Message was not sent."
                   TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
               EXIT PARAGRAPH
           END-IF
      * Move input to variables
           MOVE WS-USERNAME TO MESSAGE-SENDER
           MOVE WS-MESSAGE-RECIPIENT TO MESSAGE-RECIPIENT
           MOVE FUNCTION CURRENT-DATE TO MESSAGE-TIMESTAMP
           MOVE SPACE TO MESSAGE-SEPARATOR
           MOVE INPUT-LINE TO MESSAGE-CONTENT
           WRITE MESSAGE-RECORD
           IF MESSAGE-FILE-STATUS NOT = "00"
               CLOSE MESSAGE-FILE
               MOVE "Error saving message. Message was not sent."
                   TO OUTPUT-MESSAGE
           ELSE
               CLOSE MESSAGE-FILE
               IF MESSAGE-FILE-STATUS = "00"
                   STRING "Message sent to "
                       FUNCTION TRIM(WS-MESSAGE-RECIPIENT)
                       " successfully!" DELIMITED BY SIZE
                       INTO OUTPUT-MESSAGE
               ELSE
                   MOVE "Error closing message file. Check saved data."
                       TO OUTPUT-MESSAGE
               END-IF
           END-IF
           PERFORM WRITE-OUTPUT.

      * TO-DO: Create view messages copybook
      * Produce an error message is username does not exist in
      * Persistant storage.
      * Develop a COBOL routine to compare user input against
      * existing names in persistant storage. 
