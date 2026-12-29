;
; FILE: clock.asm
;
; DESCRIPTION:
; Turns seconds into hours, minutes and seconds.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

SECONDS                       equ 7384                          ; time to show
SIXTY                         equ 60                            ; seconds in a minute

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "%d:%02d:%02d", 10, 0                               ; line for a time

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Divides twice and uses what is left over.
;
; @details ebx keeps the seconds, r12d keeps the minutes.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
.main_Seconds:
  mov       eax, SECONDS                                        ; load the time
  xor       edx, edx                                            ; clear the upper half
  mov       ecx, SIXTY                                          ; load 60
  div       ecx                                                 ; divide, eax is minutes
  mov       ebx, edx                                            ; keep the seconds left over
.main_Minutes:
  xor       edx, edx                                            ; clear the upper half again
  div       ecx                                                 ; divide, eax is hours
  mov       r12d, edx                                           ; keep the minutes left over
.main_Show:
  mov       edx, eax                                            ; load the hours
  mov       r8d, r12d                                           ; load the minutes
  mov       r9d, ebx                                            ; load the seconds
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show them
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
