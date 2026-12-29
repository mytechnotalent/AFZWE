;
; FILE: direct.asm
;
; DESCRIPTION:
; Writes text without any library.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern GetStdHandle                                             ; gives the number of the screen
extern WriteFile                                                ; writes bytes

global main                                                     ; let the linker see main

SCREEN                        equ -11                           ; name of the screen

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "Straight to the system.", 10                       ; no 0 at the end
Text_End:

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Asks Windows itself to write.
;
; @details The system wants to know how many bytes there are.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 56                                             ; 32 bytes, place 5, a number, 8
.main_Write:
  mov       ecx, SCREEN                                         ; load the name of the screen
  call      GetStdHandle                                        ; get its number
  mov       rcx, rax                                            ; place 1: where to
  lea       rdx, [Text]                                         ; place 2: address of the text
  mov       r8d, Text_End-Text                                  ; place 3: how many bytes
  lea       r9, [rsp+40]                                        ; place 4: how many were written
  mov       qword [rsp+32], 0                                   ; place 5: nothing special
  call      WriteFile                                           ; write them
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to Windows
