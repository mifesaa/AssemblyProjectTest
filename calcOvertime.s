        THUMB

;========================================================
; Module 4 : Overtime Calculation Module
; - OT hours stored from 0x20002000 (word per employee)
; - OT rate by job grade using lookup table
; - ot_pay = ot_hours * rate
; - (Extra for visibility) also mirror OT hours into record at offset 40
;========================================================

EMP_BASE_ADDR       EQU 0x20000000
EMP_STRUCT_SIZE     EQU 68
EMP_COUNT           EQU 5

JOB_GRADE_OFF       EQU 12        ; packed (dept<<8 | grade)
EMP_OT_H_OFF        EQU 40        ; OT hours field in record (11th word)
EMP_OT_PAY_OFF      EQU 44        ; OT pay field in record  (12th word)

OT_BASE_ADDR        EQU 0x20002000

        ;---------------- LUT: index 0=A,1=B,2=C ----------------
        AREA    OT_RATE_DATA_M4, DATA, READONLY
OT_RATE_LUT_M4
        DCD     250              ; A
        DCD     200              ; B
        DCD     150              ; C

        AREA    OVERTIME_CODE_M4, CODE, READONLY
        EXPORT  calcOvertime

calcOvertime
        PUSH    {r4-r8, lr}

        ;--------------------------------------------------------
        ; Demo setup: write OT hours into OT_BASE (0x20002000...)
        ; Emp1=10, Emp2=5, Emp3=8, Emp4=12, Emp5=6
        ;--------------------------------------------------------
        LDR     r0, =OT_BASE_ADDR
        MOVS    r1, #10
        STR     r1, [r0, #0]
        MOVS    r1, #5
        STR     r1, [r0, #4]
        MOVS    r1, #8
        STR     r1, [r0, #8]
        MOVS    r1, #12
        STR     r1, [r0, #12]
        MOVS    r1, #6
        STR     r1, [r0, #16]

        ;--------------------------------------------------------
        ; Compute OT pay for each employee
        ;--------------------------------------------------------
        LDR     r4, =EMP_BASE_ADDR     ; record pointer
        MOVS    r5, #0                 ; index 0..4

emp_loop
        CMP     r5, #EMP_COUNT
        BGE     done

        ; grade is low byte (A=1,B=2,C=3) -> LUT index (0/1/2)
        LDR     r1, [r4, #JOB_GRADE_OFF]
        AND     r1, r1, #0xFF
        SUBS    r1, r1, #1

        ; rate = LUT[index]
        LDR     r2, =OT_RATE_LUT_M4
        LDR     r6, [r2, r1, LSL #2]

        ; hours = OT_BASE[index]
        LDR     r0, =OT_BASE_ADDR
        LDR     r7, [r0, r5, LSL #2]

        ; mirror hours into record (so it shows in memory window)
        STR     r7, [r4, #EMP_OT_H_OFF]

        ; pay = hours * rate
        MUL     r8, r7, r6
        STR     r8, [r4, #EMP_OT_PAY_OFF]

        ; next employee
        ADD     r4, r4, #EMP_STRUCT_SIZE
        ADDS    r5, r5, #1
        B       emp_loop

done
        POP     {r4-r8, pc}
        END
