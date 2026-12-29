;
; FILE: table.asm
;
; DESCRIPTION:
; Solution: a table whose size is known late.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern free                                                     ; gives room back to the heap
extern malloc                                                   ; gives room on the heap
extern printf                                                   ; writes text on the screen
extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Form:
  db        "%3d ", 0                                           ; one number
Wanted:
  dd        5                                                   ; size of the table

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Makes a table of products and shows it.
;
; @details Row and column begin with 1. The place is row times size plus column.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ebx, [Wanted]                                       ; load the size
  mov       ecx, ebx                                            ; load it again
  imul      ecx, ebx                                            ; size times size
  shl       ecx, 2                                              ; 4 bytes for each number
  call      malloc                                              ; ask for a room
  mov       r12, rax                                            ; keep the address
  xor       r13d, r13d                                          ; begin with place 0
  mov       r10d, 1                                             ; begin with row 1
.main_Row:
  mov       r11d, 1                                             ; begin with column 1
.main_Column:
  mov       eax, r10d                                           ; load the row
  imul      eax, r11d                                           ; times the column
  mov       [r12+r13*4], eax                                    ; store the product
  inc       r13d                                                ; go to the next place
  inc       r11d                                                ; go to the next column
  cmp       r11d, ebx                                           ; compare with the size
  jle       .main_Column                                        ; repeat for the whole row
  inc       r10d                                                ; go to the next row
  cmp       r10d, ebx                                           ; compare with the size
  jle       .main_Row                                           ; repeat for all rows
.main_Show:
  lea       eax, [rbx+rbx]                                      ; two times the size
  add       eax, ebx                                            ; three times the size
  mov       ebx, eax                                            ; keep it, row 4 begins here
  add       ebx, [Wanted]                                       ; and here it ends
  mov       r13d, eax                                           ; begin with its first place
.main_Next:
  lea       rcx, [Form]                                         ; load address of the line
  mov       edx, [r12+r13*4]                                    ; load one product
  call      printf                                              ; show it
  inc       r13d                                                ; go to the next one
  cmp       r13d, ebx                                           ; compare with the end of the row
  jl        .main_Next                                          ; repeat for the whole row
  mov       ecx, 10                                             ; load the letter
  call      putchar                                             ; end the line
  mov       rcx, r12                                            ; load address of the table
  call      free                                                ; give it back
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
