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

global main                                                     ; let the linker see main

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Gives the smaller one of 9 and 4 to Windows.
;
; @details The jump skips one line.
;
; @param   None
; @retval  eax  the smaller number
;
main:
.main_Start:
  mov       eax, 9                                              ; load the first number
  mov       ecx, 4                                              ; load the second number
  cmp       eax, ecx                                            ; compare both numbers
  jle       .main_Done                                          ; branch if eax is smaller
  mov       eax, ecx                                            ; copy the second one
.main_Done:
  ret                                                           ; return to Windows
