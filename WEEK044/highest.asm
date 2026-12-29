;
; FILE: highest.asm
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
Highest_Data:
  dd        -9, -3, -7                                          ; three temperatures

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Should find -3, the highest of three numbers.
;
; @details It adds 100 at the end, so 97 would be right.
;
; @param   None
; @retval  eax  should be 97
;
main:
.main_Start:
  lea       rdx, [Highest_Data]                                 ; load address of the list
  mov       eax, 0                                              ; begin with 0
  xor       ecx, ecx                                            ; begin with the first one
.main_Next:
  cmp       [rdx+rcx*4], eax                                    ; compare with the highest so far
  jle       .main_Skip                                          ; branch if it is not higher
  mov       eax, [rdx+rcx*4]                                    ; keep it
.main_Skip:
  inc       ecx                                                 ; go to the next one
  cmp       ecx, 3                                              ; compare with the count
  jl        .main_Next                                          ; repeat for all
  add       eax, 100                                            ; make the answer easy to read
  ret                                                           ; return to Windows
