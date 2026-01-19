.MODEL SMALL
.STACK 100H
 
.DATA
msg1    DB "Type the following text and press ENTER $"
sample  DB "This is our project!!$"
prompt  DB 0DH,0AH,"Your input: $"
 
correctM DB 0DH,0AH,"Correct Characters: $"
wrongM   DB 0DH,0AH,"Incorrect Characters: $"
timeM    DB 0DH,0AH,"Time (approx units): $"
wpmM     DB 0DH,0AH,"Typing Speed (WPM): $"
accM     DB 0DH,0AH,"Accuracy (%): $"
gradeM   DB 0DH,0AH,"Grade: $"
 
bestM DB "Best$"
goodM DB "Good$"
poorM DB "Poor$"
 
CRLF DB 0DH,0AH,'$'
 
input DB 50 DUP(0)
 
correct DW 0
wrong   DW 0
accuracy DW 0
timeSec DW 0
wpm     DW 0
 
.CODE
MAIN PROC
    MOV AX,@DATA
    MOV DS,AX
 
;--------- DISPLAY INSTRUCTIONS ---------- 
    LEA DX,msg1
    MOV AH,09H
    INT 21H
 
    LEA DX,CRLF
    MOV AH,09H
    INT 21H
    LEA DX,sample
    MOV AH,09H
    INT 21H
 
    LEA DX,CRLF
    INT 21H
    LEA DX,prompt
    MOV AH,09H
    INT 21H
 
;--------- RESET COUNTERS ----------
    MOV correct,0
    MOV wrong,0
    MOV timeSec,0
 
;--------- GET INPUT (SIMPLE VERSION) ----------
    LEA DI,input
    MOV timeSec,0      ; We'll use time as character count for simplicity
 
INPUT_LOOP:
    MOV AH,01H
    INT 21H
    CMP AL,0DH
    JE INPUT_DONE
    MOV [DI],AL
    INC DI
    INC timeSec        ; Each character = 1 time unit (for simplicity)
    JMP INPUT_LOOP
INPUT_DONE:
    MOV BYTE PTR [DI],0  ; Null terminate input
 
;--------- COMPARE INPUT WITH SAMPLE ----------
    LEA SI,sample      ; SI points to sample text
    LEA DI,input       ; DI points to user input
 
COMPARE_LOOP:
    ; Load characters
    MOV AL,[SI]
    MOV BL,[DI]
    ; Check if sample ended
    CMP AL,'$'
    JE CHECK_EXTRA_INPUT
    ; Check if input ended
    CMP BL,0
    JE CHECK_EXTRA_SAMPLE
    ; Compare characters
    CMP AL,BL
    JNE MISMATCH
    ; Characters match
    INC correct
    JMP NEXT_CHAR
 
MISMATCH:
    INC wrong
 
NEXT_CHAR:
    INC SI
    INC DI
    JMP COMPARE_LOOP
 
CHECK_EXTRA_INPUT:
    ; Sample ended, but check if input has more
    CMP BL,0
    JE COMPARISON_DONE
    ; Extra characters in input are wrong
    INC wrong
    INC DI
    MOV BL,[DI]      ; Load next character
    JMP CHECK_EXTRA_INPUT
 
CHECK_EXTRA_SAMPLE:
    ; Input ended, but check if sample has more
    CMP AL,'$'
    JE COMPARISON_DONE
    ; Missing characters are wrong
    INC wrong
    INC SI
    MOV AL,[SI]      ; Load next character
    JMP CHECK_EXTRA_SAMPLE
 
COMPARISON_DONE:
 
;--------- CALCULATE ACCURACY ----------
    MOV AX,correct
    ADD AX,wrong
    CMP AX,0
    JE NO_CHARACTERS
    MOV AX,correct
    MOV CX,100
    MUL CX            ; AX = correct * 100
    MOV BX,correct
    ADD BX,wrong      ; BX = total characters compared
    DIV BX            ; AX = accuracy
    MOV accuracy,AX
    JMP CALC_WPM
 
NO_CHARACTERS:
    MOV accuracy,0
    MOV wpm,0
    JMP DISPLAY
 
;--------- CALCULATE WPM (SIMPLIFIED) ----------
CALC_WPM:
    MOV AX,correct
    CMP AX,0
    JE NO_WPM
    ; words = correct / 5
    MOV BX,5
    XOR DX,DX
    DIV BX          ; AX = words
    ; If time is 0, make it 1 to avoid division by 0
    MOV BX,timeSec
    CMP BX,0
    JNE DIVIDE_TIME
    MOV BX,1
DIVIDE_TIME:
    ; wpm = (words * 60) / time
    MOV CX,60
    MUL CX          ; AX = words * 60
    DIV BX          ; AX = WPM
    MOV wpm,AX
    JMP DISPLAY
 
NO_WPM:
    MOV wpm,0
 
;--------- DISPLAY RESULTS ----------
DISPLAY:
    ; Correct characters
    LEA DX,correctM
    MOV AH,09H
    INT 21H
    MOV AX,correct
    CALL PRINTNUM
    LEA DX,CRLF
    MOV AH,09H
    INT 21H
    ; Wrong characters
    LEA DX,wrongM
    MOV AH,09H
    INT 21H
    MOV AX,wrong
    CALL PRINTNUM
    LEA DX,CRLF
    MOV AH,09H
    INT 21H
    ; Time
    LEA DX,timeM
    MOV AH,09H
    INT 21H
    MOV AX,timeSec
    CALL PRINTNUM
    LEA DX,CRLF
    MOV AH,09H
    INT 21H
    ; WPM
    LEA DX,wpmM
    MOV AH,09H
    INT 21H
    MOV AX,wpm
    CALL PRINTNUM
    LEA DX,CRLF
    MOV AH,09H
    INT 21H
    ; Accuracy
    LEA DX,accM
    MOV AH,09H
    INT 21H
    MOV AX,accuracy
    CALL PRINTNUM
    MOV DL,'%'
    MOV AH,02H
    INT 21H
    LEA DX,CRLF
    MOV AH,09H
    INT 21H
 
;--------- DISPLAY GRADE ----------
    LEA DX,gradeM
    MOV AH,09H
    INT 21H
    CMP accuracy,90
    JGE GRADE_BEST
    CMP accuracy,60
    JGE GRADE_GOOD
    ; Grade: Poor
    LEA DX,poorM
    JMP SHOW_GRADE
GRADE_BEST:
    LEA DX,bestM
    JMP SHOW_GRADE
GRADE_GOOD:
    LEA DX,goodM
SHOW_GRADE:
    MOV AH,09H
    INT 21H
 
;--------- EXIT ----------
    LEA DX,CRLF
    MOV AH,09H
    INT 21H
    MOV AH,4CH
    INT 21H
MAIN ENDP
 
;--------- PRINT NUMBER PROCEDURE ----------
PRINTNUM PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    ; Handle 0 separately
    CMP AX,0
    JNE START_CONVERT
    MOV DL,'0'
    MOV AH,02H
    INT 21H
    JMP PRINT_DONE
START_CONVERT:
    MOV CX,0        ; Counter for digits
    MOV BX,10       ; Divisor
DIVIDE:
    XOR DX,DX
    DIV BX          ; AX = quotient, DX = remainder
    PUSH DX         ; Save digit
    INC CX
    CMP AX,0
    JNE DIVIDE
PRINT_DIGITS:
    POP DX
    ADD DL,30H      ; Convert to ASCII
    MOV AH,02H
    INT 21H
    LOOP PRINT_DIGITS
PRINT_DONE:
    POP DX
    POP CX
    POP BX
    POP AX
    RET
PRINTNUM ENDP
 
END MAIN