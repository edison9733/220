; Add this test code to the start of your file (just after .ORIG).
; I'd put it in another file, but we can't use the PRINT_SLOT and 
; PRINT_CENTERED labels outside of the mp1.asm file (at least, not 
; easily).

; Read the comments in this file to understand what it's doing and
; for ways that you can use this test code.  You can also just run
; it and diff the output with the output produced by our 'gold'
; (bug-free!) version.
;
; After assembling mp1 with lc3as, execute the test script by typing
;    lc3sim -s script1 > your_output
; (look at the script--it just loads mp1 with a file command, then
; continues execution; when the LC-3 halts, the script is finished,
; so the simulator halts).
;
; You can then type
;    diff your_output out1
; to compare your code's output with ours.
;



	.ORIG x3000

	; feeling lazy, so I'm going to set all of the bits to the same value
	LD	R0,BITS
	ADD	R2,R0,#0
	ADD	R3,R0,#0
	ADD	R4,R0,#0
	ADD	R5,R0,#0
	ADD	R6,R0,#0

	; let's try PRINT_SLOT ... "   1100  "
	AND	R1,R1,#0
	ADD	R1,R1,#5

	; set a breakpoint here in the debugger, then use 'next' to
	; execute your subroutine and see what happens to the registers;
	; they're not supposed to change (except for R7)...
	JSR	PRINT_SLOT

	; we're short on human time to test your code, so we'll do 
	; something like the following instead (feel free to replicate)...

	; Making R7 = -xABCD
	LD	R7,BITS				; R7 = xABCD
	NOT	R7,R7				; Form 2's complement of R7 
	ADD	R7,R7,#1			; R7 = - xABCD 
	ST  R7,NEG_BITS 		; Reserve -xABCD to avoid duplicated calculation

	;Check for R0
	ADD	R0,R0,R7			; R0 - R7 
	BRz	R0_OK				; if R0 = 0, R0 = xABCD. Hence the value of R0 is reserved successfully.
	LEA	R0,R0_BAD			; if R0 != 0, value of R0 has been changed, therer is something wrong
	PUTS
	LD  R7,NEG_BITS			; Restore - xABCD back to R7 after PUTS since PUTS will change the value of R7 

R0_OK	

	; Check for R2 , same process as Check for R0 
	ADD	R2,R2,R7
	BRz	R2_OK
	LEA	R2,R2_BAD
	PUTS
	LD  R7,NEG_BITS	

R2_OK	

	; Check for R3 , same process as Check for R0 
	ADD	R3,R3,R7
	BRz	R3_OK
	LEA	R3,R3_BAD
	PUTS
	LD  R7,NEG_BITS	

R3_OK	

	; Check for R4 , same process as Check for R0 
	ADD	R4,R4,R7
	BRz	R4_OK
	LEA	R4,R4_BAD
	PUTS
	LD  R7,NEG_BITS	

R4_OK	

; Check for R5 , same process as Check for R0 
	ADD	R5,R5,R7
	BRz	R5_OK
	LEA	R5,R5_BAD
	PUTS
	LD  R7,NEG_BITS	

R5_OK	

; Check for R6 , same process as Check for R0 
	ADD	R6,R6,R7
	BRz	R6_OK
	LEA	R6,R6_BAD
	PUTS
	LD  R7,NEG_BITS	

R6_OK	

	; this trap changes register values, so it's not sufficient
	; to check that all of the registers are unchanged; HALT may
	; also lead to confusion because the register values differ
	; for other reasons (R7 differences, for example).
	HALT

; Check for all register except R7 
BITS	 .FILL	xABCD		; something unusual
NEG_BITS .FILL  x5433   	;  x5433 = - xABCD 
R0_BAD	 .STRINGZ "PRINT_SLOT changes R0!\n"
R2_BAD	 .STRINGZ "PRINT_SLOT changes R2!\n"
R3_BAD	 .STRINGZ "PRINT_SLOT changes R3!\n"
R4_BAD	 .STRINGZ "PRINT_SLOT changes R4!\n"
R5_BAD	 .STRINGZ "PRINT_SLOT changes R5!\n"
R6_BAD	 .STRINGZ "PRINT_SLOT changes R6!\n"

; Save the initial value of the registers 
SAVE_R0	 .BLKW  1
SAVE_R1	 .BLKW  1
SAVE_R2	 .BLKW  1
SAVE_R3	 .BLKW  1
SAVE_R4	 .BLKW  1
SAVE_R5	 .BLKW  1
SAVE_R6	 .BLKW  1
SAVE_R7	 .BLKW  1

; Characters 
ZERO     .FILL x30 
SPACES   .FILL x20

; Look-up tables
LEAD_TBL
	.FILL	5
	.FILL	4
	.FILL	4
	.FILL	3
	.FILL	3
	.FILL	2
	.FILL	2
	.FILL	1
	.FILL	1
	.FILL	0
TRAI_TBL
	.FILL  	4
	.FILL	4
	.FILL	3
	.FILL	3
	.FILL	2
	.FILL	2
	.FILL	1
	.FILL	1
	.FILL	0
	.FILL	0


; your code should go here ... don't forget .ORIG and .END

PRINT_SLOT
; R0 - Used for output the character 
; R1 - Input
; R2 - Used as hour 
; R3 - Used as bit counter 
; R4 - Unused
; R5 - Unused 
; R6 - Unused 
; R7 - Reserved for TRAP return address

	; Save registers before using them
	ST R0,SAVE_R0
	ST R2,SAVE_R2
	ST R3,SAVE_R3
	ST R7,SAVE_R7

	AND R3,R3,#0  			; Initialize hour counter to be zero 

	; Print three leading spaces
	LD R0,SPACES 			; R0 = ' '
	OUT 					; First space 
	OUT 					; Second space 
	OUT 					; Third space 

	; Print an appropriate hour number (R1+6 as a two-digit number, possibly including a leading zero)
	ADD R2,R1,#6 			; R2 = hour
TENS_LOOP
	ADD R2,R2,#-10			; Check whether the hour is less than 10
	BRn TENS_DONE			
	ADD R3,R3,#1			; Increment the counter 
	BRnzp TENS_LOOP

TENS_DONE
	ADD R2,R2,#10			; Restore the initial value of R0

	; Print tens digit
	LD R0,ZERO  
	ADD R0,R0,R3 			
	OUT
	
	; Print ones digit
	LD R0,ZERO
	ADD R0,R0,R2
	OUT 

	; Print the '00'
	LD R0,ZERO 
	OUT
	OUT

	; Print the last two spaces 
	LD R0,SPACES
	OUT
	OUT 
	
	; Restore the initial value back to the regisers
	LD R0,SAVE_R0
	LD R2,SAVE_R2
	LD R3,SAVE_R3
	LD R7,SAVE_R7

	RET 


PRINT_CENTERED
; R0 - Used for output the character
; R1 - Input
; R2 - Used as pointer for calculate the length of the string
; R3 - length counter
; R4 - Used as LEAD_TBL table base address
; R5 - Used as leading and trailing spaces count
; R6 - Used as TRAI_TBL table base address
; R7 - Reserved for TRAP return address

	; Save registers before using them
	ST R0,SAVE_R0
	ST R1,SAVE_R1
	ST R2,SAVE_R2
	ST R3,SAVE_R3
	ST R4,SAVE_R4
	ST R5,SAVE_R5
	ST R6,SAVE_R6
	ST R7,SAVE_R7

	; Initialize the lenght counter 
	AND R3,R3,#0

	; Using pointer to calculate the length of the string
	ADD R2,R1,#0		; R2 copies the value of R1

LEN_LOOP
	LDR R0,R2,#0		; 
	BRz		LEN_DONE 	; If null, exit the count
	ADD R3,R3,#1 		; Increment the counter
	ADD R2,R2,#1		; Increment the pointer 
	
	; Check whether the length of the string is equal to 9 characters 
	ADD R0,R3,#-9
	BRz 	LEN_DONE	

	BRnzp  	LEN_LOOP	

LEN_DONE
	; Fetch leading spaces from LEAD_TBL
	LEA R4, LEAD_TBL
	ADD R4,R4,R3
	LDR R5,R4,#0

	; Print the leading spaces
	LD	R0,SPACES 
LEAD
	ADD R5,R5,#0
	BRz LEAD_DONE
	OUT
	ADD R5,R5,#-1
	BRp LEAD

LEAD_DONE
	; Fetch trailing spaces from TRAI_TBL
	LEA R6, TRAI_TBL
	ADD R6,R6,R3
	LDR R5,R6,#0
TRAI
	; Print the trailing spaces
	ADD R5,R5,#0
	BRz TRAI_DONE
	OUT
	ADD R5,R5,#-1
	BRp TRAI 

TRAI_DONE 

	; Restore the initial value back to the regisers
	LD R0,SAVE_R0
	LD R1,SAVE_R1
	LD R2,SAVE_R2
	LD R3,SAVE_R3
	LD R4,SAVE_R4
	LD R5,SAVE_R5
	LD R6,SAVE_R6
	LD R7,SAVE_R7

	RET 
	.END 
