        THUMB

;========================================================
; Module 1 : Employee Record Initialization
; File     : initRecord.s
;========================================================

        ;-----------------------------------------------
        ; Data section: employee name strings
        ;-----------------------------------------------
        AREA    EMP_STRINGS, DATA, READWRITE

emp1_name   DCB "ALICE",0
            ALIGN
emp2_name   DCB "BOB",0
            ALIGN
emp3_name   DCB "CAROL",0
            ALIGN
emp4_name   DCB "DAVE",0
            ALIGN
emp5_name   DCB "ERIN",0
            ALIGN

        AREA    EMP_MISC, DATA, READWRITE

; placeholder allowance tables (not yet used)
emp1_allow_tbl   SPACE   16
emp2_allow_tbl   SPACE   16
emp3_allow_tbl   SPACE   16
emp4_allow_tbl   SPACE   16
emp5_allow_tbl   SPACE   16


;========================================================
; Code section
;========================================================
        AREA    INITREC_CODE, CODE, READONLY

        EXPORT  initRecord

;----------- Structure layout (word offsets) ------------
EMP_ID_OFF          EQU 0      ; Employee ID
EMP_NAMEPTR_OFF     EQU 4      ; Name pointer
EMP_SALARY_OFF      EQU 8      ; Base salary
EMP_GRDDEPT_OFF     EQU 12     ; Grade + Dept packed
EMP_BANKACC_OFF     EQU 16     ; Bank account
EMP_ATTPTR_OFF      EQU 20     ; Attendance log pointer
EMP_ALLOWPTR_OFF    EQU 24     ; Allowance table pointer

; reserved fields for later modules (all 32-bit words)
EMP_PRESENT_OFF     EQU 28
EMP_LEAVEDED_OFF    EQU 32
EMP_FLAGS_OFF       EQU 36
EMP_OT_H_OFF        EQU 40
EMP_OT_PAY_OFF      EQU 44
EMP_TOT_ALLOW_OFF   EQU 48
EMP_TAX_OFF         EQU 52
EMP_NETSAL_OFF      EQU 56
EMP_BONUS_OFF       EQU 60
EMP_FINALPAY_OFF    EQU 64

EMP_STRUCT_SIZE     EQU 68     ; 17 words * 4 bytes
EMP_BASE_ADDR       EQU 0x20000000


;--------------------------------------------------------
; initRecord
;   Initializes 5 employee records starting at 0x20000000
;--------------------------------------------------------
initRecord
        PUSH    {r4-r7, lr}

        LDR     r4, =EMP_BASE_ADDR    ; base address of first record

;========================================================
; Employee 1
;   ID      : 0x1001
;   Name    : "ALICE" (pointer)
;   Salary  : 50000
;   Grade   : A(1), Dept IT(1)  -> 0x00000101
;   BankAcc : 0x7501
;   AttPtr  : 0x20001000
;========================================================
        LDR     r0, =0x1001
        STR     r0, [r4, #EMP_ID_OFF]

        LDR     r0, =emp1_name
        STR     r0, [r4, #EMP_NAMEPTR_OFF]

        LDR     r0, =50000
        STR     r0, [r4, #EMP_SALARY_OFF]

        MOVS    r0, #1          ; grade A
        MOVS    r1, #1          ; dept IT
        LSLS    r1, r1, #8
        ORRS    r0, r0, r1
        STR     r0, [r4, #EMP_GRDDEPT_OFF]

        LDR     r0, =0x7501
        STR     r0, [r4, #EMP_BANKACC_OFF]

        LDR     r0, =0x20001000
        STR     r0, [r4, #EMP_ATTPTR_OFF]

        LDR     r0, =emp1_allow_tbl
        STR     r0, [r4, #EMP_ALLOWPTR_OFF]

        MOVS    r0, #0
        STR     r0, [r4, #EMP_PRESENT_OFF]
        STR     r0, [r4, #EMP_LEAVEDED_OFF]
        STR     r0, [r4, #EMP_FLAGS_OFF]
        STR     r0, [r4, #EMP_OT_H_OFF]
        STR     r0, [r4, #EMP_OT_PAY_OFF]
        STR     r0, [r4, #EMP_TOT_ALLOW_OFF]
        STR     r0, [r4, #EMP_TAX_OFF]
        STR     r0, [r4, #EMP_NETSAL_OFF]
        STR     r0, [r4, #EMP_BONUS_OFF]
        STR     r0, [r4, #EMP_FINALPAY_OFF]

;========================================================
; Employee 2
;   ID      : 0x1002
;   Name    : "BOB"
;   Salary  : 45000
;   Grade   : B(2), Dept HR(2) -> 0x00000202
;   BankAcc : 0x7502
;   AttPtr  : 0x20001100
;========================================================
        ADD     r4, r4, #EMP_STRUCT_SIZE

        LDR     r0, =0x1002
        STR     r0, [r4, #EMP_ID_OFF]

        LDR     r0, =emp2_name
        STR     r0, [r4, #EMP_NAMEPTR_OFF]

        LDR     r0, =45000
        STR     r0, [r4, #EMP_SALARY_OFF]

        MOVS    r0, #2          ; grade B
        MOVS    r1, #2          ; dept HR
        LSLS    r1, r1, #8
        ORRS    r0, r0, r1
        STR     r0, [r4, #EMP_GRDDEPT_OFF]

        LDR     r0, =0x7502
        STR     r0, [r4, #EMP_BANKACC_OFF]

        LDR     r0, =0x20001100
        STR     r0, [r4, #EMP_ATTPTR_OFF]

        LDR     r0, =emp2_allow_tbl
        STR     r0, [r4, #EMP_ALLOWPTR_OFF]

        MOVS    r0, #0
        STR     r0, [r4, #EMP_PRESENT_OFF]
        STR     r0, [r4, #EMP_LEAVEDED_OFF]
        STR     r0, [r4, #EMP_FLAGS_OFF]
        STR     r0, [r4, #EMP_OT_H_OFF]
        STR     r0, [r4, #EMP_OT_PAY_OFF]
        STR     r0, [r4, #EMP_TOT_ALLOW_OFF]
        STR     r0, [r4, #EMP_TAX_OFF]
        STR     r0, [r4, #EMP_NETSAL_OFF]
        STR     r0, [r4, #EMP_BONUS_OFF]
        STR     r0, [r4, #EMP_FINALPAY_OFF]

;========================================================
; Employee 3
;   ID      : 0x1003
;   Name    : "CAROL"
;   Salary  : 60000
;   Grade   : C(3), Dept Admin(3) -> 0x00000303
;   BankAcc : 0x7503
;   AttPtr  : 0x20001200
;========================================================
        ADD     r4, r4, #EMP_STRUCT_SIZE

        LDR     r0, =0x1003
        STR     r0, [r4, #EMP_ID_OFF]

        LDR     r0, =emp3_name
        STR     r0, [r4, #EMP_NAMEPTR_OFF]

        LDR     r0, =60000
        STR     r0, [r4, #EMP_SALARY_OFF]

        MOVS    r0, #3          ; grade C
        MOVS    r1, #3          ; dept Admin
        LSLS    r1, r1, #8
        ORRS    r0, r0, r1
        STR     r0, [r4, #EMP_GRDDEPT_OFF]

        LDR     r0, =0x7503
        STR     r0, [r4, #EMP_BANKACC_OFF]

        LDR     r0, =0x20001200
        STR     r0, [r4, #EMP_ATTPTR_OFF]

        LDR     r0, =emp3_allow_tbl
        STR     r0, [r4, #EMP_ALLOWPTR_OFF]

        MOVS    r0, #0
        STR     r0, [r4, #EMP_PRESENT_OFF]
        STR     r0, [r4, #EMP_LEAVEDED_OFF]
        STR     r0, [r4, #EMP_FLAGS_OFF]
        STR     r0, [r4, #EMP_OT_H_OFF]
        STR     r0, [r4, #EMP_OT_PAY_OFF]
        STR     r0, [r4, #EMP_TOT_ALLOW_OFF]
        STR     r0, [r4, #EMP_TAX_OFF]
        STR     r0, [r4, #EMP_NETSAL_OFF]
        STR     r0, [r4, #EMP_BONUS_OFF]
        STR     r0, [r4, #EMP_FINALPAY_OFF]

;========================================================
; Employee 4
;   ID      : 0x1004
;   Name    : "DAVE"
;   Salary  : 52000
;   Grade   : A(1), Dept Admin(3) -> 0x00000301
;   BankAcc : 0x7504
;   AttPtr  : 0x20001300
;========================================================
        ADD     r4, r4, #EMP_STRUCT_SIZE

        LDR     r0, =0x1004
        STR     r0, [r4, #EMP_ID_OFF]

        LDR     r0, =emp4_name
        STR     r0, [r4, #EMP_NAMEPTR_OFF]

        LDR     r0, =52000
        STR     r0, [r4, #EMP_SALARY_OFF]

        MOVS    r0, #1          ; grade A
        MOVS    r1, #3          ; dept Admin
        LSLS    r1, r1, #8
        ORRS    r0, r0, r1
        STR     r0, [r4, #EMP_GRDDEPT_OFF]

        LDR     r0, =0x7504
        STR     r0, [r4, #EMP_BANKACC_OFF]

        LDR     r0, =0x20001300
        STR     r0, [r4, #EMP_ATTPTR_OFF]

        LDR     r0, =emp4_allow_tbl
        STR     r0, [r4, #EMP_ALLOWPTR_OFF]

        MOVS    r0, #0
        STR     r0, [r4, #EMP_PRESENT_OFF]
        STR     r0, [r4, #EMP_LEAVEDED_OFF]
        STR     r0, [r4, #EMP_FLAGS_OFF]
        STR     r0, [r4, #EMP_OT_H_OFF]
        STR     r0, [r4, #EMP_OT_PAY_OFF]
        STR     r0, [r4, #EMP_TOT_ALLOW_OFF]
        STR     r0, [r4, #EMP_TAX_OFF]
        STR     r0, [r4, #EMP_NETSAL_OFF]
        STR     r0, [r4, #EMP_BONUS_OFF]
        STR     r0, [r4, #EMP_FINALPAY_OFF]

;========================================================
; Employee 5
;   ID      : 0x1005
;   Name    : "ERIN"
;   Salary  : 38000
;   Grade   : B(2), Dept IT(1) -> 0x00000102
;   BankAcc : 0x7505
;   AttPtr  : 0x20001400
;========================================================
        ADD     r4, r4, #EMP_STRUCT_SIZE

        LDR     r0, =0x1005
        STR     r0, [r4, #EMP_ID_OFF]

        LDR     r0, =emp5_name
        STR     r0, [r4, #EMP_NAMEPTR_OFF]

        LDR     r0, =38000
        STR     r0, [r4, #EMP_SALARY_OFF]

        MOVS    r0, #2          ; grade B
        MOVS    r1, #1          ; dept IT
        LSLS    r1, r1, #8
        ORRS    r0, r0, r1
        STR     r0, [r4, #EMP_GRDDEPT_OFF]

        LDR     r0, =0x7505
        STR     r0, [r4, #EMP_BANKACC_OFF]

        LDR     r0, =0x20001400
        STR     r0, [r4, #EMP_ATTPTR_OFF]

        LDR     r0, =emp5_allow_tbl
        STR     r0, [r4, #EMP_ALLOWPTR_OFF]

        MOVS    r0, #0
        STR     r0, [r4, #EMP_PRESENT_OFF]
        STR     r0, [r4, #EMP_LEAVEDED_OFF]
        STR     r0, [r4, #EMP_FLAGS_OFF]
        STR     r0, [r4, #EMP_OT_H_OFF]
        STR     r0, [r4, #EMP_OT_PAY_OFF]
        STR     r0, [r4, #EMP_TOT_ALLOW_OFF]
        STR     r0, [r4, #EMP_TAX_OFF]
        STR     r0, [r4, #EMP_NETSAL_OFF]
        STR     r0, [r4, #EMP_BONUS_OFF]
        STR     r0, [r4, #EMP_FINALPAY_OFF]

        POP     {r4-r7, pc}

        END
