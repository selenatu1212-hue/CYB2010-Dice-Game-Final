;Project Name: Dice Game - Final Exam
;Project Name: Dice Game
;Author: Selena Tu

; I reused some of my old code from the original dice game assignment 
; I will add a comment when a line is an old idea/code from the old dice assignement
; The "^^" means that I am including the lines above in the comment


INCLUDE IRVINE32.INC            
INCLUDE Selena.inc          

STARTING_MONEY = 100            ; User starts with 100 dollars 

.data
; include dice variable 
die1        DWORD 0        
die2        DWORD 0            
total       DWORD 0             ; (Same from last assignment ^^)
bet         DWORD 0             ; The set amount a player bets 
inputBuf    BYTE 32 DUP(0)      ; To hold the menu choices the player makes 

; display text when rolling dice 
die1Msg     BYTE 9,"Die #1: ",0     
die2Msg     BYTE 9,"Die #2: ",0     
totalMsg    BYTE 9,"TOTAL: ",0      ; (Same from old assignment ^^)
rollHdrMsg  BYTE 0Dh,0Ah,"Rolling...",0Dh,0Ah,0   ; New message - adds "Rolling..." to display text

; Display result message 
winMsg      BYTE "Winner!! New Total: $",0           
loseMsg     BYTE "Sorry, you lose!! New Total: $",0  ; (Technically old from previous assignment, though wording is changed to fit requirements in document ^^)
pushMsg     BYTE "PUSH!! New Total: $",0             ; The "any other total option"
brokeMsg    BYTE "You're Broke!",0Dh,0Ah,0           ; Message if you go broke after losing final bet 

; Menu options and promts 
mainMenuMsg BYTE 0Dh,0Ah,"===== DICE GAME =====",0Dh,0Ah        ; Options - Create, Load, and Quit game
            BYTE "1. Create a New Game",0Dh,0Ah
            BYTE "2. Load a Saved Game",0Dh,0Ah
            BYTE "3. Quit",0Dh,0Ah
            BYTE "Choice: ",0
gameMenuMsg BYTE "--- Game Menu ---",0Dh,0Ah                    ; Options - Roll dice, or save game 
            BYTE "1. Roll Dice",0Dh,0Ah
            BYTE "2. Save Game",0Dh,0Ah
            BYTE "Choice: ",0
invalidMsg  BYTE "Invalid choice, try again.",0Dh,0Ah,0         ; If player gives option not available 
askNameMsg  BYTE "Player name: ",0                              ; Ask for player's name 
welcomeMsg  BYTE "Welcome, ",0                                  
balanceMsg  BYTE 0Dh,0Ah,"Balance: $",0                         ; Show how much money they have 
betMsg      BYTE "Bet amount ($1 up to your balance): ",0       ; **** Custom bet amount! (Bonus points) 
byeMsg      BYTE "Thanks for playing!",0Dh,0Ah,0

; Pop-up window messages
popSaved    BYTE "Game saved! Returning to the main menu.",0
popSaveFail BYTE "Could not save the game file.",0
popBadName  BYTE "Please enter a player name.",0
popBadBet   BYTE "Invalid bet. Enter a whole number from $1 up to your balance.",0
popNoSave   BYTE "No saved game was found for that player.",0
popBroke    BYTE "You're Broke!",0

.code

; AskPlayerName - asks for a name and builds the file name
; Returns: EAX = 1 if OK, 0 if no name was typed

AskPlayerName PROC
    mov edx, OFFSET askNameMsg
    call PrintString            ; API version of WriteString (which was used in the old assignment)
    mov edx, OFFSET playerName
    mov ecx, 31
    call ReadString             ; Irvine: EAX = characters typed
    cmp eax, 0
    jne gotName
    mov edx, OFFSET popBadName
    mov ebx, ICON_WARN
    call ShowMessage            ; Pop-up window (bonus points!)
    mov eax, 0
    ret
gotName:
    call MakeFileName           ; PlayerName + ".txt"
    mov eax, 1
    ret
AskPlayerName ENDP

; AskBet - asks how much to bet (bonus points!)

AskBet PROC
betAgain:
    mov edx, OFFSET betMsg
    call PrintString
    call ReadInt                ; Irvine: EAX = number, overflow flag set if invalid
    jo badBet
    cmp eax, 1
    jl badBet                   ; Any bet that is less than $1
    cmp eax, money
    jg badBet                   ; Anything that is more than they have
    mov bet, eax
    ret
badBet:
    mov edx, OFFSET popBadBet
    mov ebx, ICON_WARN
    call ShowMessage
    jmp betAgain
AskBet ENDP

; RollDice - bet, roll 2 dice, apply the winning rules
; (The dice logic follows the same one from old assignment, but the rules follow the new request)

RollDice PROC
    call AskBet                 ; Gets the bet

    mov edx, OFFSET rollHdrMsg  
    call PrintString

    ; Roll dice 1
    mov eax, 6                 
    call RandomRange           
    inc eax                    
    mov die1, eax               ; (Same from last assignment ^^)

    ; Roll dice 2
    mov eax, 6                  
    call RandomRange           
    inc eax                     
    mov die2, eax               ; (Same from last assignment^^)

    ; Get the total 
    add eax, die1               
    mov total, eax              ; (Same from last assignment^^)

    ; Display everything
    mov edx, OFFSET die1Msg     ; Same display idea, but it now uses my PrintString
    call PrintString
    mov eax, die1
    call WriteDec               

    mov edx, OFFSET die2Msg    
    call PrintString
    mov eax, die2
    call WriteDec              

    mov edx, OFFSET totalMsg    
    call PrintString
    mov eax, total
    call WriteDec            
    call Crlf                   ; (Same from last assignment^^)

    ; Compare the total - has the same cmp / je pattern as the old assignment
    mov eax, total
    cmp eax, 7                  ; Same pattern, but 7 = win
    je playerWins
    cmp eax, 11                 ; Same pattern, but 11 = win 
    je playerWins
    cmp eax, 2                  
    je playerLoses
    cmp eax, 3                  
    je playerLoses
    cmp eax, 12                 ; 2, 3, and 12 now = lose 
    je playerLoses

    mov edx, OFFSET pushMsg     ; Anything else = Push
    call PrintString
    jmp showTotal

playerWins:
    mov eax, bet                ; If you win, add the bet amount
    add money, eax
    mov eax, lightCyan          
    call SetTextColor           ; (Same from last assignment^^)
    mov edx, OFFSET winMsg
    call PrintString
    jmp showTotal

playerLoses:
    mov eax, bet                ; If you lose, subtract the bet amount 
    sub money, eax
    mov eax, yellow             
    call SetTextColor           ; (Same from last assignment^^)
    mov edx, OFFSET loseMsg
    call PrintString

showTotal:
    mov eax, money              ; Print the new total 
    call WriteDec               
    call Crlf                   
    mov eax, white              ; Puts colors back to white 
    call SetTextColor
    ret
RollDice ENDP


; GameMenu - Roll Dice / Save Game
; Returns to the main menu after saving or going broke

GameMenu PROC
menuAgain:
    mov edx, OFFSET balanceMsg
    call PrintString
    mov eax, money
    call WriteDec
    call Crlf
    mov edx, OFFSET gameMenuMsg
    call PrintString
    mov edx, OFFSET inputBuf
    mov ecx, 31
    call ReadString
    cmp eax, 1
    jne badChoice
    mov al, inputBuf
    cmp al, '1'
    je doRoll
    cmp al, '2'
    je doSave
badChoice:
    mov edx, OFFSET invalidMsg
    call PrintString
    jmp menuAgain

doRoll:
    call RollDice
    cmp money, 0                ; Same idea as last game (compare value then branch off)
    ja menuAgain                ; If you still have money -> back to the game menu
    mov edx, OFFSET brokeMsg
    call PrintString
    mov edx, OFFSET popBroke
    mov ebx, ICON_INFO
    call ShowMessage            
    ret                         ; If you go broke -> return to the main menu 

doSave:
    call SaveToFile             ; Writes the money to playername.txt (API)
    cmp eax, 1
    jne saveFailed
    mov edx, OFFSET popSaved
    mov ebx, ICON_INFO
    call ShowMessage
    ret                         ; After save -> return to main menu 
saveFailed:
    mov edx, OFFSET popSaveFail
    mov ebx, ICON_ERROR
    call ShowMessage
    jmp menuAgain
GameMenu ENDP

; NewGame - get name, add $100, go to the game menu

NewGame PROC
    call AskPlayerName
    cmp eax, 1
    jne newDone
    mov money, STARTING_MONEY
    mov edx, OFFSET welcomeMsg
    call PrintString
    mov edx, OFFSET playerName
    call PrintString
    call Crlf
    call GameMenu
newDone:
    ret
NewGame ENDP

; LoadSavedGame - ask the name, load playername.txt, start

LoadSavedGame PROC
    call AskPlayerName
    cmp eax, 1
    jne loadDone
    call LoadFromFile           ; Reads how much money they have from the file 
    cmp eax, 1
    jne noSaveFound
    mov edx, OFFSET welcomeMsg
    call PrintString
    mov edx, OFFSET playerName
    call PrintString
    call Crlf
    call GameMenu
    ret
noSaveFound:
    mov edx, OFFSET popNoSave
    mov ebx, ICON_ERROR
    call ShowMessage
loadDone:
    ret
LoadSavedGame ENDP

main PROC
    call Randomize              ; (Like previous assignment - makes sure numbers won't be the same)

mainMenu:                       ; New format for menu loop (old game used rollLoop)
    mov edx, OFFSET mainMenuMsg
    call PrintString
    mov edx, OFFSET inputBuf
    mov ecx, 31
    call ReadString
    cmp eax, 1
    jne mainBad
    mov al, inputBuf
    cmp al, '1'
    je startNew
    cmp al, '2'
    je startLoad
    cmp al, '3'
    je quitGame
mainBad:
    mov edx, OFFSET invalidMsg
    call PrintString
    jmp mainMenu

startNew:
    call NewGame
    jmp mainMenu
startLoad:
    call LoadSavedGame
    jmp mainMenu
quitGame:
    mov edx, OFFSET byeMsg
    call PrintString
    call WaitMsg               
    INVOKE ExitProcess, 0       ; Same exit process
main ENDP
END main


