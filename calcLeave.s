        THUMB

;========================================================
; Module 3 : Leave Management & Deduction
;========================================================

        AREA    MODULE3_CODE, CODE, READONLY
        EXPORT  calcLeave

EMP_BASE_ADDR       EQU 0x20000000
EMP_STRUCT_SIZE     EQU 68
EMP_COUNT           EQU 5

EMP_PRESENT_OFF     EQU 28
EMP_LEAVEDED_OFF    EQU 32
EMP_FLAGS_OFF       EQU 36

MIN_PRESENT         EQU 22
DED_PER_DAY         EQU 300
DEFICIT_LIMIT       EQU 5
LDEFICIT_MASK       EQU 1

calcLeave
        PUSH    {r4-r8, lr}

        LDR     r4, =EMP_BASE_ADDR
        MOVS    r5, #EMP_COUNT

Loop
        LDR     r0, [r4, #EMP_PRESENT_OFF]
        CMP     r0, #MIN_PRESENT
        BGE     NoDed

        ; deficit = 22 - present
        MOVS    r1, #MIN_PRESENT
        SUBS    r2, r1, r0

        ; deduction = deficit * 300
        LDR     r3, =DED_PER_DAY
        MUL     r6, r2, r3
        STR     r6, [r4, #EMP_LEAVEDED_OFF]

        ; flag
        LDR     r7, [r4, #EMP_FLAGS_OFF]
        CMP     r2, #DEFICIT_LIMIT
        BHI     SetFlag

ClearFlag
        BIC     r7, r7, #LDEFICIT_MASK
        STR     r7, [r4, #EMP_FLAGS_OFF]
        B       Next

SetFlag
        ORR     r7, r7, #LDEFICIT_MASK
        STR     r7, [r4, #EMP_FLAGS_OFF]
        B       Next

NoDed
        MOVS    r6, #0
        STR     r6, [r4, #EMP_LEAVEDED_OFF]
        LDR     r7, [r4, #EMP_FLAGS_OFF]
        BIC     r7, r7, #LDEFICIT_MASK
        STR     r7, [r4, #EMP_FLAGS_OFF]

Next
        ADD     r4, r4, #EMP_STRUCT_SIZE
        SUBS    r5, r5, #1
        BNE     Loop

        POP     {r4-r8, pc}
        END
