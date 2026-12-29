;
; FILE: swap.asm
;
; DESCRIPTION:
; Solution: swaps two numbers of another function.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

global main                                                     ; let the linker see main

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Swaps two numbers in memory.
;
; @details It gets addresses. So it can change what belongs to the caller.
;
; @param   rcx  address of the first number
; @param   rdx  address of the second number
; @retval  None
;
Swap:
.Swap_Load:
  mov       eax, [rcx]                                          ; load the first number
  mov       r10d, [rdx]                                         ; load the second number
.Swap_Store:
  mov       [rcx], r10d                                         ; store the second one in front
  mov       [rdx], eax                                          ; store the first one behind
  ret                                                           ; return to caller

;
; @brief   Swaps the numbers in its own frame.
;
; @details rbp-4 holds 70 first, and rbp-8 holds 3.
;
; @param   None
; @retval  eax  the number 3 in rbp-4
;
main:
.main_Start:
  push      rbp                                                 ; push rbp to the stack
  mov       rbp, rsp                                            ; the frame begins here
  sub       rsp, 48                                             ; room, and 32 bytes for calls
  mov       dword [rbp-4], 70                                   ; store the first number
  mov       dword [rbp-8], 3                                    ; store the second number
  lea       rcx, [rbp-4]                                        ; load the first address
  lea       rdx, [rbp-8]                                        ; load the second address
  call      Swap                                                ; swap them
  mov       eax, [rbp-4]                                        ; load the first number
  leave                                                         ; release the room and pop rbp
  ret                                                           ; return to Windows
