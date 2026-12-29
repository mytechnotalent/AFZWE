;
; FILE: align.asm
;
; DESCRIPTION:
; Looks at the last digit of rsp.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "at the start %d, before the call %d", 10, 0        ; line for both

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows the lowest four bits of rsp at two places.
;
; @details The call to main has pushed 8 bytes. So 8 is what we find.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  mov       eax, esp                                            ; copy the lower half of rsp
  sub       rsp, 40                                             ; reserve space on the stack
.main_Calculate:
  and       eax, 15                                             ; keep the lowest four bits
  mov       ecx, esp                                            ; copy the lower half of rsp
  and       ecx, 15                                             ; keep the lowest four bits
.main_Show:
  mov       r8d, ecx                                            ; load the second number
  mov       edx, eax                                            ; load the first number
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show both
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
