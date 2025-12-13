        THUMB

;========================================================
; Module 6 : Tax Computation Using Slab System
; Slabs:
;   <= 30000       : 0%
;   30001–60000    : 5%
;   60001–120000   : 10%
;   > 120000       : 15%
;
; gross_salary = base_salary + total_allowance
; tax = gross_salary * rate / 100
;========================================================

        AREA    MODULE6_CODE, CODE, READONLY
        EXPORT  computeTax

;---------------- Employee layout -----------------------
EMP_BASE_ADDR       EQU 0x20000000
EMP_STRUCT_SIZE     EQU 68
EMP_COUNT           EQU 5

EMP_SALARY_OFF      EQU 8
EMP_TOT_ALLOW_OFF   EQU 48
EMP_TAX_OFF         EQU 52

computeTax
        PUSH    {r4-r9, lr}

        LDR     r4, =EMP_BASE_ADDR
        MOVS    r5, #EMP_COUNT

        ; Load slab thresholds once (fixes CMP immediate issue)
        LDR     r10, =30000
        LDR     r11, =60000
        LDR     r12, =120000

TaxLoop
        ; gross_salary = base + allowance
        LDR     r0, [r4, #EMP_SALARY_OFF]
        LDR     r1, [r4, #EMP_TOT_ALLOW_OFF]
        ADD     r6, r0, r1              ; r6 = gross

        ; Decide slab using CMP + BLE/BHI
        CMP     r6, r10
        BLE     Tax_Zero

        CMP     r6, r11
        BLE     Tax_5

        CMP     r6, r12
        BLE     Tax_10

        B       Tax_15

Tax_Zero
        MOVS    r7, #0
        B       Tax_Calc

Tax_5
        MOVS    r7, #5
        B       Tax_Calc

Tax_10
        MOVS    r7, #10
        B       Tax_Calc

Tax_15
        MOVS    r7, #15

Tax_Calc
        ; tax = gross * rate / 100
        MUL     r8, r6, r7
        MOVS    r9, #100
        UDIV    r8, r8, r9

        STR     r8, [r4, #EMP_TAX_OFF]

        ; next employee
        ADD     r4, r4, #EMP_STRUCT_SIZE
        SUBS    r5, r5, #1
        BNE     TaxLoop

        POP     {r4-r9, pc}
        END
