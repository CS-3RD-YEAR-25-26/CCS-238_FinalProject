





      * Program metadata
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LIBRARY-SYSTEM.

      * Variable declarations and 20-book OCCURS table
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CHOICE      PIC 9 VALUE 0.
       01 WS-COUNT       PIC 99 VALUE 0.
       01 WS-AVAIL       PIC 99 VALUE 0.
       01 WS-IDX         PIC 99 VALUE 0.
       01 WS-BOOK-NUM    PIC 99 VALUE 0.

       01 WS-CATALOG.
          02 WS-BOOK OCCURS 20 TIMES.
             03 WS-TITLE  PIC X(25).
             03 WS-AUTHOR PIC X(20).
             03 WS-STATUS PIC X(9).

      * Main menu loop using PERFORM UNTIL and EVALUATE
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM UNTIL WS-CHOICE = 5
               DISPLAY " "
               DISPLAY "=== LIBRARY SYSTEM ==="
               DISPLAY "1. Add Book"
               DISPLAY "2. View Books"
               DISPLAY "3. Borrow Book"
               DISPLAY "4. Return Book"
               DISPLAY "5. Exit"
               DISPLAY "Choice: " WITH NO ADVANCING
               ACCEPT WS-CHOICE

               EVALUATE WS-CHOICE
                   WHEN 1 PERFORM ADD-BOOK
                   WHEN 2 PERFORM VIEW-BOOKS
                   WHEN 3 PERFORM UPDATE-BOOK
                   WHEN 4 PERFORM UPDATE-BOOK
               END-EVALUATE
           END-PERFORM
           STOP RUN.

      * Add book to next OCCURS slot and increment availability
       ADD-BOOK.
           IF WS-COUNT < 20
               ADD 1 TO WS-COUNT WS-AVAIL
               DISPLAY "Title : " WITH NO ADVANCING
               ACCEPT WS-TITLE(WS-COUNT)
               DISPLAY "Author: " WITH NO ADVANCING
               ACCEPT WS-AUTHOR(WS-COUNT)
               MOVE "AVAILABLE" TO WS-STATUS(WS-COUNT)
               DISPLAY "Saved as Book #" WS-COUNT
           ELSE
               DISPLAY "Catalog is full."
           END-IF.

      * Iterate 1..WS-COUNT with PERFORM VARYING to list catalog
       VIEW-BOOKS.
           IF WS-COUNT = 0
               DISPLAY "No books yet."
           ELSE
               DISPLAY "--------------------------------------------"
               PERFORM VARYING WS-IDX FROM 1 BY 1
                       UNTIL WS-IDX > WS-COUNT
                   DISPLAY WS-IDX ". " WS-TITLE(WS-IDX) " | "
                           WS-AUTHOR(WS-IDX) " | " WS-STATUS(WS-IDX)
               END-PERFORM
               DISPLAY "--------------------------------------------"
               DISPLAY "Available: " WS-AVAIL "/" WS-COUNT
           END-IF.

      * Validate Book # index and toggle AVAILABLE / BORROWED status
       UPDATE-BOOK.
           IF WS-COUNT = 0
               DISPLAY "No books yet."
           ELSE
               DISPLAY "Book # (1-" WS-COUNT "): " WITH NO ADVANCING
               ACCEPT WS-BOOK-NUM
               IF WS-BOOK-NUM < 1 OR WS-BOOK-NUM > WS-COUNT
                   DISPLAY "Invalid Book #."
               ELSE
                   IF WS-CHOICE = 3
                      AND WS-STATUS(WS-BOOK-NUM) = "AVAILABLE"
                       MOVE "BORROWED " TO WS-STATUS(WS-BOOK-NUM)
                       SUBTRACT 1 FROM WS-AVAIL
                       DISPLAY "Book borrowed."
                   ELSE IF WS-CHOICE = 4
                           AND WS-STATUS(WS-BOOK-NUM) = "BORROWED "
                       MOVE "AVAILABLE" TO WS-STATUS(WS-BOOK-NUM)
                       ADD 1 TO WS-AVAIL
                       DISPLAY "Book returned."
                   ELSE
                       DISPLAY "Action not allowed for current status."
                   END-IF
               END-IF
           END-IF.
