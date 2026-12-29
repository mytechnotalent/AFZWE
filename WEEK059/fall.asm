;
; FILE: fall.asm
;
; DESCRIPTION:
; Solution: a stone falls from two meters.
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
Height:
  dd        2.0                                                 ; meters above the ground
Speed:
  dd        0.0                                                 ; meters in one second
Gravity:
  dd        9.81                                                ; grows the speed in one second
Step:
  dd        0.1                                                 ; seconds of one step
Text:
  db        "%d: %.2f", 10, 0                                   ; line for one step

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Lets a stone fall in steps of a tenth of a second.
;
; @details First the speed changes, then the height.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ebx, 1                                              ; begin with step 1
.main_Next:
  movss     xmm0, [Gravity]                                     ; load the gravity
  mulss     xmm0, [Step]                                        ; for one step
  addss     xmm0, [Speed]                                       ; the speed grows
  movss     [Speed], xmm0                                       ; keep it
  mulss     xmm0, [Step]                                        ; the way in this step
  movss     xmm1, [Height]                                      ; load the height
  subss     xmm1, xmm0                                          ; it falls
  movss     [Height], xmm1                                      ; keep it
  xorps     xmm0, xmm0                                          ; load 0
  ucomiss   xmm1, xmm0                                          ; is it above the ground?
  jbe       .main_Pop_Registers                                 ; no, stop
  mov       edx, ebx                                            ; load the number of the step
  cvtss2sd  xmm2, xmm1                                          ; load the height
  movq      r8, xmm2                                            ; Windows wants a copy
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
  inc       ebx                                                 ; count the step
  jmp       .main_Next                                          ; repeat
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
