;
; FILE: direct.asm
;
; DESCRIPTION:
; Writes a file without the C library.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern CloseHandle                                              ; closes a file
extern CreateFileA                                              ; opens a file
extern printf                                                   ; writes text on the screen
extern WriteFile                                                ; writes bytes into a file

global main                                                     ; let the linker see main

WRITING                       equ 0x40000000                    ; we want to write
CREATE_ALWAYS                 equ 2                             ; make the file, begin empty
NORMAL                        equ 0x80                          ; a normal file

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Name_File:
  db        "direct.txt", 0                                     ; name of the file
Line:
  db        "written by hand", 10                               ; bytes for the file
Line_End:
Text:
  db        "%d bytes written", 10, 0                           ; line for the answer

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Asks the system to open, write and close.
;
; @details These are the calls behind fopen, fwrite and fclose.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 72                                             ; 32 bytes, places 5 to 7, a number
.main_Open:
  lea       rcx, [Name_File]                                    ; place 1: address of the name
  mov       edx, WRITING                                        ; place 2: we want to write
  xor       r8d, r8d                                            ; place 3: nobody else may use it
  xor       r9d, r9d                                            ; place 4: nothing special
  mov       qword [rsp+32], CREATE_ALWAYS                       ; place 5: begin empty
  mov       qword [rsp+40], NORMAL                              ; place 6: a normal file
  mov       qword [rsp+48], 0                                   ; place 7: nothing special
  call      CreateFileA                                         ; open it
  mov       rbx, rax                                            ; keep the number of the file
.main_Write:
  mov       rcx, rbx                                            ; place 1: the file
  lea       rdx, [Line]                                         ; place 2: address of the bytes
  mov       r8d, Line_End-Line                                  ; place 3: how many
  lea       r9, [rsp+56]                                        ; place 4: how many were written
  mov       qword [rsp+32], 0                                   ; place 5: nothing special
  call      WriteFile                                           ; write them
  mov       r12d, [rsp+56]                                      ; keep the count
.main_Close:
  mov       rcx, rbx                                            ; load the file
  call      CloseHandle                                         ; close it
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, r12d                                           ; load the count
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 72                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
