;
; FILE: inc-flags.asm
;
; DESCRIPTION:
; Shows step by step what inc does.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 27, 2026
; UPDATE DATE: December 27, 2026
;

global main                                                     ; let the linker see main

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   A few steps to watch in the debugger.
;
; @details Go through them one at a time and look at the registers.
;
; @param   None
; @retval  eax  does not matter here
;
main:
.main_Steps:
  mov       al, 255                                             ; the largest byte
  add       al, 1                                               ; it wraps to 0
  mov       al, 255                                             ; load it again
  inc       al                                                  ; it wraps again
  mov       al, 5                                               ; load a small number
  add       al, 1                                               ; now nothing is carried
  ret                                                           ; return to Windows
