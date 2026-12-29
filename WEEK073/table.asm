;
; FILE: table.asm
;
; DESCRIPTION:
; Shows sine and cosine of some angles.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Cosine                                                   ; calculates the cosine of an angle
extern printf                                                   ; writes text on the screen
extern Sine                                                     ; calculates the sine of an angle

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Form:
  db        "%5.0f %8.4f %8.4f", 10, 0                          ; angle, sine and cosine
Angles:
  dd        0.0, 30.0, 45.0, 60.0, 90.0                         ; degrees up to a quarter turn
  dd        135.0, 180.0, 270.0, 360.0                          ; and the rest of the circle
Angles_End:

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Now:
  resd      1                                                   ; angle of this line
Up:
  resd      1                                                   ; its sine
Across:
  resd      1                                                   ; its cosine

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Prints a table of sine and cosine.
;
; @details The functions are our own.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rbx, [Angles]                                       ; begin with the first angle
.main_Next:
  mov       eax, [rbx]                                          ; load the angle
  mov       [Now], eax                                          ; keep it
  movss     xmm0, [rbx]                                         ; load the angle
  call      Sine                                                ; its sine
  movss     [Up], xmm0                                          ; keep it
  movss     xmm0, [rbx]                                         ; load the angle
  call      Cosine                                              ; its cosine
  movss     [Across], xmm0                                      ; keep it
  lea       rcx, [Form]                                         ; load address of the line
  cvtss2sd  xmm1, [Now]                                         ; printf wants 64 bits
  movq      rdx, xmm1                                           ; the copy for printf
  cvtss2sd  xmm2, [Up]                                          ; printf wants 64 bits
  movq      r8, xmm2                                            ; the copy for printf
  cvtss2sd  xmm3, [Across]                                      ; printf wants 64 bits
  movq      r9, xmm3                                            ; the copy for printf
  call      printf                                              ; show the line
  add       rbx, 4                                              ; go to the next angle
  lea       rax, [Angles_End]                                   ; load address behind the last one
  cmp       rbx, rax                                            ; compare both
  jb        .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
