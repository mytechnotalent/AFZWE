;
; FILE: kind.asm
;
; DESCRIPTION:
; Solution: what kind of file is it?
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern puts                                                     ; writes one line of text

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Files:
  db        "PWAD"                                              ; beginning of file 0
  db        0x89, "PNG"                                         ; beginning of file 1
  db        "MZ", 0x90, 0                                       ; beginning of file 2
  db        0x7F, "ELF"                                         ; beginning of file 3
  db        "Hell"                                              ; beginning of file 4
Kinds:
  db        "MZ", 0x90, 0                                       ; first bytes
  dd        0                                                   ; 4 free bytes
  dq        Name_0                                              ; what it means
  db        0x7F, "ELF"                                         ; first bytes
  dd        0                                                   ; 4 free bytes
  dq        Name_1                                              ; what it means
  db        0x89, "PNG"                                         ; first bytes
  dd        0                                                   ; 4 free bytes
  dq        Name_2                                              ; what it means
  db        "PWAD"                                              ; first bytes
  dd        0                                                   ; 4 free bytes
  dq        Name_3                                              ; what it means
Name_0:
  db        "program for Windows", 0                            ; name of kind 0
Name_1:
  db        "program for Linux", 0                              ; name of kind 1
Name_2:
  db        "picture", 0                                        ; name of kind 2
Name_3:
  db        "levels", 0                                         ; name of kind 3
Name_None:
  db        "unknown", 0                                        ; name of everything else

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Searches the first four bytes of a file in a table.
;
; @details Each entry has 16 bytes: the four bytes, 4 free ones, the name.
;
; @param   ecx  the four bytes
; @retval  rax  address of the name
;
Find_Kind:
.Find_Kind_Start:
  lea       r10, [Kinds]                                        ; load address of the table
  mov       r11d, 4                                             ; load the number of kinds
.Find_Kind_Next:
  mov       rax, [r10+8]                                        ; expect that it is this one
  cmp       [r10], ecx                                          ; compare the four bytes
  je        .Find_Kind_Done                                     ; yes, it is
  add       r10, 16                                             ; go to the next entry
  dec       r11d                                                ; one entry less
  jnz       .Find_Kind_Next                                     ; repeat for all
  lea       rax, [Name_None]                                    ; nobody knows this file
.Find_Kind_Done:
  ret                                                           ; return to caller

;
; @brief   Asks a table for five files.
;
; @details Four bytes are one dword. So one comparison is enough.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  xor       ebx, ebx                                            ; begin with file 0
.main_Next:
  lea       rax, [Files]                                        ; load address of the files
  mov       ecx, [rax+rbx*4]                                    ; load the first four bytes
  call      Find_Kind                                           ; what is it?
  mov       rcx, rax                                            ; load address of the name
  call      puts                                                ; show it
  inc       ebx                                                 ; go to the next file
  cmp       ebx, 5                                              ; compare with the count
  jl        .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
