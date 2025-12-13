        THUMB

;========================================================
; Module 5 — Allowance Processor (Final Safe Version)
; HRA = 20% of base salary (fixed-point integer math)
; Medical = 3000
; Transport: IT=5000, HR=4000, Admin=3500
; total_allowance = HRA + 3000 + transport
; Store total_allowance into EMP_TOT_ALLOW_OFF
;========================================================

EMP_BASE_ADDR       EQU 0x20000000
EMP_STRUCT_SIZE     EQU 68
EMP_COUNT           EQU 5

EMP_SALARY_OFF      EQU 8
EMP_GRDDEPT_OFF     EQU 12          ; packed: (dept<<8) | grade
EMP_TOT_ALLOW_OFF   EQU 48          ; total allowance output

MEDICAL_FIXED       EQU 3000

        ;------------------------------
        ; Transport LUT by Dept index
        ; Dept codes: IT=1, HR=2, Admin=3
        ; index = dept-1 => 0..2
        ;------------------------------
        AREA    MODULE5_DATA, DATA, READONLY
TRANSPORT_LUT
        DCD     5000        ; IT
        DCD     4000        ; HR
        DCD     3500        ; Admin

        AREA    MODULE5_CODE, CODE, READONLY
        EXPORT  processAllowance

processAllowance
        PUSH    {r4-r8, lr}

        LDR     r4, =EMP_BASE_ADDR
        MOVS    r5, #EMP_COUNT

EmpLoop
        ; salary
        LDR     r0, [r4, #EMP_SALARY_OFF]

        ; HRA = salary * 20 / 100  (fixed-point integer)
        MOVS    r1, #20
        MUL     r6, r0, r1          ; salary*20
        MOVS    r2, #100
        UDIV    r6, r6, r2          ; r6 = HRA

        ; dept = (packed >> 8) & 0xFF
        LDR     r3, [r4, #EMP_GRDDEPT_OFF]
        LSRS    r3, r3, #8
        AND     r3, r3, #0xFF       ; dept = 1..3
        SUBS    r3, r3, #1          ; index = 0..2

        ; transport = LUT[index]
        LDR     r7, =TRANSPORT_LUT
        LDR     r7, [r7, r3, LSL #2]

        ; total = HRA + 3000 + transport
        LDR     r8, =MEDICAL_FIXED
        ADD     r6, r6, r8
        ADD     r6, r6, r7

        ; store total allowance in record
        STR     r6, [r4, #EMP_TOT_ALLOW_OFF]

        ; next employee
        ADD     r4, r4, #EMP_STRUCT_SIZE
        SUBS    r5, r5, #1
        BNE     EmpLoop

        POP     {r4-r8, pc}
        END
