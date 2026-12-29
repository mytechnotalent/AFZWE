;
; FILE: widen.asm
;
; DESCRIPTION:
; Moves a small number into a large register in two ways.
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
Small:
  db        -5                                                  ; one byte with the bits FB
Text_Zero:
  db        "movzx  %08X  %d", 10, 0                            ; line for zeros
Text_Sign:
  db        "movsx  %08X  %d", 10, 0                            ; line for the sign

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Fills the upper bits with zeros, and then with the sign.
;
; @details Only movsx keeps the value of a number below zero.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
.main_Zero:
  lea       rcx, [Text_Zero]                                    ; load address of the line
  movzx     edx, byte [Small]                                   ; fill up with zeros
  mov       r8d, edx                                            ; copy it
  call      printf                                              ; show it
.main_Sign:
  lea       rcx, [Text_Sign]                                    ; load address of the line
  movsx     edx, byte [Small]                                   ; fill up with the sign
  mov       r8d, edx                                            ; copy it
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
