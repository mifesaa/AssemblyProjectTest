        THUMB

        AREA    MAIN_CODE, CODE, READONLY
        EXPORT  main
        IMPORT  initRecord
		IMPORT  processAttendance
		IMPORT 	calcLeave
		IMPORT 	calcOvertime
		IMPORT 	processAllowance
		IMPORT 	computeTax
		IMPORT 	netSalary
		IMPORT 	sortByNetSalary
		IMPORT 	deptSummary
		IMPORT 	computeBonus
		;IMPORT 	generatePayslips
		IMPORT 	Enable_ITM
		IMPORT 	PrintPaySlipAll

main
        BL      initRecord          ; fill all records
		BL 		processAttendance 	;
		BL 		calcLeave
		BL 		calcOvertime
		BL 		processAllowance
		BL 		computeTax
		BL 		netSalary
		BL 		sortByNetSalary
		BL 		deptSummary
		BL 		computeBonus
		;BL 		generatePayslips
		BL 		Enable_ITM
		BL 		PrintPaySlipAll
main_loop
        B       main_loop            ; stay here, inspect memory

        END
