        THUMB

;========================================================
; Module 5 — Allowance Processor (FINAL CLEAN VERSION)
; Writes allowance pointer + values like attendance
;========================================================

EMP_BASE_ADDR       EQU 0x20000000
EMP_STRUCT_SIZE     EQU 68
EMP_COUNT           EQU 5

EMP_SALARY_OFF      EQU 8
EMP_GRDDEPT_OFF     EQU 12
EMP_ALLOWPTR_OFF    EQU 24
EMP_TOT_ALLOW_OFF   EQU 48

ALLOW_BASE_ADDR     EQU 0x20005500     ; <<< CLEAN RAM ZONE
ALLOW_REC_SIZE      EQU 16             ; 4 words per employee

        AREA    MODULE5_DATA, DATA, READONLY
TRANSPORT_LUT
        DCD     5000        ; IT
        DCD     4000        ; HR
        DCD     3500        ; Admin

        AREA    MODULE5_CODE, CODE, READONLY
        EXPORT  processAllowance

processAllowance
        PUSH    {r4-r9, lr}

        LDR     r4, =EMP_BASE_ADDR     ; employee ptr
        LDR     r10, =ALLOW_BASE_ADDR  ; allowance table base
        MOVS    r5, #0                ; employee index

EmpLoop
        CMP     r5, #EMP_COUNT
        BGE     Done

        ;--------------------------------
        ; salary
        ;--------------------------------
        LDR     r0, [r4, #EMP_SALARY_OFF]

        ; HRA = salary * 20 / 100
        MOVS    r1, #20
        MUL     r6, r0, r1
        MOVS    r2, #100
        UDIV    r6, r6, r2             ; r6 = HRA

        ;--------------------------------
        ; dept extract
        ;--------------------------------
        LDR     r3, [r4, #EMP_GRDDEPT_OFF]
        LSRS    r3, r3, #8
        AND     r3, r3, #0xFF
        SUBS    r3, r3, #1

        ; transport
        LDR     r7, =TRANSPORT_LUT
        LDR     r7, [r7, r3, LSL #2]

        ; medical
        LDR     r8, =3000

        ; total allowance
        ADD     r9, r6, r8
        ADD     r9, r9, r7

        ;--------------------------------
        ; allowance table address
        ;--------------------------------
        MOV     r0, r5
        LSLS    r0, r0, #4             ; index * 16
        ADD     r0, r10, r0             ; r0 = allow_ptr

        ; store pointer in employee record
        STR     r0, [r4, #EMP_ALLOWPTR_OFF]

        ; store breakdown
        STR     r6, [r0, #0]            ; HRA
        STR     r8, [r0, #4]            ; Medical
        STR     r7, [r0, #8]            ; Transport
        STR     r9, [r0, #12]           ; Total

        ; store total in record
        STR     r9, [r4, #EMP_TOT_ALLOW_OFF]

        ;--------------------------------
        ; next employee
        ;--------------------------------
        ADD     r4, r4, #EMP_STRUCT_SIZE
        ADDS    r5, r5, #1
        B       EmpLoop

Done
        POP     {r4-r9, pc}
        END
