;
; FILE: myself.asm
;
; DESCRIPTION:
; Shows the machine code of one of its functions.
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
Form:
  db        "%02X ", 0                                          ; one byte

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Multiplies a number by 3.
;
; @details It is never called. We only read it.
;
; @param   ecx  the number
; @retval  eax  three times the number
;
Triple:
.Triple_Calculate:
  lea       eax, [rcx+rcx*2]                                    ; one time and two times
  ret                                                           ; return to caller
Triple_End:

;
; @brief   Reads code as if it were data.
;
; @details Reading is allowed in .text, writing is not.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  xor       ebx, ebx                                            ; begin with byte 0
.main_Next:
  lea       rax, [Triple]                                       ; load address of the function
  lea       rcx, [Form]                                         ; load address of the line
  movzx     edx, byte [rax+rbx]                                 ; load one byte of code
  call      printf                                              ; show it
  inc       ebx                                                 ; go to the next byte
  cmp       ebx, Triple_End-Triple                              ; compare with its size
  jl        .main_Next                                          ; repeat for all
  mov       ecx, 10                                             ; load the letter
  call      putchar                                             ; end the line
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
