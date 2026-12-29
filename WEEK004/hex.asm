;
; FILE: hex.asm
;
; DESCRIPTION:
; Shows a byte as two hex digits.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

NUMBER                        equ 42                            ; number to show

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Digits:
  db        "0123456789ABCDEF"                                  ; the sixteen digits
Text:
  db        "%d is %c%c", 10, 0                                 ; line for number and digits

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows a number in hex.
;
; @details The upper four bits choose the first digit, and the lower four bits the second one.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rax, [Digits]                                       ; load address of the digits
  mov       r10d, NUMBER                                        ; load the number
  shr       r10d, 4                                             ; keep the upper four bits
  movzx     r8d, byte [rax+r10]                                 ; load the first digit
  mov       r10d, NUMBER                                        ; load the number again
  and       r10d, 15                                            ; keep the lower four bits
  movzx     r9d, byte [rax+r10]                                 ; load the second digit
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, NUMBER                                         ; load the number
  call      printf                                              ; show everything
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
