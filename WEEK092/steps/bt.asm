;
; FILE: bt.asm
;
; DESCRIPTION:
; Shows step by step what bt does.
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
  mov       eax, 0b00000100                                     ; only bit 2 is on
  mov       ecx, 2                                              ; number of the bit
  bt        eax, ecx                                            ; copy bit 2 into CF
  bt        eax, 0                                              ; copy bit 0 into CF
  ret                                                           ; return to Windows
