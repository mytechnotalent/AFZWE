;
; FILE: sizes.asm
;
; DESCRIPTION:
; Loads number 3 of four lists with four sizes.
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
Bytes:
  db        10, 11, 12, 13                                      ; 1 byte for each number
Words:
  dw        20, 21, 22, 23                                      ; 2 bytes for each number
Dwords:
  dd        30, 31, 32, 33                                      ; 4 bytes for each number
Qwords:
  dq        40, 41, 42, 43                                      ; 8 bytes for each number
Text:
  db        "%d %d", 10, 0                                      ; line for two numbers

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows the last number of each list.
;
; @details The factor behind the star is the size of one number.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ebx, 3                                              ; always number 3
.main_Small:
  lea       r12, [Bytes]                                        ; load address of the bytes
  movzx     edx, byte [r12+rbx]                                 ; 3 times 1 byte further
  lea       r12, [Words]                                        ; load address of the words
  movzx     r8d, word [r12+rbx*2]                               ; 3 times 2 bytes further
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
.main_Large:
  lea       r12, [Dwords]                                       ; load address of the dwords
  mov       edx, [r12+rbx*4]                                    ; 3 times 4 bytes further
  lea       r12, [Qwords]                                       ; load address of the qwords
  mov       r8, [r12+rbx*8]                                     ; 3 times 8 bytes further
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
