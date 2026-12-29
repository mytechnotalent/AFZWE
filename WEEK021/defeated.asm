;
; FILE: defeated.asm
;
; DESCRIPTION:
; Solution: counts the enemies without health.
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
; @brief   Looks at the health of three enemies.
;
; @details Each comparison gives 0 or 1, and these are added.
;
; @param   None
; @retval  eax  the number 2
;
main:
.main_Load:
  mov       r8d, 0                                              ; health of enemy 1
  mov       r9d, 5                                              ; health of enemy 2
  mov       r10d, 0                                             ; health of enemy 3
  xor       eax, eax                                            ; nobody is counted yet
  xor       ecx, ecx                                            ; clear the answer
.main_Count:
  cmp       r8d, 0                                              ; has enemy 1 no health?
  setz      cl                                                  ; 1 if that is true
  add       eax, ecx                                            ; count enemy 1
  cmp       r9d, 0                                              ; has enemy 2 no health?
  setz      cl                                                  ; 1 if that is true
  add       eax, ecx                                            ; count enemy 2
  cmp       r10d, 0                                             ; has enemy 3 no health?
  setz      cl                                                  ; 1 if that is true
  add       eax, ecx                                            ; count enemy 3
  ret                                                           ; return to Windows
