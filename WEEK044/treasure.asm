;
; FILE: treasure.asm
;
; DESCRIPTION:
; Exercise: this program has a mistake. Find it.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Coins:
  dd        10, 20, 30, 40, 50                                  ; five heaps of coins
Trap:
  dd        1000                                                ; something else, behind the coins

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Should count 150 coins.
;
; @details It counts 1150.
;
; @param   None
; @retval  eax  should be 150
;
main:
.main_Start:
  push      rbx                                                 ; push rbx to the stack
  lea       rbx, [Coins]                                        ; load address of the first heap
  xor       eax, eax                                            ; nothing is counted yet
  xor       ecx, ecx                                            ; begin with the first heap
.main_Next:
  add       eax, [rbx+rcx*4]                                    ; add one heap
  inc       ecx                                                 ; go to the next heap
  cmp       ecx, 5                                              ; compare with the number of heaps
  jle       .main_Next                                          ; repeat for all heaps
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
