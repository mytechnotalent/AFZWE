;
; FILE: digits.asm
;
; DESCRIPTION:
; Turns text into a number by hand.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Input:
  db        "507 keys", 0                                       ; pretend that somebody typed this
Text:
  db        "%d", 10, 0                                         ; line for the number

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Turns digits into a number.
;
; @details It stops at the first letter that is no digit.
;
; @param   rcx  address of the text
; @retval  eax  the number
;
To_Number:
.To_Number_Start:
  xor       eax, eax                                            ; begin with 0
.To_Number_Next:
  movzx     r10d, byte [rcx]                                    ; load one letter
  sub       r10d, '0'                                           ; turn it into a digit
  cmp       r10d, 9                                             ; is it a digit?
  ja        .To_Number_Done                                     ; no, stop
  imul      eax, eax, 10                                        ; move all digits to the left
  add       eax, r10d                                           ; add the new one
  inc       rcx                                                 ; go to the next letter
  jmp       .To_Number_Next                                     ; go on
.To_Number_Done:
  ret                                                           ; return to caller

;
; @brief   Shows the number at the start of a text.
;
; @details One more proves that it is a real number now.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [Input]                                        ; load address of the text
  call      To_Number                                           ; turn it into a number
  inc       eax                                                 ; one more
.main_Show:
  mov       edx, eax                                            ; load the number
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
