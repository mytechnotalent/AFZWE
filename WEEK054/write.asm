;
; FILE: write.asm
;
; DESCRIPTION:
; Writes a number into a file and reads it again.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern fclose                                                   ; closes a file
extern fopen                                                    ; opens a file
extern fread                                                    ; reads bytes from a file
extern fwrite                                                   ; writes bytes into a file
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Name_File:
  db        "score.dat", 0                                      ; name of the file
Mode_Write:
  db        "wb", 0                                             ; write bytes, begin empty
Mode_Read:
  db        "rb", 0                                             ; read bytes
Score:
  dd        4250                                                ; number to keep
Text:
  db        "%d bytes read, score %d", 10, 0                    ; line for the result
Text_No:
  db        "There is no such file.", 10, 0                     ; line for a mistake

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Writes, closes, opens and reads.
;
; @details The number is cleared in between. So it must come from the file.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [Name_File]                                    ; load address of the name
  lea       rdx, [Mode_Write]                                   ; load address of the way
  call      fopen                                               ; open the file
  cmp       rax, 0                                              ; did it work?
  je        .main_No_File                                       ; no, say it
  mov       rbx, rax                                            ; keep the file
  lea       rcx, [Score]                                        ; place 1: address in memory
  mov       edx, 4                                              ; place 2: bytes of one thing
  mov       r8d, 1                                              ; place 3: how many things
  mov       r9, rbx                                             ; place 4: the file
  call      fwrite                                              ; write the number
  mov       rcx, rbx                                            ; load the file
  call      fclose                                              ; close it
  mov       dword [Score], 0                                    ; forget the number
.main_Read:
  lea       rcx, [Name_File]                                    ; load address of the name
  lea       rdx, [Mode_Read]                                    ; load address of the way
  call      fopen                                               ; open the file
  cmp       rax, 0                                              ; did it work?
  je        .main_No_File                                       ; no, say it
  mov       rbx, rax                                            ; keep the file
  lea       rcx, [Score]                                        ; place 1: address in memory
  mov       edx, 1                                              ; place 2: bytes of one thing
  mov       r8d, 4                                              ; place 3: how many things
  mov       r9, rbx                                             ; place 4: the file
  call      fread                                               ; read four bytes
  mov       r12d, eax                                           ; keep how many it were
  mov       rcx, rbx                                            ; load the file
  call      fclose                                              ; close it
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, r12d                                           ; load the count
  mov       r8d, [Score]                                        ; load the number
  call      printf                                              ; show it
  jmp       .main_Pop_Registers                                 ; done
.main_No_File:
  lea       rcx, [Text_No]                                      ; load address of the line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
