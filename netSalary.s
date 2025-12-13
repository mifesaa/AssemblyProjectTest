        THUMB

        AREA    MODULE7_CODE, CODE, READONLY
        EXPORT  netSalary

;---------------- Employee layout -----------------------
EMP_BASE_ADDR       EQU 0x20000000
EMP_STRUCT_SIZE     EQU 68
EMP_COUNT           EQU 5

EMP_SALARY_OFF      EQU 8
EMP_LEAVEDED_OFF    EQU 32
EMP_FLAGS_OFF       EQU 36
EMP_OT_PAY_OFF      EQU 44
EMP_TOT_ALLOW_OFF   EQU 48
EMP_TAX_OFF         EQU 52
EMP_NETSAL_OFF      EQU 56

; Use bit1 for overflow so it doesn't clash with other flags (like LDEFICIT bit0)
OVERFLOW_FLAG       EQU 0x02

netSalary
        PUSH    {r4-r9, lr}

        LDR     r4, =EMP_BASE_ADDR
        MOVS    r5, #EMP_COUNT

EmpLoop
        ; Load components
        LDR     r0, [r4, #EMP_SALARY_OFF]     ; base
        LDR     r1, [r4, #EMP_TOT_ALLOW_OFF]  ; allowance
        LDR     r2, [r4, #EMP_OT_PAY_OFF]     ; ot_pay
        LDR     r3, [r4, #EMP_TAX_OFF]        ; tax
        LDR     r6, [r4, #EMP_LEAVEDED_OFF]   ; leave_deduction

        ; Load flags and clear overflow bit only
        LDR     r7, [r4, #EMP_FLAGS_OFF]
        BIC     r7, r7, #OVERFLOW_FLAG

        ; sum = base + allowance  (check carry)
        ADDS    r8, r0, r1
        BCC     no_of1
        ORR     r7, r7, #OVERFLOW_FLAG
no_of1

        ; sum = sum + ot_pay      (check carry)
        ADDS    r8, r8, r2
        BCC     no_of2
        ORR     r7, r7, #OVERFLOW_FLAG
no_of2

        ; sum = sum - tax         (check borrow => underflow/overflow)
        SUBS    r8, r8, r3
        BCS     no_b1             ; C=1 => no borrow
        ORR     r7, r7, #OVERFLOW_FLAG
no_b1

        ; sum = sum - leave_deduction (check borrow)
        SUBS    r8, r8, r6
        BCS     no_b2
        ORR     r7, r7, #OVERFLOW_FLAG
no_b2

        ; store
        STR     r7, [r4, #EMP_FLAGS_OFF]
        STR     r8, [r4, #EMP_NETSAL_OFF]

        ; next
        ADD     r4, r4, #EMP_STRUCT_SIZE
        SUBS    r5, r5, #1
        BNE     EmpLoop

        POP     {r4-r9, pc}
        END
