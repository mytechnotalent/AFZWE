;
; FILE: wipe.asm
;
; DESCRIPTION:
; Shows which registers survive a call.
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
  db        "r10 holds %d, rbx holds %d", 10, 0                 ; line for the results

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Writes 0 into every register that it may change.
;
; @details It breaks no rule. Every function may do this.
;
; @param   None
; @retval  None
;
Wipe:
.Wipe_Write:
  xor       eax, eax                                            ; clear eax
  xor       ecx, ecx                                            ; clear ecx
  xor       edx, edx                                            ; clear edx
  xor       r8d, r8d                                            ; clear r8d
  xor       r9d, r9d                                            ; clear r9d
  xor       r10d, r10d                                          ; clear r10d
  xor       r11d, r11d                                          ; clear r11d
  ret                                                           ; return to caller

;
; @brief   Keeps two numbers over a call.
;
; @details Only one of them is in a safe place.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       r10d, 77                                            ; keep 77 in r10d
  mov       ebx, 77                                             ; keep 77 in ebx
  call      Wipe                                                ; call any function
.main_Show:
  mov       edx, r10d                                           ; load the first number
  mov       r8d, ebx                                            ; load the second number
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show both
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
