;
; FILE: scores.asm
;
; DESCRIPTION:
; Solution: a table of scores in straight columns.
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
  db        "%-8s %6d", 10, 0                                   ; name left, points right
Name_1:
  db        "Ada", 0                                            ; first player
Name_2:
  db        "Grace", 0                                          ; second player
Name_3:
  db        "Alan", 0                                           ; third player

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows three players with their points.
;
; @details The widths in the text make the columns.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [Text]                                         ; load address of the line
  lea       rdx, [Name_1]                                       ; load address of the name
  mov       r8d, 12500                                          ; load the points
  call      printf                                              ; show it
  lea       rcx, [Text]                                         ; load address of the line
  lea       rdx, [Name_2]                                       ; load address of the name
  mov       r8d, 980                                            ; load the points
  call      printf                                              ; show it
  lea       rcx, [Text]                                         ; load address of the line
  lea       rdx, [Name_3]                                       ; load address of the name
  mov       r8d, 42                                             ; load the points
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
