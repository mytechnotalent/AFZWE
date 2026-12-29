;
; FILE: order.asm
;
; DESCRIPTION:
; Exercise: the lines of this program are mixed in the book.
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
Magic:
  db        "MZ", 0, 0                                          ; first bytes of a file
Text:
  db        "%d", 10, 0                                         ; line for the answer

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Is this a program for Windows?
;
; @details The bytes M and Z are 0x5A4D as a word.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  movzx     eax, word [Magic]                                   ; load the first two bytes
  cmp       eax, 0x5A4D                                         ; compare with MZ
  sete      al                                                  ; 1 for yes, 0 for no
  movzx     eax, al                                             ; make it a dword
  mov       edx, eax                                            ; load the answer
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
