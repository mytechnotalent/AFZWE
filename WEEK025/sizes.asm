;
; FILE: sizes.asm
;
; DESCRIPTION:
; Reads the same address with four sizes.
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
Number:
  dq        0x1122334455667788                                  ; eight bytes
Text_Byte:
  db        "byte   %02X", 10, 0                                ; line for one byte
Text_Word:
  db        "word   %04X", 10, 0                                ; line for two bytes
Text_Dword:
  db        "dword  %08X", 10, 0                                ; line for four bytes
Text_Qword:
  db        "qword  %016llX", 10, 0                             ; line for eight bytes

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Reads one, two, four and eight bytes.
;
; @details The address is always the same.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
.main_Show:
  lea       rcx, [Text_Byte]                                    ; load address of the line
  movzx     edx, byte [Number]                                  ; read one byte
  call      printf                                              ; show it
  lea       rcx, [Text_Word]                                    ; load address of the line
  movzx     edx, word [Number]                                  ; read two bytes
  call      printf                                              ; show it
  lea       rcx, [Text_Dword]                                   ; load address of the line
  mov       edx, [Number]                                       ; read four bytes
  call      printf                                              ; show it
  lea       rcx, [Text_Qword]                                   ; load address of the line
  mov       rdx, [Number]                                       ; read eight bytes
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
