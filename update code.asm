.MODEL SMALL
.STACK 100H

.DATA
; ================= USER ACCOUNTS =================
ids     DB '2512175','2512176','2512151','2512214'
pins    DB '2175','2176','2151','2214'

names   DW OFFSET n1, OFFSET n2, OFFSET n3, OFFSET n4

n1 DB 'Puneet kumar','$'
n2 DB 'Raheel Jamal','$'
n3 DB 'Ashweent kumar','$'
n4 DB 'Kartik Maheshwari','$'

; ================= ATM DATA =================
balances   DW 4 DUP (30000)
atmCash    DW 20000
lastType   DB 4 DUP(0)
lastAmount DW 4 DUP(0)

; Total deposits and withdrawals for each account (32-bit)
totalWithdrawn DW 8 DUP(0)
totalDeposited DW 8 DUP(0)

userIndex  DW 0                
attempts   DB 3
tempBalance DW 0
tempHigh DW 0          ; High word while printing a 32-bit total
tempLow  DW 0          ; Low word while printing a 32-bit total
pinBuffer DB 4 DUP(0)

idInput     DB 8,0,9 DUP(0)
choiceInput DB 2,0,3 DUP(0)
numInput    DB 6,0,7 DUP(0)

; ================= MESSAGES =================
newline DB 13,10,'$'
msgID DB 13,10,'Enter Account ID: $'
msgPIN DB 13,10,'Enter 4 Digit PIN: $'
msgWelcome DB 13,10,'Welcome $'
msgWrong DB 13,10,'Invalid ID or PIN!$'
msgLocked DB 13,10,'Account Locked due to security concern!$'
msgInvalid DB 13,10,'Invalid Input! Try Again.$'

menu DB 13,10,13,10
     DB '================================',13,10
     DB '         ATM BANKING SYSTEM',13,10
     DB '================================',13,10
     DB '1. Check Balance',13,10
     DB '2. Withdraw Money',13,10
     DB '3. Deposit Money',13,10
     DB '4. Mini Statement',13,10
     DB '5. Exit',13,10
     DB '================================',13,10
     DB 'Select Option: $'

msghello DB 13,10,'Your Current Balance: Rs. $'
msgAmount DB 13,10,'Enter Amount: Rs. $'
msgSuccess DB 13,10,'Transaction Successful!$'
msgBalanceLow DB 13,10,'Insufficient Account Balance!$'
msgAtmLow DB 13,10,'ATM has insufficient cash for this amount. Choose a smaller amount.$'
msgAtmEmpty DB 13,10,13,10,'ATM CASH IS FINISHED! Please visit another ATM.$'
msgOverflow DB 13,10,'Amount Limit Exceeded!$'
msgAskSlip DB 13,10,'Do you want Transaction Slip? (Y/N): $'

withdrawMenu DB 13,10,13,10
             DB '========== WITHDRAWAL ==========',13,10
             DB '           FAST CASH',13,10
             DB '1. Rs. 500',13,10
             DB '2. Rs. 1000',13,10
             DB '3. Rs. 2000',13,10
             DB '4. Rs. 3000',13,10
             DB '5. Rs. 5000',13,10
             DB '6. Rs. 10000',13,10
             DB '7. Custom Amount',13,10
             DB '8. Back',13,10
             DB 'Select Amount: $'

msgStatement DB 13,10,13,10,'====== MINI STATEMENT ======','$'
msgDeposit DB 13,10,'Last Transaction: DEPOSIT','$'
msgWithdraw DB 13,10,'Last Transaction: WITHDRAWAL','$'
msgNone DB 13,10,'No Transaction Found!$'
msgLastAmount DB 13,10,'Last Transaction Amount: Rs. $'
msgTotalDeposit DB 13,10,'Total Deposited: Rs. $'
msgTotalWithdraw DB 13,10,'Total Withdrawn: Rs. $'
msgCurrentBalance DB 13,10,'Current Account Balance: Rs. $'
msgLine DB 13,10,'================================$'
msgPressKey DB 13,10,'Press any key to continue...$'

msgReceipt DB 13,10,13,10
           DB '================================',13,10
           DB '        ATM TRANSACTION SLIP',13,10
           DB '================================',13,10,'$'
msgCustomer DB 'Customer: $'
msgTransaction DB 13,10,'Transaction: $'
msgReceiptWithdraw DB 'WITHDRAWAL$'
msgReceiptDeposit DB 'DEPOSIT$'
msgReceiptAmount DB 13,10,'Amount: Rs. $'
msgRemaining DB 13,10,'Remaining Balance: Rs. $'
msgThanks DB 13,10,'Thank You For Banking With Us!$'
msgExit DB 13,10,13,10,'Thank You For Using ATM Banking System!',13,10
        DB 'Goodbye!$'

.CODE

MAIN PROC
    MOV AX,@DATA
    MOV DS,AX

    MOV attempts,3

; ================= LOGIN =================
login:
    LEA DX,msgID
    CALL printString

    LEA DX,idInput
    MOV AH,0AH
    INT 21H

    CMP BYTE PTR [idInput+1],7
    JNE wrongLogin

    MOV userIndex,0

findUser:
    CMP userIndex,4
    JAE wrongLogin

    MOV AX,userIndex
    MOV BX,7
    MUL BX
    MOV DI,AX
    XOR SI,SI

checkID:
    MOV AL,idInput[SI+2]
    MOV BX,DI
    ADD BX,SI
    CMP AL,ids[BX]
    JNE nextUser
    INC SI
    CMP SI,7
    JNE checkID
    JMP idFound

nextUser:
    INC userIndex
    JMP findUser

; ================= PIN WITH BACKSPACE =================
idFound:
    LEA DX,msgPIN
    CALL printString

    XOR SI,SI

readPIN:
    MOV AH,08H
    INT 21H

    CMP AL,13
    JE pinFinished

    CMP AL,8
    JE pinBackspace

    CMP AL,'0'
    JB readPIN
    CMP AL,'9'
    JA readPIN

    CMP SI,4
    JAE readPIN

    MOV pinBuffer[SI],AL
    MOV DL,'*'
    MOV AH,02H
    INT 21H
    INC SI
    JMP readPIN

pinBackspace:
    CMP SI,0
    JE readPIN
    DEC SI
    MOV DL,8
    MOV AH,02H
    INT 21H
    MOV DL,' '
    INT 21H
    MOV DL,8
    INT 21H
    JMP readPIN

pinFinished:
    LEA DX,newline
    CALL printString

    CMP SI,4
    JNE wrongLogin

    MOV AX,userIndex
    MOV BX,4
    MUL BX
    MOV DI,AX
    XOR SI,SI

comparePIN:
    MOV AL,pinBuffer[SI]
    MOV BX,DI
    ADD BX,SI
    CMP AL,pins[BX]
    JNE wrongLogin
    INC SI
    CMP SI,4
    JNE comparePIN

    LEA DX,msgWelcome
    CALL printString
    MOV BX,userIndex
    SHL BX,1
    MOV DX,names[BX]
    CALL printString
    JMP mainMenu

wrongLogin:
    LEA DX,msgWrong
    CALL printString
    DEC attempts
    JZ accountLocked
    LEA DX,msgInvalid
    CALL printString
    JMP login

accountLocked:
    LEA DX,msgLocked
    CALL printString
    JMP exitProgram

; ================= MAIN MENU =================
mainMenu:
    LEA DX,menu
    CALL printString

    LEA DX,choiceInput
    MOV AH,0AH
    INT 21H

    CMP BYTE PTR [choiceInput+1],1
    JNE invalidChoice

    MOV AL,choiceInput[2]
    CMP AL,'1'
    JE checkBalance
    CMP AL,'2'
    JE withdraw
    CMP AL,'3'
    JE deposit
    CMP AL,'4'
    JE showMiniStatement
    CMP AL,'5'
    JE exitProgram

invalidChoice:
    LEA DX,msgInvalid
    CALL printString
    JMP mainMenu

; ================= CHECK BALANCE =================
checkBalance:
    LEA DX,msghello
    CALL printString
    CALL getBalance
    CALL printNumber
    JMP mainMenu

; ================= WITHDRAWAL / FAST CASH =================
withdraw:
    CMP atmCash,0
    JE atmEmpty

    LEA DX,withdrawMenu
    CALL printString

    LEA DX,choiceInput
    MOV AH,0AH
    INT 21H

    CMP BYTE PTR [choiceInput+1],1
    JNE withdrawInvalid

    MOV AL,choiceInput[2]
    CMP AL,'1'
    JE fast500
    CMP AL,'2'
    JE fast1000
    CMP AL,'3'
    JE fast2000
    CMP AL,'4'
    JE fast3000
    CMP AL,'5'
    JE fast5000
    CMP AL,'6'
    JE fast10000
    CMP AL,'7'
    JE customAmount
    CMP AL,'8'
    JE mainMenu
    JMP withdrawInvalid

fast500:
    MOV AX,500
    JMP processWithdrawal
fast1000:
    MOV AX,1000
    JMP processWithdrawal
fast2000:
    MOV AX,2000
    JMP processWithdrawal
fast3000:
    MOV AX,3000
    JMP processWithdrawal
fast5000:
    MOV AX,5000
    JMP processWithdrawal
fast10000:
    MOV AX,10000
    JMP processWithdrawal

customAmount:
    CALL enterAmount
    JC mainMenu

processWithdrawal:
    MOV BX,AX
    CALL getBalance
    CMP BX,AX
    JA balanceInsufficient

    CMP BX,atmCash
    JA atmInsufficient

    SUB AX,BX
    CALL setBalance
    SUB atmCash,BX

    ; Save the latest withdrawal
    MOV SI,userIndex
    SHL SI,1
    MOV lastAmount[SI],BX
    MOV SI,userIndex
    MOV lastType[SI],1

    ; Add this withdrawal to the account's 32-bit total
    MOV SI,userIndex
    SHL SI,1
    SHL SI,1
    ADD WORD PTR totalWithdrawn[SI],BX
    ADC WORD PTR totalWithdrawn[SI+2],0


    LEA DX,msgSuccess
    CALL printString
    CALL askSlip
    JMP mainMenu

withdrawInvalid:
    LEA DX,msgInvalid
    CALL printString
    JMP withdraw

balanceInsufficient:
    LEA DX,msgBalanceLow
    CALL printString
    JMP mainMenu

atmInsufficient:
    LEA DX,msgAtmLow
    CALL printString
    JMP mainMenu

atmEmpty:
    LEA DX,msgAtmEmpty
    CALL printString
    JMP mainMenu

; ================= DEPOSIT =================
deposit:
    CALL enterAmount
    JC mainMenu

    MOV BX,AX
    CALL getBalance
    ADD AX,BX
    JC overflowError
    MOV tempBalance,AX

    MOV AX,atmCash
    ADD AX,BX
    JC overflowError

    MOV AX,tempBalance
    CALL setBalance

    MOV AX,atmCash
    ADD AX,BX
    MOV atmCash,AX

    ; Save the latest deposit
    MOV SI,userIndex
    SHL SI,1
    MOV lastAmount[SI],BX
    MOV SI,userIndex
    MOV lastType[SI],2

    ; Add this deposit to the account's 32-bit total
    MOV SI,userIndex
    SHL SI,1
    SHL SI,1
    ADD WORD PTR totalDeposited[SI],BX
    ADC WORD PTR totalDeposited[SI+2],0


    LEA DX,msgSuccess
    CALL printString
    CALL askSlip
    JMP mainMenu

overflowError:
    LEA DX,msgOverflow
    CALL printString
    JMP mainMenu

; ================= MINI STATEMENT =================
showMiniStatement:
    CALL miniStatement
    JMP mainMenu

; ================= EXIT =================
exitProgram:
    LEA DX,msgExit
    CALL printString
    MOV AH,4CH
    INT 21H

MAIN ENDP

; ================= ENTER CUSTOM AMOUNT =================
enterAmount PROC
    LEA DX,msgAmount
    CALL printString

    LEA DX,numInput
    MOV AH,0AH
    INT 21H

    MOV CL,numInput[1]
    XOR CH,CH
    CMP CL,0
    JE amountBad
    CMP CL,5
    JA amountBad

    XOR AX,AX
    XOR SI,SI

parseNumber:
    XOR BX,BX
    MOV BL,numInput[SI+2]
    CMP BL,'0'
    JB amountBad
    CMP BL,'9'
    JA amountBad
    SUB BL,'0'

    MOV DX,10
    MUL DX
    OR DX,DX
    JNZ amountBad
    ADD AX,BX
    JC amountBad

    INC SI
    DEC CL
    JNZ parseNumber

    CMP AX,0
    JE amountBad
    CLC
    RET

amountBad:
    LEA DX,msgInvalid
    CALL printString
    STC
    RET
enterAmount ENDP

; ================= ASK FOR SLIP =================
askSlip PROC
askAgain:
    LEA DX,msgAskSlip
    CALL printString
    LEA DX,choiceInput
    MOV AH,0AH
    INT 21H

    CMP BYTE PTR [choiceInput+1],1
    JNE askAgain

    MOV AL,choiceInput[2]
    CMP AL,'Y'
    JE printSlip
    CMP AL,'y'
    JE printSlip
    CMP AL,'N'
    JE slipDone
    CMP AL,'n'
    JE slipDone

    LEA DX,msgInvalid
    CALL printString
    JMP askAgain

printSlip:
    CALL transactionSlip
slipDone:
    RET
askSlip ENDP

; ================= TRANSACTION RECEIPT =================
transactionSlip PROC
    LEA DX,msgReceipt
    CALL printString

    LEA DX,msgCustomer
    CALL printString
    MOV BX,userIndex
    SHL BX,1
    MOV DX,names[BX]
    CALL printString

    LEA DX,msgTransaction
    CALL printString
    MOV SI,userIndex
    CMP lastType[SI],1
    JE receiptIsWithdraw
    LEA DX,msgReceiptDeposit
    JMP receiptTypeReady

receiptIsWithdraw:
    LEA DX,msgReceiptWithdraw

receiptTypeReady:
    CALL printString

    LEA DX,msgReceiptAmount
    CALL printString
    MOV SI,userIndex
    SHL SI,1
    MOV AX,lastAmount[SI]
    CALL printNumber

    LEA DX,msgRemaining
    CALL printString
    CALL getBalance
    CALL printNumber

    LEA DX,newline
    CALL printString
    LEA DX,msgThanks
    CALL printString
    LEA DX,newline
    CALL printString
    RET
transactionSlip ENDP

; ================= MINI STATEMENT =================
miniStatement PROC
    ; Clear the screen
    MOV AX,0003H
    INT 10H

    ; Display the mini statement heading
    LEA DX,msgStatement
    CALL printString

    ; Check which transaction was performed most recently
    MOV SI,userIndex
    CMP lastType[SI],0
    JE noStatement
    CMP lastType[SI],1
    JE showWithdraw

    ; Last transaction was a deposit
    LEA DX,msgDeposit
    JMP showLastAmount

showWithdraw:
    ; Last transaction was a withdrawal
    LEA DX,msgWithdraw

showLastAmount:
    CALL printString

    ; Display the amount of the latest transaction
    LEA DX,msgLastAmount
    CALL printString
    MOV SI,userIndex
    SHL SI,1
    MOV AX,lastAmount[SI]
    CALL printNumber
    JMP showTotals

noStatement:
    ; No deposit or withdrawal has been made yet
    LEA DX,msgNone
    CALL printString

showTotals:
    ; Display total deposits for the logged-in account
    LEA DX,msgTotalDeposit
    CALL printString
    MOV SI,userIndex
    SHL SI,1
    SHL SI,1
    ADD SI,OFFSET totalDeposited
    CALL printDword

    ; Display total withdrawals for the logged-in account
    LEA DX,msgTotalWithdraw
    CALL printString
    MOV SI,userIndex
    SHL SI,1
    SHL SI,1
    ADD SI,OFFSET totalWithdrawn
    ; printDword expects SI to point to the value
    CALL printDword

    ; Display the current account balance
    LEA DX,msgCurrentBalance
    CALL printString
    CALL getBalance
    CALL printNumber

    LEA DX,msgLine
    CALL printString

    ; Wait for a key before returning to the menu
    LEA DX,msgPressKey
    CALL printString
    MOV AH,07H
    INT 21H
    RET
miniStatement ENDP

; ================= GET / SET BALANCE =================
getBalance PROC
    MOV SI,userIndex
    SHL SI,1
    MOV AX,balances[SI]
    RET
getBalance ENDP

setBalance PROC
    MOV SI,userIndex
    SHL SI,1
    MOV balances[SI],AX
    RET
setBalance ENDP

; ================= PRINT NUMBER =================
printNumber PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX

    CMP AX,0
    JNE convertNumber
    MOV DL,'0'
    MOV AH,02H
    INT 21H
    JMP printDone

convertNumber:
    MOV BX,10
    XOR CX,CX
divideLoop:
    XOR DX,DX
    DIV BX
    PUSH DX
    INC CX
    CMP AX,0
    JNE divideLoop

displayNumber:
    POP DX
    ADD DL,'0'
    MOV AH,02H
    INT 21H
    LOOP displayNumber

printDone:
    POP DX
    POP CX
    POP BX
    POP AX
    RET
printNumber ENDP

; ================= PRINT 32-BIT NUMBER =================
; SI must contain the address of a 32-bit value (low word first).
printDword PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI

    ; Copy the 32-bit value into temporary high/low words
    MOV AX,[SI+2]
    MOV tempHigh,AX
    MOV AX,[SI]
    MOV tempLow,AX

    MOV BX,10
    XOR CX,CX

    ; Print zero separately
    MOV AX,tempHigh
    OR AX,tempLow
    JNZ convertDword
    MOV DL,'0'
    MOV AH,02H
    INT 21H
    JMP dwordDone

convertDword:
    ; Divide the high word, then the low word with its remainder
    MOV AX,tempHigh
    XOR DX,DX
    DIV BX
    MOV tempHigh,AX

    MOV AX,tempLow
    DIV BX
    MOV tempLow,AX

    ; Save each remainder as one decimal digit
    PUSH DX
    INC CX

    MOV AX,tempHigh
    OR AX,tempLow
    JNZ convertDword

displayDword:
    ; Digits were pushed backwards, so pop to print normally
    POP DX
    ADD DL,'0'
    MOV AH,02H
    INT 21H
    LOOP displayDword

dwordDone:
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
printDword ENDP

; ================= PRINT STRING =================
printString PROC
    MOV AH,09H
    INT 21H
    RET                             
printString ENDP

END MAIN