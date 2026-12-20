




      * Program metadata
        IDENTIFICATION DIVISION.
        PROGRAM-ID. GRADE-SYSTEM.

      * Variable declarations and 15-student table
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CHOICE      PIC 9 VALUE 0.
       01 WS-COUNT       PIC 99 VALUE 0.
       01 WS-PASSED      PIC 99 VALUE 0.
       01 WS-IDX         PIC 99 VALUE 0.
       01 WS-Q           PIC S9(3)V99 VALUE 0.
       01 WS-M           PIC S9(3)V99 VALUE 0.
       01 WS-F           PIC S9(3)V99 VALUE 0.
       01 WS-TOTAL       PIC 9(6)V99 VALUE 0.
       01 WS-CLASS-AVG   PIC 9(3)V99 VALUE 0.
       01 WS-DISP        PIC ZZ9.99.

       01 WS-ROSTER.
          02 WS-STUDENT OCCURS 15 TIMES.
             03 WS-NAME   PIC X(20).
             03 WS-AVG    PIC 9(3)V99.
             03 WS-STATUS PIC X(6).

      * Main menu loop using PERFORM UNTIL and EVALUATE
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM UNTIL WS-CHOICE = 3
               DISPLAY " "
               DISPLAY "=== STUDENT GRADE SYSTEM ==="
               DISPLAY "1. Add Student"
               DISPLAY "2. View Report"
               DISPLAY "3. Exit"
               DISPLAY "Choice: " WITH NO ADVANCING
               ACCEPT WS-CHOICE

               EVALUATE WS-CHOICE
                   WHEN 1 PERFORM ADD-STUDENT
                   WHEN 2 PERFORM VIEW-REPORT
               END-EVALUATE
           END-PERFORM
           STOP RUN.

      * Add student record, compute percentage, and check pass/fail
       ADD-STUDENT.
           IF WS-COUNT < 15
               ADD 1 TO WS-COUNT
               DISPLAY "Name         : " WITH NO ADVANCING
               ACCEPT WS-NAME(WS-COUNT)
               PERFORM GET-SCORES

               COMPUTE WS-AVG(WS-COUNT) ROUNDED =
                   ((WS-Q + WS-M + WS-F) / 155) * 100
               ADD WS-AVG(WS-COUNT) TO WS-TOTAL

               IF WS-AVG(WS-COUNT) >= 75
                   MOVE "PASSED" TO WS-STATUS(WS-COUNT)
                   ADD 1 TO WS-PASSED
               ELSE
                   MOVE "FAILED" TO WS-STATUS(WS-COUNT)
               END-IF

               MOVE WS-AVG(WS-COUNT) TO WS-DISP
               DISPLAY "Saved! Avg: " WS-DISP
                       " (" WS-STATUS(WS-COUNT) ")"
           ELSE
               DISPLAY "Roster is full."
           END-IF.

      * Validate Quiz (0-25), Midterm (0-50), and Final (0-80)
       GET-SCORES.
           MOVE -1 TO WS-Q WS-M WS-F
           PERFORM UNTIL WS-Q >= 0 AND WS-Q <= 25
                     AND WS-M >= 0 AND WS-M <= 50
                     AND WS-F >= 0 AND WS-F <= 80
               DISPLAY "Quiz (0-25)   : " WITH NO ADVANCING
               ACCEPT WS-Q
               DISPLAY "Midterm (0-50): " WITH NO ADVANCING
               ACCEPT WS-M
               DISPLAY "Final (0-80)  : " WITH NO ADVANCING
               ACCEPT WS-F
               IF WS-Q < 0 OR WS-Q > 25 OR WS-M < 0 OR WS-M > 50
                  OR WS-F < 0 OR WS-F > 80
                   DISPLAY "Invalid score(s). Check max limits."
               END-IF
           END-PERFORM.

      * Loop through OCCURS table with PERFORM VARYING to show report
       VIEW-REPORT.
           IF WS-COUNT = 0
               DISPLAY "No records yet."
           ELSE
               DISPLAY "------------------------------------------"
               PERFORM VARYING WS-IDX FROM 1 BY 1
                       UNTIL WS-IDX > WS-COUNT
                   MOVE WS-AVG(WS-IDX) TO WS-DISP
                   DISPLAY WS-IDX ". " WS-NAME(WS-IDX) " | "
                           WS-DISP " | " WS-STATUS(WS-IDX)
               END-PERFORM
               COMPUTE WS-CLASS-AVG ROUNDED = WS-TOTAL / WS-COUNT
               MOVE WS-CLASS-AVG TO WS-DISP
               DISPLAY "------------------------------------------"
               DISPLAY "Class Avg: " WS-DISP
                       " | Passed: " WS-PASSED "/" WS-COUNT
           END-IF.
