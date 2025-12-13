        THUMB

        AREA    MODULE8_CODE, CODE, READONLY
        EXPORT  sortByNetSalary

EMP_BASE_ADDR       EQU 0x20000000
SORT_BASE_ADDR      EQU 0x20005000

EMP_STRUCT_SIZE     EQU 68
EMP_COUNT           EQU 5
EMP_NETSAL_OFF      EQU 56

sortByNetSalary
        PUSH    {r4-r11, lr}

;========================
; Copy 5 records to 0x20005000 (68*5=340 bytes)
;========================
        LDR     r0, =EMP_BASE_ADDR
        LDR     r1, =SORT_BASE_ADDR
        LDR     r2, =340

CopyLoop
        LDRB    r3, [r0], #1
        STRB    r3, [r1], #1
        SUBS    r2, r2, #1
        BNE     CopyLoop

;========================
; Bubble sort descending by net salary
;========================
        MOVS    r8, #EMP_COUNT
        SUBS    r8, r8, #1              ; outer bound starts at 4

OuterLoop
        MOVS    r9, #0                  ; j = 0

InnerLoop
        ; ptr1 = SORT_BASE + j*68
        LDR     r4, =SORT_BASE_ADDR
        MOV     r5, r9
        LSLS    r5, r5, #6              ; j*64
        ADD     r5, r5, r9, LSL #2      ; + j*4  => j*68
        ADD     r4, r4, r5              ; r4 = ptr1

        ; ptr2 = ptr1 + 68
        ADD     r6, r4, #EMP_STRUCT_SIZE

        ; compare net salaries
        LDR     r0, [r4, #EMP_NETSAL_OFF]
        LDR     r1, [r6, #EMP_NETSAL_OFF]

        ; if net1 >= net2 -> ok (descending), no swap
        CMP     r0, r1
        BGE     NoSwap

        ; swap full 68 bytes
        MOVS    r10, #EMP_STRUCT_SIZE

SwapLoop
        LDRB    r2, [r4]
        LDRB    r3, [r6]
        STRB    r3, [r4]
        STRB    r2, [r6]
        ADDS    r4, r4, #1
        ADDS    r6, r6, #1
        SUBS    r10, r10, #1
        BNE     SwapLoop

NoSwap
        ADDS    r9, r9, #1
        CMP     r9, r8
        BLT     InnerLoop

        SUBS    r8, r8, #1
        BNE     OuterLoop

        POP     {r4-r11, pc}
        END
