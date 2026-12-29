;
; FILE: depth.asm
;
; DESCRIPTION:
; Shows the way down and the way up.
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
Text_Down:
  db        "%*sdown %d", 10, 0                                 ; line for the way down
Text_Up:
  db        "%*sup   %d", 10, 0                                 ; line for the way up
Text_Empty:
  db        0                                                   ; a text without letters

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows a line, dives deeper, and shows another line.
;
; @details Everything behind the call waits until all deeper calls are done.
;
; @param   ecx  n
; @param   edx  spaces in front of the line
; @retval  None
;
Dive:
.Dive_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ebx, ecx                                            ; keep n
  mov       r12d, edx                                           ; keep the number of spaces
.Dive_Down:
  lea       r8, [Text_Empty]                                    ; load address of the empty text
  mov       r9d, ebx                                            ; load n
  mov       edx, r12d                                           ; load the number of spaces
  lea       rcx, [Text_Down]                                    ; load address of the line
  call      printf                                              ; show it
  cmp       ebx, 1                                              ; is this the bottom?
  jle       .Dive_Up                                            ; yes, turn around
.Dive_Deeper:
  lea       ecx, [rbx-1]                                        ; load n - 1
  lea       edx, [r12+2]                                        ; two more spaces
  call      Dive                                                ; dive deeper
.Dive_Up:
  lea       r8, [Text_Empty]                                    ; load address of the empty text
  mov       r9d, ebx                                            ; load n
  mov       edx, r12d                                           ; load the number of spaces
  lea       rcx, [Text_Up]                                      ; load address of the line
  call      printf                                              ; show it
.Dive_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Dives three levels deep.
;
; @details The first line begins at the left.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ecx, 3                                              ; load the depth
  mov       edx, 0                                              ; no spaces
  call      Dive                                                ; begin
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
