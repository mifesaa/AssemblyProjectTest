        THUMB

;========================================================
; Module 2 : Attendance Data Loader (31-day log)
;========================================================

;==================== CONSTANTS =========================
EMP_BASE_ADDR       EQU 0x20000000
EMP_STRUCT_SIZE     EQU 68
EMP_COUNT           EQU 5

EMP_ATTPTR_OFF      EQU 20
EMP_PRESENT_OFF     EQU 28

DAYS_IN_MONTH       EQU 31

ATT1_BASE           EQU 0x20001000
ATT2_BASE           EQU 0x20001100
ATT3_BASE           EQU 0x20001200
ATT4_BASE           EQU 0x20001300
ATT5_BASE           EQU 0x20001400

;========================================================
; DATA AREA : Attendance logs (31 bytes each)
;========================================================
        AREA    MODULE2_DATA, DATA, READONLY

att_emp1 DCB 1,1,1,1,1, 1,1,1,1,1, 1,1,1,1,1, 1,1,1,1,1, 1,1,1,1,1, 0,0,0,0,0,0
att_emp2 DCB 1,1,1,1,1, 1,1,1,1,1, 1,1,1,1,1, 1,1,1,1,1, 1,1, 0,0,0,0,0,0,0,0,0
att_emp3 DCB 1,1,1,1,1, 1,1,1,1,1, 1,1,1,1,1, 1,1,1,1,1, 1,1,1,1,1, 1,1,1, 0,0,0
att_emp4 DCB 1,1,1,1,1, 1,1,1,1,1, 1,1,1,1,1, 1,1,1,1,1, 0,0,0,0,0,0,0,0,0,0,0
att_emp5 DCB 1,1,1,1,1, 1,1,1,1,1, 1,1,1,1,1, 1,1,1,1,1, 1,1,1,1,1, 1,0,0,0,0,0

;========================================================
; CODE AREA (IMPORTANT — fixes your error)
;========================================================
        AREA    MODULE2_CODE, CODE, READONLY
        EXPORT  processAttendance

processAttendance
        PUSH    {r4-r8, lr}

        ; Copy logs to RAM
        LDR r0, =att_emp1   ; src
        LDR r1, =ATT1_BASE
        BL  Copy31

        LDR r0, =att_emp2
        LDR r1, =ATT2_BASE
        BL  Copy31

        LDR r0, =att_emp3
        LDR r1, =ATT3_BASE
        BL  Copy31

        LDR r0, =att_emp4
        LDR r1, =ATT4_BASE
        BL  Copy31

        LDR r0, =att_emp5
        LDR r1, =ATT5_BASE
        BL  Copy31

        ; Count attendance per employee
        LDR     r4, =EMP_BASE_ADDR
        MOVS    r5, #EMP_COUNT

EmpLoop
        LDR     r0, [r4, #EMP_ATTPTR_OFF]
        BL      Count31
        STR     r0, [r4, #EMP_PRESENT_OFF]

        ADD     r4, r4, #EMP_STRUCT_SIZE
        SUBS    r5, r5, #1
        BNE     EmpLoop

        POP     {r4-r8, pc}

;----------------- Copy 31 bytes ------------------------
Copy31
        PUSH    {r2-r3, lr}
        MOVS    r2, #DAYS_IN_MONTH

CpyLoop
        LDRB    r3, [r0], #1
        STRB    r3, [r1], #1
        SUBS    r2, r2, #1
        BNE     CpyLoop

        POP     {r2-r3, pc}

;----------------- Count 31 bytes -----------------------
Count31
        PUSH    {r1-r4, lr}
        MOV     r1, r0
        MOVS    r2, #DAYS_IN_MONTH
        MOVS    r3, #0

CntLoop
        LDRB    r4, [r1], #1
        CMP     r4, #1
        BNE     Skip
        ADDS    r3, r3, #1
Skip
        SUBS    r2, r2, #1
        BNE     CntLoop

        MOV     r0, r3
        POP     {r1-r4, pc}

        END
