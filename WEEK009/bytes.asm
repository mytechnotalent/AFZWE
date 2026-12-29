;
; FILE: bytes.asm
;
; DESCRIPTION:
; Shows in which order the bytes of a number lie in memory.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

BYTES                         equ 4                             ; bytes in the number

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Number:
  dd        0x12345678                                          ; a number with four bytes
Text:
  db        "Number + %d holds %02X", 10, 0                     ; line for one byte

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows four bytes of memory.
;
; @details rbx counts from byte 0 to byte 3.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  xor       ebx, ebx                                            ; begin with byte 0
.main_Next:
  lea       rax, [Number]                                       ; load address of the number
  movzx     r8d, byte [rax+rbx]                                 ; load one byte
  mov       edx, ebx                                            ; load its place
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show both
  inc       ebx                                                 ; go to the next byte
  cmp       ebx, BYTES                                          ; compare with the end
  jne       .main_Next                                          ; repeat for all bytes
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
