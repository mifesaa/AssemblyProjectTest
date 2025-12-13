        THUMB

;========================================================
; Module 9 — Departmental Salary Summary
; Summary table at 0x20005220
;========================================================

        AREA    MODULE9_CODE, CODE, READONLY
        EXPORT  deptSummary

EMP_BASE_ADDR       EQU 0x20000000
EMP_STRUCT_SIZE     EQU 68
EMP_COUNT           EQU 5

EMP_GRDDEPT_OFF     EQU 12
EMP_NETSAL_OFF      EQU 56

; 0x20005000 ? Module 8 (sorted list)
; 0x20005220 ? Module 9 (summary table)  ?
; 0x20006000 ? Module 10 (scores)
SUMMARY_BASE        EQU 0x20005220   ; IT, HR, Admin totals

deptSummary
        PUSH    {r4-r9, lr}

        ;--------------------------------------------
        ; Clear summary table
        ;--------------------------------------------
        LDR     r0, =SUMMARY_BASE
        MOVS    r1, #0
        STR     r1, [r0]          ; total_salary_IT
        STR     r1, [r0, #4]      ; total_salary_HR
        STR     r1, [r0, #8]      ; total_salary_Admin

        ;--------------------------------------------
        ; Loop through employees
        ;--------------------------------------------
        LDR     r4, =EMP_BASE_ADDR
        MOVS    r5, #EMP_COUNT

EmpLoop
        ; net salary
        LDR     r6, [r4, #EMP_NETSAL_OFF]

        ; department code = upper byte of packed word
        LDR     r7, [r4, #EMP_GRDDEPT_OFF]
        LSRS    r7, r7, #8
        AND     r7, r7, #0xFF     ; 1=IT, 2=HR, 3=Admin

        LDR     r8, =SUMMARY_BASE

        CMP     r7, #1
        BEQ     AddIT
        CMP     r7, #2
        BEQ     AddHR
        CMP     r7, #3
        BEQ     AddAdmin
        B       NextEmp

AddIT
        LDR     r9, [r8]
        ADD     r9, r9, r6
        STR     r9, [r8]
        B       NextEmp

AddHR
        LDR     r9, [r8, #4]
        ADD     r9, r9, r6
        STR     r9, [r8, #4]
        B       NextEmp

AddAdmin
        LDR     r9, [r8, #8]
        ADD     r9, r9, r6
        STR     r9, [r8, #8]

NextEmp
        ADD     r4, r4, #EMP_STRUCT_SIZE
        SUBS    r5, r5, #1
        BNE     EmpLoop

        POP     {r4-r9, pc}
        END
