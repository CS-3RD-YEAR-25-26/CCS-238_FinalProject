





      * Program metadata
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVENTORY-SYSTEM.

      * Variable declarations and 20-product OCCURS table
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CHOICE      PIC 9 VALUE 0.
       01 WS-COUNT       PIC 99 VALUE 0.
       01 WS-IDX         PIC 99 VALUE 0.
       01 WS-PROD-NUM    PIC 99 VALUE 0.
       01 WS-NEW-QTY     PIC S9(4) VALUE 0.
       01 WS-ITEM-VAL    PIC 9(7)V99 VALUE 0.
       01 WS-TOTAL-VAL   PIC 9(9)V99 VALUE 0.
       01 WS-DISP-PRICE  PIC Z,ZZ9.99.
       01 WS-DISP-TOTAL  PIC ZZZ,ZZZ,ZZ9.99.

       01 WS-WAREHOUSE.
          02 WS-PRODUCT OCCURS 20 TIMES.
             03 WS-NAME  PIC X(20).
             03 WS-PRICE PIC S9(5)V99.
             03 WS-QTY   PIC S9(4).

      * Main menu loop using PERFORM UNTIL and EVALUATE
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM UNTIL WS-CHOICE = 4
               DISPLAY " "
               DISPLAY "=== INVENTORY SYSTEM ==="
               DISPLAY "1. Add Product"
               DISPLAY "2. Update Quantity"
               DISPLAY "3. View Inventory & Value"
               DISPLAY "4. Exit"
               DISPLAY "Choice: " WITH NO ADVANCING
               ACCEPT WS-CHOICE

               EVALUATE WS-CHOICE
                   WHEN 1 PERFORM ADD-PRODUCT
                   WHEN 2 PERFORM UPDATE-QTY
                   WHEN 3 PERFORM VIEW-INVENTORY
               END-EVALUATE
           END-PERFORM
           STOP RUN.

      * Add product record and validate non-negative price and qty
       ADD-PRODUCT.
           IF WS-COUNT < 20
               ADD 1 TO WS-COUNT
               DISPLAY "Product Name: " WITH NO ADVANCING
               ACCEPT WS-NAME(WS-COUNT)

               MOVE -1 TO WS-PRICE(WS-COUNT) WS-QTY(WS-COUNT)
               PERFORM UNTIL WS-PRICE(WS-COUNT) >= 0
                         AND WS-QTY(WS-COUNT) >= 0
                   DISPLAY "Unit Price  : " WITH NO ADVANCING
                   ACCEPT WS-PRICE(WS-COUNT)
                   DISPLAY "Quantity    : " WITH NO ADVANCING
                   ACCEPT WS-QTY(WS-COUNT)
                   IF WS-PRICE(WS-COUNT) < 0 OR WS-QTY(WS-COUNT) < 0
                       DISPLAY "Price and quantity cannot be negative."
                   END-IF
               END-PERFORM

               DISPLAY "Saved as Product #" WS-COUNT
           ELSE
               DISPLAY "Inventory is full."
           END-IF.

      * Select product by index and overwrite quantity using MOVE
       UPDATE-QTY.
           IF WS-COUNT = 0
               DISPLAY "No products yet."
           ELSE
               DISPLAY "Product # (1-" WS-COUNT "): " WITH NO ADVANCING
               ACCEPT WS-PROD-NUM
               IF WS-PROD-NUM < 1 OR WS-PROD-NUM > WS-COUNT
                   DISPLAY "Invalid Product #."
               ELSE
                   MOVE -1 TO WS-NEW-QTY
                   PERFORM UNTIL WS-NEW-QTY >= 0
                       DISPLAY "New Quantity: " WITH NO ADVANCING
                       ACCEPT WS-NEW-QTY
                       IF WS-NEW-QTY < 0
                           DISPLAY "Quantity cannot be negative."
                       END-IF
                   END-PERFORM
                   MOVE WS-NEW-QTY TO WS-QTY(WS-PROD-NUM)
                   DISPLAY "Quantity updated."
               END-IF
           END-IF.

      * Loop through OCCURS table and accumulate total inventory value
       VIEW-INVENTORY.
           IF WS-COUNT = 0
               DISPLAY "No products yet."
           ELSE
               MOVE 0 TO WS-TOTAL-VAL
               DISPLAY "----------------------------------------------"
               PERFORM VARYING WS-IDX FROM 1 BY 1
                       UNTIL WS-IDX > WS-COUNT
                   COMPUTE WS-ITEM-VAL =
                       WS-PRICE(WS-IDX) * WS-QTY(WS-IDX)
                   ADD WS-ITEM-VAL TO WS-TOTAL-VAL
                   MOVE WS-PRICE(WS-IDX) TO WS-DISP-PRICE
                   DISPLAY WS-IDX ". " WS-NAME(WS-IDX) " | "
                           WS-DISP-PRICE " x " WS-QTY(WS-IDX)
               END-PERFORM
               MOVE WS-TOTAL-VAL TO WS-DISP-TOTAL
               DISPLAY "----------------------------------------------"
               DISPLAY "Total Inventory Value: " WS-DISP-TOTAL
           END-IF.
