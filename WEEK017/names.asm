;
; FILE: names.asm
;
; DESCRIPTION:
; Shows the names of one register, from 64 bits down to 8.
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
Text_Rbx:
  db        "rbx  %016llX", 10, 0                               ; line for all 64 bits
Text_Ebx:
  db        "ebx  %08X", 10, 0                                  ; line for the lower 32 bits
Text_Bx:
  db        "bx   %04X", 10, 0                                  ; line for the lower 16 bits
Text_Bh:
  db        "bh   %02X", 10, 0                                  ; line for bits 8 to 15
Text_Bl:
  db        "bl   %02X", 10, 0                                  ; line for the lowest byte

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows one register under five names.
;
; @details rbx never changes. Only the name decides which bits are read.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, 0x1122334455667788                             ; fill all 64 bits
.main_Show:
  lea       rcx, [Text_Rbx]                                     ; load address of the line
  mov       rdx, rbx                                            ; load 64 bits
  call      printf                                              ; show it
  lea       rcx, [Text_Ebx]                                     ; load address of the line
  mov       edx, ebx                                            ; load 32 bits
  call      printf                                              ; show it
  lea       rcx, [Text_Bx]                                      ; load address of the line
  movzx     edx, bx                                             ; load 16 bits
  call      printf                                              ; show it
  lea       rcx, [Text_Bh]                                      ; load address of the line
  movzx     edx, bh                                             ; load bits 8 to 15
  call      printf                                              ; show it
  lea       rcx, [Text_Bl]                                      ; load address of the line
  movzx     edx, bl                                             ; load 8 bits
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
