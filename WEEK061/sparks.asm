;
; FILE: sparks.asm
;
; DESCRIPTION:
; Solution: moves eight sparks with two additions.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen
extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
  align     16                                                  ; begin at a multiple of 16
Places:
  dd        10.0, 20.0, 30.0, 40.0                              ; sparks 0 to 3
  dd        50.0, 60.0, 70.0, 80.0                              ; sparks 4 to 7
Speeds:
  dd        1.5, -2.0, 0.5, 4.0                                 ; sparks 0 to 3
  dd        0.0, 1.0, -1.0, 2.5                                 ; sparks 4 to 7
Form:
  db        "%.1f ", 0                                          ; one number

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Moves all sparks for ten steps.
;
; @details The places and the speeds lie in two lists of their own.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ecx, 10                                             ; ten steps
.main_Step:
  xor       eax, eax                                            ; begin with the first group
.main_Group:
  lea       rdx, [Places]                                       ; load address of the places
  lea       r8, [Speeds]                                        ; load address of the speeds
  movaps    xmm0, [rdx+rax]                                     ; load four places
  addps     xmm0, [r8+rax]                                      ; add four speeds
  movaps    [rdx+rax], xmm0                                     ; store four places
  add       eax, 16                                             ; go to the next group
  cmp       eax, 32                                             ; compare with the end
  jl        .main_Group                                         ; repeat for all groups
  dec       ecx                                                 ; one step less
  jnz       .main_Step                                          ; repeat for all steps
.main_Show:
  xor       ebx, ebx                                            ; begin with spark 0
.main_Next:
  lea       rax, [Places]                                       ; load address of the places
  cvtss2sd  xmm1, dword [rax+rbx*4]                             ; load one place
  movq      rdx, xmm1                                           ; Windows wants a copy
  lea       rcx, [Form]                                         ; load address of the line
  call      printf                                              ; show it
  inc       ebx                                                 ; go to the next one
  cmp       ebx, 8                                              ; compare with the count
  jl        .main_Next                                          ; repeat for all
  mov       ecx, 10                                             ; load the letter
  call      putchar                                             ; end the line
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
