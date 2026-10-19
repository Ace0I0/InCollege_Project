      * VIEWNET_SRC - display established connections for the
      * logged-in user (SCRUM-188, SCRUM-190, network menu).
       VIEW-NETWORK.
           MOVE "--- Your Network ---" TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           MOVE 0 TO WS-NETWORK-COUNT
           PERFORM VARYING WS-CONN-IDX FROM 1 BY 1
               UNTIL WS-CONN-IDX > CONNECTION-COUNT
               IF T-CONN-STATUS(WS-CONN-IDX) = "C"
                   PERFORM IDENTIFY-NETWORK-PEER
                   IF WS-PEER-USERNAME NOT = SPACES
                       PERFORM SHOW-ONE-CONNECTION
                   END-IF
               END-IF
           END-PERFORM
           IF WS-NETWORK-COUNT = 0
               MOVE "You have no connections yet."
                   TO OUTPUT-MESSAGE
               PERFORM WRITE-OUTPUT
           END-IF
           MOVE "--------------------" TO OUTPUT-MESSAGE
           PERFORM WRITE-OUTPUT
           PERFORM PROFILE-RETURN-MENU.

       IDENTIFY-NETWORK-PEER.
           MOVE SPACES TO WS-PEER-USERNAME
           IF FUNCTION TRIM(
              T-CONN-SENDER(WS-CONN-IDX) TRAILING) =
              FUNCTION TRIM(WS-USERNAME TRAILING)
               MOVE T-CONN-RECIPIENT(WS-CONN-IDX)
                   TO WS-PEER-USERNAME
           ELSE
               IF FUNCTION TRIM(
                  T-CONN-RECIPIENT(WS-CONN-IDX) TRAILING) =
                  FUNCTION TRIM(WS-USERNAME TRAILING)
                   MOVE T-CONN-SENDER(WS-CONN-IDX)
                       TO WS-PEER-USERNAME
               END-IF
           END-IF.

       SHOW-ONE-CONNECTION.
           ADD 1 TO WS-NETWORK-COUNT
           MOVE WS-PEER-USERNAME TO WS-SEARCH-USERNAME
           PERFORM LOAD-SEARCH-NAME
           MOVE SPACES TO OUTPUT-MESSAGE
           IF WS-SEARCH-FIRST-NAME = SPACES
               AND WS-SEARCH-LAST-NAME = SPACES
               STRING "Connected with: "
                   FUNCTION TRIM(WS-PEER-USERNAME TRAILING)
                   DELIMITED BY SIZE
                   INTO OUTPUT-MESSAGE
           ELSE
               STRING "Connected with: "
                   FUNCTION TRIM(WS-SEARCH-FIRST-NAME TRAILING)
                   " "
                   FUNCTION TRIM(WS-SEARCH-LAST-NAME TRAILING)
                   " (University: "
                   FUNCTION TRIM(WS-SEARCH-UNIVERSITY TRAILING)
                   ", Major: "
                   FUNCTION TRIM(WS-SEARCH-MAJOR TRAILING)
                   ")"
                   DELIMITED BY SIZE
                   INTO OUTPUT-MESSAGE
           END-IF
           PERFORM WRITE-OUTPUT.
