;
; FILE: rdtsc.asm
;
; DESCRIPTION:
; Shows step by step what rdtsc does.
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
  mov       ebx, 0                                              ; the answer, for now
  rdtsc                                                         ; read the clock of the processor
  mov       ecx, eax                                            ; keep the lower half
  rdtsc                                                         ; read it again
  sub       eax, ecx                                            ; how much time is gone?
  setnz     bl                                                  ; write 1 if it is not 0
  ret                                                           ; return to Windows
