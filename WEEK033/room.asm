;
; FILE: room.asm
;
; DESCRIPTION:
; Uses room on the stack without push.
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
; @brief   Keeps two numbers on the stack and adds them.
;
; @details sub makes the room, add gives it back.
;
; @param   None
; @retval  eax  the sum
;
main:
.main_Start:
  sub       rsp, 16                                             ; make room for 16 bytes
  mov       dword [rsp], 30                                     ; store the first number
  mov       dword [rsp+4], 12                                   ; store the second number
  mov       eax, [rsp]                                          ; load the first number
  add       eax, [rsp+4]                                        ; add the second number
  add       rsp, 16                                             ; give the room back
  ret                                                           ; return to Windows
