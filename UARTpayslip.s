        THUMB
        PRESERVE8

;========================================================
; Module 11 — PaySlip via ITM (shows in Debug (printf) Viewer)
; Prints: ID, Net, Tax, Allow, Bonus, FinalPay
; FinalPay = Net + Bonus (also stored in record at OFF_FINAL = 64)
;========================================================

;---------------------------
; Employee record layout (must match your project)
;---------------------------
EMP_BASE_ADDR       EQU 0x20000000
EMP_STRUCT_SIZE     EQU 68
EMP_COUNT           EQU 5

OFF_ID              EQU 0
OFF_ALLOW           EQU 48
OFF_TAX             EQU 52
OFF_NETSAL          EQU 56
OFF_BONUS           EQU 60
OFF_FINAL           EQU 64

;---------------------------
; ITM / Core Debug registers
;---------------------------
ITM_STIM0           EQU 0xE0000000
ITM_TCR             EQU 0xE0000E80
ITM_TER             EQU 0xE0000E00
DEMCR               EQU 0xE000EDFC
ITM_LAR             EQU 0xE0000FB0

;========================================================
; CODE
;========================================================
        AREA UART_CODE, CODE, READONLY

        EXPORT  ITM_Init
        EXPORT  Enable_ITM
        EXPORT  UART_SendByte
        EXPORT  UART_SendString
        EXPORT  UART_NewLine
        EXPORT  UART_SendNumber
        EXPORT  PrintPaySlipAll

;--------------------------------------------------------
; ITM_Init / Enable_ITM
;--------------------------------------------------------
ITM_Init
Enable_ITM
        PUSH    {lr}

        ; Enable trace in DEMCR (TRCENA bit 24)
        LDR     r0, =DEMCR
        LDR     r1, [r0]
        ORR     r1, r1, #(1 << 24)
        STR     r1, [r0]

        ; Unlock ITM
        LDR     r0, =ITM_LAR
        LDR     r1, =0xC5ACCE55
        STR     r1, [r0]

        ; Enable ITM
        LDR     r0, =ITM_TCR
        LDR     r1, =0x0001000D
        STR     r1, [r0]

        ; Enable stimulus port 0
        LDR     r0, =ITM_TER
        MOVS    r1, #1
        STR     r1, [r0]

        POP     {pc}

;--------------------------------------------------------
; UART_SendByte (ITM port0)
; r0 = byte/char
;--------------------------------------------------------
UART_SendByte
        PUSH    {r1, r2, lr}

        ; if ITM not enabled, exit
        LDR     r1, =ITM_TCR
        LDR     r2, [r1]
        TST     r2, #1
        BEQ     usb_exit

        LDR     r1, =ITM_STIM0
        STRB    r0, [r1]

usb_exit
        POP     {r1, r2, pc}

;--------------------------------------------------------
; UART_SendString
; r0 = address of null-terminated string
;--------------------------------------------------------
UART_SendString
        PUSH    {r1, r2, lr}
        MOV     r1, r0              ; r1 = ptr

StrLoop
        LDRB    r0, [r1]
        CMP     r0, #0
        BEQ     StrDone
        BL      UART_SendByte
        ADDS    r1, r1, #1
        B       StrLoop

StrDone
        POP     {r1, r2, pc}

;--------------------------------------------------------
; UART_NewLine  (CRLF)
;--------------------------------------------------------
UART_NewLine
        PUSH    {lr}
        MOVS    r0, #13
        BL      UART_SendByte
        MOVS    r0, #10
        BL      UART_SendByte
        POP     {pc}

;--------------------------------------------------------
; UART_SendNumber (unsigned 32-bit decimal)
; r0 = number
;--------------------------------------------------------
UART_SendNumber
        PUSH    {r1-r7, lr}

        MOV     r1, r0              ; working copy
        LDR     r2, =DivTable
        MOVS    r7, #0              ; printed_any flag

DigitLoop
        LDR     r3, [r2], #4
        CMP     r3, #0
        BEQ     NumDone

        MOVS    r4, #0              ; digit counter

CountLoop
        CMP     r1, r3
        BLT     WriteDigit
        SUBS    r1, r1, r3
        ADDS    r4, r4, #1
        B       CountLoop

WriteDigit
        CMP     r7, #0
        BNE     PrintIt

        ; skip leading zeros
        CMP     r4, #0
        BEQ     DigitLoop
        MOVS    r7, #1

PrintIt
        ADDS    r0, r4, #'0'
        BL      UART_SendByte
        B       DigitLoop

NumDone
        CMP     r7, #0
        BNE     ExitNum
        MOVS    r0, #'0'
        BL      UART_SendByte

ExitNum
        POP     {r1-r7, pc}

DivTable
        DCD     1000000000
        DCD     100000000
        DCD     10000000
        DCD     1000000
        DCD     100000
        DCD     10000
        DCD     1000
        DCD     100
        DCD     10
        DCD     1
        DCD     0

;--------------------------------------------------------
; PrintPaySlipAll
; FinalPay = Net + Bonus (store at OFF_FINAL)
;--------------------------------------------------------
PrintPaySlipAll
        PUSH    {r4-r8, lr}

        LDR     r4, =EMP_BASE_ADDR
        MOVS    r5, #0

EmpLoop
        CMP     r5, #EMP_COUNT
        BGE     Done

        ; Employee ID
        LDR     r0, =str_ID
        BL      UART_SendString
        LDR     r0, [r4, #OFF_ID]
        BL      UART_SendNumber
        BL      UART_NewLine

        ; Net Salary
        LDR     r0, =str_Net
        BL      UART_SendString
        LDR     r0, [r4, #OFF_NETSAL]
        BL      UART_SendNumber
        BL      UART_NewLine

        ; Tax
        LDR     r0, =str_Tax
        BL      UART_SendString
        LDR     r0, [r4, #OFF_TAX]
        BL      UART_SendNumber
        BL      UART_NewLine

        ; Allowance
        LDR     r0, =str_Allow
        BL      UART_SendString
        LDR     r0, [r4, #OFF_ALLOW]
        BL      UART_SendNumber
        BL      UART_NewLine

        ; Bonus
        LDR     r0, =str_Bonus
        BL      UART_SendString
        LDR     r0, [r4, #OFF_BONUS]
        BL      UART_SendNumber
        BL      UART_NewLine

        ; Final Pay = Net + Bonus
        LDR     r6, [r4, #OFF_NETSAL]
        LDR     r7, [r4, #OFF_BONUS]
        ADDS    r8, r6, r7
        STR     r8, [r4, #OFF_FINAL]

        LDR     r0, =str_Final
        BL      UART_SendString
        MOV     r0, r8
        BL      UART_SendNumber
        BL      UART_NewLine
        BL      UART_NewLine

        ; next record
        ADD     r4, r4, #EMP_STRUCT_SIZE
        ADDS    r5, r5, #1
        B       EmpLoop

Done
        POP     {r4-r8, pc}

;========================================================
; STRINGS
;========================================================
        AREA UART_STR, DATA, READONLY

str_ID      DCB "Employee ID: ",0
str_Net     DCB "Net Salary: ",0
str_Tax     DCB "Tax: ",0
str_Allow   DCB "Allowance: ",0
str_Bonus   DCB "Bonus: ",0
str_Final   DCB "Final Pay: ",0

        END
