        THUMB

;========================================================
; Module 11 — UART Pay-Slip Generator
; Prints for each employee:
;   ID, Net Salary, Tax, Allowance, Bonus, Final Pay
; UART routine:
;   - Write to UART_DR
;   - Wait for TX ready (TXFF=0)
;========================================================

        AREA    MODULE11_CODE, CODE, READONLY
        EXPORT  UART0_Init
        EXPORT  generatePayslips

;--------------------------
; Employee record layout
;--------------------------
EMP_BASE_ADDR       EQU 0x20000000
EMP_STRUCT_SIZE     EQU 68
EMP_COUNT           EQU 5

EMP_ID_OFF          EQU 0
EMP_TOT_ALLOW_OFF   EQU 48
EMP_TAX_OFF         EQU 52
EMP_NETSAL_OFF      EQU 56
EMP_BONUS_OFF       EQU 60

;--------------------------
; UART0 registers (PL011-style)
;--------------------------
UART0_BASE          EQU 0x4000C000
UART0_DR            EQU (UART0_BASE + 0x000)
UART0_FR            EQU (UART0_BASE + 0x018)
UARTFR_TXFF         EQU (1<<5)         ; TX FIFO Full

; Optional init regs (if your sim needs init)
UART0_IBRD          EQU (UART0_BASE + 0x024)
UART0_FBRD          EQU (UART0_BASE + 0x028)
UART0_LCRH          EQU (UART0_BASE + 0x02C)
UART0_CTL           EQU (UART0_BASE + 0x030)

;========================================================
; UART0_Init (optional but safe)
; 8N1, enable UART + TX (basic)
;========================================================
UART0_Init
        PUSH    {r0-r2, lr}

        ; Disable UART
        LDR     r0, =UART0_CTL
        MOVS    r1, #0
        STR     r1, [r0]

        ; Set baud divisors (dummy values for sim; ok for UART window)
        LDR     r0, =UART0_IBRD
        MOVS    r1, #8
        STR     r1, [r0]

        LDR     r0, =UART0_FBRD
        MOVS    r1, #44
        STR     r1, [r0]

        ; 8-bit, FIFO enable (WLEN=3 at bits 5:6)
        LDR     r0, =UART0_LCRH
        MOVS    r1, #(1<<4)            ; FEN
        ORR     r1, r1, #(3<<5)        ; WLEN=8
        STR     r1, [r0]

        ; Enable UART, TXE
        LDR     r0, =UART0_CTL
        MOVS    r1, #(1<<0)            ; UARTEN
        ORR     r1, r1, #(1<<8)        ; TXE
        STR     r1, [r0]

        POP     {r0-r2, pc}


;========================================================
; PutCharUART: sends char in r0 (low byte)
;========================================================
PutCharUART
        PUSH    {r1-r2, lr}
WaitTX
        LDR     r1, =UART0_FR
        LDR     r2, [r1]
        TST     r2, #UARTFR_TXFF
        BNE     WaitTX

        LDR     r1, =UART0_DR
        STRB    r0, [r1]
        POP     {r1-r2, pc}

;========================================================
; PutStringUART: r0 = pointer to null-terminated string
;========================================================
PutStringUART
        PUSH    {r1-r2, lr}
StrLoop
        LDRB    r1, [r0]
        CMP     r1, #0
        BEQ     StrDone
        MOV     r2, r0
        MOV     r0, r1
        BL      PutCharUART
        MOV     r0, r2
        ADDS    r0, r0, #1
        B       StrLoop
StrDone
        POP     {r1-r2, pc}

;========================================================
; PutCRLF
;========================================================
PutCRLF
        PUSH    {lr}
        MOVS    r0, #13        ; '\r'
        BL      PutCharUART
        MOVS    r0, #10        ; '\n'
        BL      PutCharUART
        POP     {pc}

;========================================================
; PrintU32Dec: prints unsigned int in r0 as decimal ASCII
; Uses buffer, builds digits reverse, then prints forward
;========================================================
        AREA    MODULE11_DATA, DATA, READWRITE
DecBuf
        SPACE   12             ; enough for 32-bit decimal + null

        AREA    MODULE11_CODE, CODE, READONLY

PrintU32Dec
        PUSH    {r1-r7, lr}

        ; r0 = value
        LDR     r6, =DecBuf
        ADDS    r6, r6, #11     ; write from end
        MOVS    r1, #0
        STRB    r1, [r6]        ; null-terminate
        SUBS    r6, r6, #1

        CMP     r0, #0
        BNE     DecLoop

        ; print "0"
        MOVS    r2, #'0'
        STRB    r2, [r6]
        MOV     r0, r6
        BL      PutStringUART
        B       DecDone

DecLoop
        ; q = n / 10, r = n - q*10
        MOVS    r1, #10
        UDIV    r2, r0, r1      ; q in r2
        MUL     r3, r2, r1      ; q*10
        SUBS    r4, r0, r3      ; r in r4 (0..9)
        ADDS    r4, r4, #'0'
        STRB    r4, [r6]

        MOV     r0, r2          ; n = q
        SUBS    r6, r6, #1
        CMP     r0, #0
        BNE     DecLoop

        ADDS    r6, r6, #1      ; point to first digit
        MOV     r0, r6
        BL      PutStringUART

DecDone
        POP     {r1-r7, pc}


;========================================================
; GeneratePayslips
;========================================================
generatePayslips
        PUSH    {r4-r11, lr}

        ; init UART (safe)
        BL      UART0_Init

        ; Header
        LDR     r0, =Hdr
        BL      PutStringUART
        BL      PutCRLF

        LDR     r4, =EMP_BASE_ADDR
        MOVS    r5, #EMP_COUNT

EmpLoop
        ; "---- Payslip ----"
        LDR     r0, =Sep
        BL      PutStringUART
        BL      PutCRLF

        ; ID
        LDR     r0, =LblID
        BL      PutStringUART
        LDR     r0, [r4, #EMP_ID_OFF]
        BL      PrintU32Dec
        BL      PutCRLF

        ; Net Salary
        LDR     r0, =LblNet
        BL      PutStringUART
        LDR     r0, [r4, #EMP_NETSAL_OFF]
        BL      PrintU32Dec
        BL      PutCRLF

        ; Tax
        LDR     r0, =LblTax
        BL      PutStringUART
        LDR     r0, [r4, #EMP_TAX_OFF]
        BL      PrintU32Dec
        BL      PutCRLF

        ; Allowance
        LDR     r0, =LblAll
        BL      PutStringUART
        LDR     r0, [r4, #EMP_TOT_ALLOW_OFF]
        BL      PrintU32Dec
        BL      PutCRLF

        ; Bonus
        LDR     r0, =LblBon
        BL      PutStringUART
        LDR     r0, [r4, #EMP_BONUS_OFF]
        BL      PrintU32Dec
        BL      PutCRLF

        ; Final Pay = Net + Bonus
        LDR     r0, =LblFinal
        BL      PutStringUART
        LDR     r1, [r4, #EMP_NETSAL_OFF]
        LDR     r2, [r4, #EMP_BONUS_OFF]
        ADDS    r0, r1, r2
        BL      PrintU32Dec
        BL      PutCRLF

        ; blank line
        BL      PutCRLF

        ; next employee
        ADD     r4, r4, #EMP_STRUCT_SIZE
        SUBS    r5, r5, #1
        BNE     EmpLoop

        ; Footer
        LDR     r0, =Ftr
        BL      PutStringUART
        BL      PutCRLF

        POP     {r4-r11, pc}

;--------------------------
; Strings
;--------------------------
Hdr     DCB "=== PayrollSys-32 UART Pay-Slip Output ===",0
Sep     DCB "------------------------------",0
LblID   DCB "Employee ID: ",0
LblNet  DCB "Net Salary : ",0
LblTax  DCB "Tax        : ",0
LblAll  DCB "Allowance  : ",0
LblBon  DCB "Bonus      : ",0
LblFinal DCB "Final Pay  : ",0
Ftr     DCB "=== End of Report ===",0

        END
