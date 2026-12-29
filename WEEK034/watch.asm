;
; FILE: watch.asm
;
; DESCRIPTION:
; Watches rsp while numbers come and go.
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
  db        "rsp moved by %lld, on top lies %lld", 10, 0        ; line for one step

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows how far rsp has moved, and the number on top.
;
; @details It must subtract its own return address and its own space.
;
; @param   rbx  first rsp
; @retval  None
;
Show:
.Show_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
.Show_Calculate:
  lea       rax, [rsp+48]                                       ; where rsp was before the call
  mov       rdx, rbx                                            ; load the first rsp
  sub       rdx, rax                                            ; subtract the new one
  mov       r8, [rax]                                           ; read what lies on top
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show both
.Show_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Pushes three numbers and takes them off again.
;
; @details rbx keeps the first rsp. r12 is saved only to have 16 bytes.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  mov       rbx, rsp                                            ; remember where rsp is now
.main_Push:
  push      11                                                  ; first number
  push      22                                                  ; second number
  call      Show                                                ; show the top
  push      33                                                  ; third number
  push      44                                                  ; fourth number
  call      Show                                                ; show the top
.main_Pop:
  pop       rax                                                 ; take 44 off
  pop       rax                                                 ; take 33 off
  call      Show                                                ; show the top
  pop       rax                                                 ; take 22 off
  pop       rax                                                 ; take 11 off
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
