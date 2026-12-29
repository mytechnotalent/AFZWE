;
; FILE: lines.asm
;
; DESCRIPTION:
; Solution: writes two lines.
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
Text:
  db        "My first line", 10                                 ; first line and a new line
  db        "My second line", 10, 0                             ; second line, a new line, the end

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Writes two lines on the screen.
;
; @details The number 10 begins a new line.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [Text]                                         ; load address of the text
  call      printf                                              ; write it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
