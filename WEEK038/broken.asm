;
; FILE: broken.asm
;
; DESCRIPTION:
; Exercise: this program has a mistake. Find it.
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
; @brief   Should calculate 40 + 2.
;
; @details A number does not survive the call.
;
; @param   None
; @retval  eax  should be 42
;
main:
.main_Start:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       r10d, 40                                            ; keep the first number
  call      Wipe                                                ; do something else
  mov       eax, r10d                                           ; load the first number
  add       eax, 2                                              ; add the second one
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
