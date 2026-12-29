;
; FILE: square.asm
;
; DESCRIPTION:
; A function that is used three times.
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
  db        "%d", 10, 0                                         ; line for one number

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Multiplies a number by itself.
;
; @details It touches no other register.
;
; @param   ecx  the number
; @retval  eax  the product
;
Square:
.Square_Calculate:
  mov       eax, ecx                                            ; copy the number
  imul      eax, eax                                            ; multiply it by itself
  ret                                                           ; return to caller

;
; @brief   Shows three squares.
;
; @details The same two instructions do all three.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
.main_First:
  mov       ecx, 5                                              ; load the number
  call      Square                                              ; calculate the square
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, eax                                            ; load the result
  call      printf                                              ; show it
.main_Second:
  mov       ecx, 12                                             ; load the number
  call      Square                                              ; calculate the square
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, eax                                            ; load the result
  call      printf                                              ; show it
.main_Third:
  mov       ecx, 100                                            ; load the number
  call      Square                                              ; calculate the square
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, eax                                            ; load the result
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
