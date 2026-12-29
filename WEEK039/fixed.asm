;
; FILE: fixed.asm
;
; DESCRIPTION:
; Solution: the repaired program.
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
; @brief   Clears two registers that it may change.
;
; @details It breaks no rule.
;
; @param   None
; @retval  None
;
Wipe:
.Wipe_Write:
  xor       r10d, r10d                                          ; clear r10d
  xor       r11d, r11d                                          ; clear r11d
  ret                                                           ; return to caller

;
; @brief   Calculates 40 + 2.
;
; @details rbx must survive every call. So we save it for our own caller.
;
; @param   None
; @retval  eax  the number 42
;
main:
.main_Start:
  push      rbx                                                 ; push rbx to the stack
  mov       ebx, 40                                             ; keep the first number
  call      Wipe                                                ; do something else
  mov       eax, ebx                                            ; load the first number
  add       eax, 2                                              ; add the second one
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
