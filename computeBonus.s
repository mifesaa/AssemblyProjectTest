        THUMB

;========================================================
; Module 10 — Bonus & Performance Rating Engine
;========================================================

        AREA    MODULE10_CODE, CODE, READONLY
        EXPORT  computeBonus

EMP_BASE_ADDR       EQU 0x20000000
EMP_STRUCT_SIZE     EQU 68
EMP_COUNT           EQU 5

EMP_SALARY_OFF      EQU 8
EMP_BONUS_OFF       EQU 60

SCORE_BASE          EQU 0x20006000   ; performance scores

computeBonus
        PUSH    {r4-r9, lr}

;--------------------------------------------------------
; DEMO SETUP — initialize scores (for verification)
; Emp1 = 92  ? 25%
; Emp2 = 80  ? 15%
; Emp3 = 70  ? 8%
; Emp4 = 55  ? 0%
; Emp5 = 95  ? 25%
;--------------------------------------------------------
        LDR     r0, =SCORE_BASE
        MOVS    r1, #92
        STR     r1, [r0, #0]
        MOVS    r1, #80
        STR     r1, [r0, #4]
        MOVS    r1, #70
        STR     r1, [r0, #8]
        MOVS    r1, #55
        STR     r1, [r0, #12]
        MOVS    r1, #95
        STR     r1, [r0, #16]

;--------------------------------------------------------
; Bonus computation loop
;--------------------------------------------------------
        LDR     r4, =EMP_BASE_ADDR
        LDR     r5, =SCORE_BASE
        MOVS    r6, #EMP_COUNT

EmpLoop
        ; load score & base salary
        LDR     r0, [r5]                    ; score
        LDR     r1, [r4, #EMP_SALARY_OFF]   ; base salary

        ; decide rate
        CMP     r0, #90
        BGE     Rate25
        CMP     r0, #75
        BGE     Rate15
        CMP     r0, #60
        BGE     Rate8

        MOVS    r2, #0
        B       CalcBonus

Rate25
        MOVS    r2, #25
        B       CalcBonus

Rate15
        MOVS    r2, #15
        B       CalcBonus

Rate8
        MOVS    r2, #8

CalcBonus
        ; bonus = base * rate / 100
        MUL     r3, r1, r2
        MOVS    r7, #100
        UDIV    r3, r3, r7

        ; add to bonus field
        LDR     r8, [r4, #EMP_BONUS_OFF]
        ADD     r8, r8, r3
        STR     r8, [r4, #EMP_BONUS_OFF]

        ; next employee
        ADD     r4, r4, #EMP_STRUCT_SIZE
        ADD     r5, r5, #4
        SUBS    r6, r6, #1
        BNE     EmpLoop

        POP     {r4-r9, pc}
        END
