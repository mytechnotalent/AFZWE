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

extern scanf                                                    ; reads and understands input

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Format:
  db        "%d", 0                                             ; what scanf should look for

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Number:
  resd      1                                                   ; the number that was typed

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Gives a typed number to Windows.
;
; @details The number itself is loaded after scanf has written it.
;
; @param   None
; @retval  eax  the number
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
.main_Read:
  lea       rcx, [Format]                                       ; load address of the format
  lea       rdx, [Number]                                       ; load address of the number
  call      scanf                                               ; wait for the number
.main_Pop_Registers:
  mov       eax, [Number]                                       ; load the number
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
