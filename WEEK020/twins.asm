;
; FILE: twins.asm
;
; DESCRIPTION:
; Shows that one row of bits can be two numbers.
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
  db        "%08X  without sign %u  with sign %d", 10, 0        ; line for one number

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows the same bits with and without a sign.
;
; @details The register does not know which one is meant.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
.main_Five:
  mov       ebx, 5                                              ; load 5
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, ebx                                            ; load the bits
  mov       r8d, ebx                                            ; load them again
  mov       r9d, ebx                                            ; and once more
  call      printf                                              ; show it
.main_Negative:
  neg       ebx                                                 ; turn 5 into -5
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, ebx                                            ; load the bits
  mov       r8d, ebx                                            ; load them again
  mov       r9d, ebx                                            ; and once more
  call      printf                                              ; show it
.main_Smallest:
  mov       ebx, 0x80000000                                     ; load only the highest bit
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, ebx                                            ; load the bits
  mov       r8d, ebx                                            ; load them again
  mov       r9d, ebx                                            ; and once more
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
