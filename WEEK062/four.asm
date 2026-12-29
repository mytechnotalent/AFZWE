;
; FILE: four.asm
;
; DESCRIPTION:
; Adds four pairs of numbers with one instruction.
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
Left:
  dd        1.0, 2.0, 3.0, 4.0                                  ; four numbers
Right:
  dd        10.0, 20.0, 30.0, 40.0                              ; four more
Form:
  db        "%.0f ", 0                                          ; one number

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
  alignb    16                                                  ; begin at a multiple of 16
Sum:
  resd      4                                                   ; room for four results

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Adds and shows the four results.
;
; @details One register holds four floats with 32 bits each.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  movaps    xmm0, [Left]                                        ; load four numbers at once
  addps     xmm0, [Right]                                       ; add four numbers at once
  movaps    [Sum], xmm0                                         ; store four numbers at once
  xor       ebx, ebx                                            ; begin with number 0
.main_Next:
  lea       rax, [Sum]                                          ; load address of the results
  cvtss2sd  xmm1, dword [rax+rbx*4]                             ; load one result
  movq      rdx, xmm1                                           ; Windows wants a copy
  lea       rcx, [Form]                                         ; load address of the line
  call      printf                                              ; show it
  inc       ebx                                                 ; go to the next one
  cmp       ebx, 4                                              ; compare with the count
  jl        .main_Next                                          ; repeat for all
  mov       ecx, 10                                             ; load the letter
  call      putchar                                             ; end the line
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
