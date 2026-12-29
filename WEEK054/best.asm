;
; FILE: best.asm
;
; DESCRIPTION:
; Solution: a high score that survives.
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
  db        "best.dat", 0                                       ; name of the file
Mode_Write:
  db        "wb", 0                                             ; write bytes, begin empty
Mode_Read:
  db        "rb", 0                                             ; read bytes
Best:
  dd        0                                                   ; best score so far
Text:
  db        "score %d, best %d", 10, 0                          ; line for one game

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Compares the points with the file and keeps the better ones.
;
; @details Without a file the best score is 0.
;
; @param   ecx  the points
; @retval  None
;
End_Game:
.End_Game_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       r12d, ecx                                           ; keep the points
  mov       dword [Best], 0                                     ; expect that there is no file
  lea       rcx, [Name_File]                                    ; load address of the name
  lea       rdx, [Mode_Read]                                    ; load address of the way
  call      fopen                                               ; open the file
  cmp       rax, 0                                              ; did it work?
  je        .End_Game_Compare                                   ; no, say it
  mov       rbx, rax                                            ; keep the file
  lea       rcx, [Best]                                         ; place 1: address in memory
  mov       edx, 4                                              ; place 2: bytes of one thing
  mov       r8d, 1                                              ; place 3: how many things
  mov       r9, rbx                                             ; place 4: the file
  call      fread                                               ; read the best score
  mov       rcx, rbx                                            ; load the file
  call      fclose                                              ; close it
.End_Game_Compare:
  cmp       r12d, [Best]                                        ; compare with the best score
  jle       .End_Game_Show                                      ; branch if it is not better
  mov       [Best], r12d                                        ; this is the new best score
  lea       rcx, [Name_File]                                    ; load address of the name
  lea       rdx, [Mode_Write]                                   ; load address of the way
  call      fopen                                               ; open the file
  cmp       rax, 0                                              ; did it work?
  je        .End_Game_Show                                      ; no, say it
  mov       rbx, rax                                            ; keep the file
  lea       rcx, [Best]                                         ; place 1: address in memory
  mov       edx, 4                                              ; place 2: bytes of one thing
  mov       r8d, 1                                              ; place 3: how many things
  mov       r9, rbx                                             ; place 4: the file
  call      fwrite                                              ; write it
  mov       rcx, rbx                                            ; load the file
  call      fclose                                              ; close it
.End_Game_Show:
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, r12d                                           ; load the points
  mov       r8d, [Best]                                         ; load the best score
  call      printf                                              ; show it
.End_Game_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Plays three games.
;
; @details The first time there is no file. That is no mistake.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ecx, 300                                            ; load the points
  call      End_Game                                            ; one game is over
  mov       ecx, 120                                            ; load the points
  call      End_Game                                            ; one game is over
  mov       ecx, 450                                            ; load the points
  call      End_Game                                            ; one game is over
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
