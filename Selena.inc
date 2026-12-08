; Selena.inc - include file for the Dice Game
; Author: Selena Tu
; The main program must INCLUDE Irvine32.inc BEFORE this file.

INCLUDELIB user32.lib

IFNDEF MessageBoxA
MessageBoxA PROTO, hWnd:DWORD, lpText:PTR BYTE, lpCaption:PTR BYTE, uType:DWORD
ENDIF

ICON_INFO  = 40h            ; Pop-up styles: OK button + an icon
ICON_WARN  = 30h
ICON_ERROR = 10h

.data
; Game data shared with the main program 
money         DWORD 0
playerName    BYTE 32 DUP(0)
fileName      BYTE 40 DUP(0)
extension     BYTE ".txt",0

; Buffers, handles and counters used by the API calls 
numBuf        BYTE 12 DUP(0)        ; Money translated to text to be put into the file 
readBuf       BYTE 12 DUP(0)        ; Text is read back from the file
numLen        DWORD 0
digitCount    DWORD 0
consoleHandle DWORD 0
fileHandle    DWORD 0
bytesWritten  DWORD 0
bytesRead     DWORD 0
strPtr        DWORD 0
textLength     DWORD 0
msgTitle      BYTE "Dice Game",0

.code


; PrintString - writes a string to the screen using the API
; Receives: EDX = offset of a zero-terminated string

PrintString PROC
    mov strPtr, edx                     ; Saves the address

    INVOKE Str_length, strPtr           ; EAX = number of characters
    mov textLength, eax

    INVOKE GetStdHandle, STD_OUTPUT_HANDLE
    mov consoleHandle, eax

    INVOKE WriteConsole,
        consoleHandle,                  ; The console output handle
        strPtr,                         ; String pointer
        textLength,                      ; String length
        ADDR bytesWritten,              ; The number of bytes written (not used)
        0
    ret
PrintString ENDP

; ShowMessage - pop-up window using the API
; Receives: EDX = offset of the message, EBX = icon style

ShowMessage PROC
    INVOKE MessageBoxA,
        0,                              ; No owner window
        edx,                            ; Message text
        ADDR msgTitle,                  ; Window title
        ebx                             ; OK button + icon
    ret
ShowMessage ENDP

; MakeFileName - fileName = playerName + ".txt"

MakeFileName PROC
    INVOKE Str_copy, ADDR playerName, ADDR fileName    ; Copies the name

    INVOKE Str_length, ADDR fileName                   ; Finds the end of it
    mov esi, OFFSET fileName
    add esi, eax                                       ; ESI = end of the name

    INVOKE Str_copy, ADDR extension, esi               ; Adds ".txt" there
    ret
MakeFileName ENDP


; MoneyToText - turns the number in 'money' into text in numBuf
; Returns: EAX = number of digits

MoneyToText PROC
    mov eax, money
    mov ebx, 10
    mov ecx, 0                  ; Counts the digits
nextDigit:
    mov edx, 0
    div ebx                     
    add edx, '0'                ; Turns the digit into an ASCII character
    push edx                   
    inc ecx
    cmp eax, 0
    jne nextDigit

    mov digitCount, ecx         ; Remembers how many
    mov esi, OFFSET numBuf
popDigits:
    pop edx                     ; The first digit comes out first
    mov [esi], dl
    inc esi
    loop popDigits
    mov BYTE PTR [esi], 0       ; The end of string

    mov eax, digitCount
    ret
MoneyToText ENDP


; SaveToFile - writes 'money' to the file named in fileName
; Returns: EAX = 1 if saved, 0 if it failed

SaveToFile PROC
    call MoneyToText
    mov numLen, eax

    INVOKE CreateFile,
        ADDR fileName,          ; Ptr to filename
        GENERIC_WRITE,          ; Write to the file
        DO_NOT_SHARE,           ; Share mode
        NULL,                   ; Ptr to security attributes
        CREATE_ALWAYS,          ; Overwrite an existing file
        FILE_ATTRIBUTE_NORMAL,  ; Normal file attribute
        0                      
    cmp eax, INVALID_HANDLE_VALUE
    je saveFailed
    mov fileHandle, eax

    INVOKE WriteFile,
        fileHandle,             ; Handle to output file
        ADDR numBuf,            ; Ptr to data to write
        numLen,                 ; Size of buffer
        ADDR bytesWritten,      ; Place to store bytes written
        0                      

    mov eax, fileHandle
    call CloseFile
    mov eax, 1
    ret
saveFailed:
    mov eax, 0
    ret
SaveToFile ENDP


; LoadFromFile - reads the file named in fileName into 'money'
; Returns: EAX = 1 if loaded, 0 if it failed

LoadFromFile PROC
    INVOKE CreateFile,
        ADDR fileName,          ; Ptr to filename
        GENERIC_READ,           ; Read from the file
        DO_NOT_SHARE,           ; Share mode
        NULL,                   ; Ptr to security attributes
        OPEN_EXISTING,          ; Open an existing file
        FILE_ATTRIBUTE_NORMAL,  ; Normal file attribute         (Same idea as SaveTiFile proc) 
        0                       
    cmp eax, INVALID_HANDLE_VALUE
    je loadFailed               ; No such file exists
    mov fileHandle, eax

    INVOKE ReadFile,
        fileHandle,             ; Handle
        ADDR readBuf,           ; Buffer to put data
        10,                     ; Size of buffer
        ADDR bytesRead,         ; Number of bytes read
        0                       

    mov eax, fileHandle
    call CloseFile

    mov edx, OFFSET readBuf     ; Irvine: turn the text back into a number
    mov ecx, bytesRead
    call ParseDecimal32         ; EAX = number
    jc loadFailed               ; Carry flag set = not a valid number
    cmp eax, 0
    je loadFailed
    mov money, eax
    mov eax, 1
    ret
loadFailed:
    mov eax, 0
    ret
LoadFromFile ENDP