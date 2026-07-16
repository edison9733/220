; First subroutine: PRINT_SLOT
; Register Usage:
; R0 - Used as output character 
; R1 - Input number address
; R2 - Used as hour value 
; R3 - Used as tens digit counter
; R4 - Unused 
; R5 - Unused 
; R6 - Unused
; R7 - Reserved for TRAP function

    .ORIG x3000 

PRINT_SLOT 
    ; Save the initial value of registers before using them
    ST R0,SAVE_R0
    ST R1,SAVE_R1 
    ST R2,SAVE_R2
    ST R3,SAVE_R3
    ST R7,SAVE_R7

    ; Print three leading spaces 
    LD R0,SPACE
    OUT                         ; Print ' '
    OUT                         ; Print ' '
    OUT                         ; Print ' '

    ; Calculate hour as R1 + 6 as a two-digit number
    ADD R2,R1,#6                ; R2 = R1 + 6

    ; Initialize tens digit counter to be 0
    AND R3,R3,#0                ; R3 = 0

    ; Obtain tens digit by divided by 10
TENS_LOOP
    ADD R2,R2,#-10              ; Check whether there is tens digit 
    BRn TENS_DONE               ; If negative, done counting
    ADD R3,R3,#1                ; Increment the counter
    BRnzp TENS_LOOP             ; Countinue to TENS_LOOP 

TENS_DONE
    ADD R2,R2,#10               ; Restore back the hours 
    
    ; Print tens digit 
    LD R0,ZERO
    ADD R0,R0,R3                
    OUT                         ; Print the tens digit 
    
    ; Print ones digit
    LD R0,ZERO
    ADD R0,R0,R2
    OUT                         ; Print the ones digit 

    ; Print two 0 for minutes
    LD R0,ZERO
    OUT                         ; Print '0'
    OUT                         ; Print '0'

    ; Print two trailing spaces
    LD R0,SPACE
    OUT                         ; Print ' '
    OUT                         ; Print ' ' 

    ; Restore back the registers
    LD R0,SAVE_R0
    LD R1,SAVE_R1
    LD R2,SAVE_R2
    LD R3,SAVE_R3
    LD R7,SAVE_R7

    RET 

; Second subroutine: PRINT_CENTERED
; Register Usage:
; R0 - Used as output character 
; R1 - Input string address
; R2 - Used as pointer to the strings
; R3 - Used as string length counter
; R4 - Leading spaces count
; R5 - Trailing spaces count / char counter 
; R6 - Characters to print from the string
; R7 - Reserved for TRAP function

PRINT_CENTERED

    ; Save the initial value of registers before using them
    ST R0,SAVE_R0
    ST R1,SAVE_R1
    ST R2,SAVE_R2
    ST R3,SAVE_R3
    ST R4,SAVE_R4
    ST R5,SAVE_R5
    ST R6,SAVE_R6
    ST R7,SAVE_R7

    ; Initialize length counter to be 0
    AND R3,R3,#0

    ; Copy string address to R2 to be the pointer
    ADD R2,R1,#0

    ; Count string lenth 
LEN_LOOP
    LDR R0,R2,#0                    ; Load character at pointer
    BRz LEN_DONE                    ; If it is \n, done counting
    ADD R3,R3,#1                    ; Increment the counter
    ADD R2,R2,#1                    ; Shfit pointer to the next character

    ;
    ADD R0,R3,#-9                   ; If length = 9, stop counting 
    BRz LEN_DONE                 

    BRnzp LEN_LOOP                 ; Countinue LEN_LOOP


LEN_DONE    
    ; Leading spaces table
    LEA R4,LEAD_TABLE               
    ADD R4,R4,R3                    ; Let address of the leading spaces table = R4 
    LDR R4,R4,#0                    ; Let number of leading spaces = R4

    ; Trailing spaces table 
    LEA R5,TRAIL_TABLE              
    ADD R5,R5,R3                    ; Let address of the trailing space table = R5


    LDR R5,R5,#0                    ; Let number of trailing spaces = R5 
    ADD R6,R3,#0                    ; Let number of characters that is needed to print from the string 


    ; Print leading spaces 
    ADD R4,R4,#0                    ; Set condition code for R4 
LEAD_LOOP
    BRz LEAD_DONE                   ; If no leading spaces, done printing
    LD R0, SPACE                
    OUT                             ; Print ' '
    ADD R4,R4,#-1                   ; Decrement lead loop counter 
    BRnzp LEAD_LOOP                 ; Continue to LEAD_LOOP

LEAD_DONE
    ; Print the characters from the string
    ADD R2,R1,#0                    ; Make the pointer to point start of the string
    ADD R6,R6,#0                    ; Set condition code for R6
CHAR_LOOP
    BRz CHAR_DONE                   ; If no character, done printing
    LDR R0,R2,#0                    ; Load character to R0
    OUT                             ; Print the character 
    ADD R2,R2,#1                    ; Shfit pointer to the next character
    ADD R6,R6,#-1                   ; Decrement char counter 
    BRnzp CHAR_LOOP                 ; Continue to CHAR_LOOP

CHAR_DONE
    ; Print trailing spaces
    ADD R5,R5,#0                    ; Set condition codes for R5
TRAIL_LOOP
    BRz TRAI_DONE                   ; If no more trailing spaces, done printing 
    LD R0,SPACE
    OUT                             ; Print ' '
    ADD R5,R5,#-1                   ; Decrement trailing space counter
    BRnzp TRAIL_LOOP                ; Continue to TRAIL_LOOP

TRAI_DONE
    ; Restore back the registers 
    LD R0,SAVE_R0
    LD R1,SAVE_R1
    LD R2,SAVE_R2
    LD R3,SAVE_R3
    LD R4,SAVE_R4
    LD R5,SAVE_R5
    LD R6,SAVE_R6
    LD R7,SAVE_R7

    RET 
 

SPACE   .FILL x20               ; ASCII space character
ZERO    .FILL x30               ; ASCII '0' character

; Place to store the initial value of all the registers
SAVE_R0 .BLKW 1
SAVE_R1 .BLKW 1
SAVE_R2 .BLKW 1
SAVE_R3 .BLKW 1
SAVE_R4 .BLKW 1
SAVE_R5 .BLKW 1
SAVE_R6 .BLKW 1
SAVE_R7 .BLKW 1

; Amount of the leading spaces required  which depends on the length of the string 
LEAD_TABLE 
    .FILL 5                 ; length 0
    .FILL 4                 ; length 1
    .FILL 4                 ; length 2             
    .FILL 3                 ; length 3
    .FILL 3                 ; length 4
    .FILL 2                 ; length 5
    .FILL 2                 ; length 6
    .FILL 1                 ; length 7
    .FILL 1                 ; length 8
    .FILL 0                 ; length 9

TRAIL_TABLE
    .FILL 4                 ; length 0
    .FILL 4                 ; length 1
    .FILL 3                 ; length 2
    .FILL 3                 ; length 3
    .FILL 2                 ; length 4
    .FILL 2                 ; length 5
    .FILL 1                 ; length 6  
    .FILL 1                 ; length 7
    .FILL 0                 ; length 8
    .FILL 0                 ; length 9


    .END 