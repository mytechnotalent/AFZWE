;
; FILE: upper.asm
;
; DESCRIPTION:
; Makes all letters of a text large.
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
Phrase:
  db        "Level 7: the server room", 10, 0                   ; text to change

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Makes all letters of a text large.
;
; @details It changes the text itself. Only a to z are touched.
;
; @param   rcx  address of the text
; @retval  None
;
To_Upper:
.To_Upper_Next:
  movzx     eax, byte [rcx]                                     ; load one letter
  cmp       eax, 0                                              ; is this the end?
  je        .To_Upper_Done                                      ; yes, stop
  cmp       eax, 'a'                                            ; is it before a?
  jb        .To_Upper_Skip                                      ; then leave it alone
  cmp       eax, 'z'                                            ; is it behind z?
  ja        .To_Upper_Skip                                      ; then leave it alone
  and       byte [rcx], ~32                                     ; clear bit 5
.To_Upper_Skip:
  inc       rcx                                                 ; go to the next letter
  jmp       .To_Upper_Next                                      ; repeat
.To_Upper_Done:
  ret                                                           ; return to caller

;
; @brief   Changes a text and shows it.
;
; @details The text lies in .data, so it can be changed.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [Phrase]                                       ; load address of the text
  call      To_Upper                                            ; change it
  lea       rcx, [Phrase]                                       ; load address of the line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
