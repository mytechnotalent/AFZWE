;
; FILE: order.asm
;
; DESCRIPTION:
; Exercise: the lines of this program are mixed in the book.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern fclose                                                   ; closes a file
extern fopen                                                    ; opens a file
extern fwrite                                                   ; writes bytes into a file

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Name_File:
  db        "level.dat", 0                                      ; name of the file
Mode_Write:
  db        "wb", 0                                             ; write bytes, begin empty
Level:
  dd        7                                                   ; number to keep

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Writes the level into a file.
;
; @details rbx holds the file.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rcx, [Name_File]                                    ; load address of the name
  lea       rdx, [Mode_Write]                                   ; load address of the way
  call      fopen                                               ; open the file
  mov       rbx, rax                                            ; keep the file
  lea       rcx, [Level]                                        ; place 1: address in memory
  mov       edx, 4                                              ; place 2: bytes of one thing
  mov       r8d, 1                                              ; place 3: how many things
  mov       r9, rbx                                             ; place 4: the file
  call      fwrite                                              ; write the number
  mov       rcx, rbx                                            ; load the file
  call      fclose                                              ; close it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
