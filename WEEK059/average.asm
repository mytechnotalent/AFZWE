;
; FILE: average.asm
;
; DESCRIPTION:
; Solution: the average of a list.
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
Laps:
  dd        12.5, 11.0, 14.5, 12.0                              ; four times in seconds
Count:
  dd        4                                                   ; how many
Text:
  db        "%.2f", 10, 0                                       ; line for the answer

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Adds four numbers and divides.
;
; @details The count is a whole number, so it must be converted.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rax, [Laps]                                         ; load address of the list
  xorps     xmm0, xmm0                                          ; nothing is added yet
  xor       ecx, ecx                                            ; begin with number 0
.main_Next:
  addss     xmm0, [rax+rcx*4]                                   ; add one time
  inc       ecx                                                 ; go to the next one
  cmp       ecx, [Count]                                        ; compare with the count
  jl        .main_Next                                          ; repeat for all
  cvtsi2ss  xmm1, dword [Count]                                 ; 4 becomes 4.0
  divss     xmm0, xmm1                                          ; divide
.main_Show:
  cvtss2sd  xmm1, xmm0                                          ; make it a number with 64 bits
  movq      rdx, xmm1                                           ; Windows wants a copy
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
