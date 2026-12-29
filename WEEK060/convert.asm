;
; FILE: convert.asm
;
; DESCRIPTION:
; From whole numbers to floats and back.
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
Points:
  dd        7                                                   ; a whole number
Half:
  dd        0.5                                                 ; one half
Text:
  db        "cut %d, rounded %d", 10, 0                         ; line for both ways

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Halves 7 and turns the result back in two ways.
;
; @details cvttss2si cuts, cvtss2si rounds.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  cvtsi2ss  xmm0, dword [Points]                                ; 7 becomes 7.0
  mulss     xmm0, [Half]                                        ; 3.5
  cvttss2si edx, xmm0                                           ; cut the part behind the point
  cvtss2si  r8d, xmm0                                           ; round to the nearest number
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
