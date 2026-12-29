;
; FILE: wrap.asm
;
; DESCRIPTION:
; Lets a byte and a dword run over their end.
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
Text_Byte:
  db        "255 + 1 in a byte   %u", 10, 0                     ; line for the byte
Text_Dword:
  db        "0 - 1 in a dword    %u", 10, 0                     ; line for the dword

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Adds 1 to the largest byte and subtracts 1 from 0.
;
; @details Both numbers run in a circle.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
.main_Byte:
  mov       ebx, 255                                            ; load the largest byte
  add       bl, 1                                               ; add 1, but only in the byte
  lea       rcx, [Text_Byte]                                    ; load address of the line
  movzx     edx, bl                                             ; load the byte
  call      printf                                              ; show it
.main_Dword:
  xor       ebx, ebx                                            ; load 0
  sub       ebx, 1                                              ; go one step below 0
  lea       rcx, [Text_Dword]                                   ; load address of the line
  mov       edx, ebx                                            ; load the dword
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
