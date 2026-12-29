;
; FILE: many.asm
;
; DESCRIPTION:
; Calls a function with more numbers than registers.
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
  db        "%d %d %d %d %d %d %d", 10, 0                       ; line with seven numbers

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Hands seven numbers to printf.
;
; @details The first ones go into registers, and the last ones onto the stack.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 72                                             ; 32 bytes, four places, 8 more
.main_Registers:
  lea       rcx, [Text]                                         ; place 1: the line
  mov       edx, 1                                              ; place 2: first number
  mov       r8d, 2                                              ; place 3: second number
  mov       r9d, 3                                              ; place 4: third number
.main_Stack:
  mov       qword [rsp+32], 4                                   ; place 5: fourth number
  mov       qword [rsp+40], 5                                   ; place 6: fifth number
  mov       qword [rsp+48], 6                                   ; place 7: sixth number
  mov       qword [rsp+56], 7                                   ; place 8: seventh number
  call      printf                                              ; show all of them
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 72                                             ; release the stack
  ret                                                           ; return to Windows
