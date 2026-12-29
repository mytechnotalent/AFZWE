;
; FILE: rol.asm
;
; DESCRIPTION:
; Shows step by step what rol and ror do.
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
  xor       eax, eax                                            ; clear eax and the flags
  mov       al, 0b10010000                                      ; the highest bit is on
  rol       al, 1                                               ; rotate left by 1 place
  rol       al, 1                                               ; once more
  ror       al, 2                                               ; rotate right by 2 places
  ret                                                           ; return to Windows
