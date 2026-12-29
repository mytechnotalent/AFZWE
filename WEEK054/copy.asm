;
; FILE: copy.asm
;
; DESCRIPTION:
; Copies a file piece by piece.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 27, 2026
; UPDATE DATE: December 27, 2026
;

default rel                                                     ; addresses are relative to rip

extern fclose                                                   ; closes a file
extern fopen                                                    ; opens a file
extern fread                                                    ; reads bytes from a file
extern fwrite                                                   ; writes bytes into a file
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

PIECE                         equ 4096                          ; bytes of one round
BYTES                         equ 10000                         ; bytes of the file

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Name_From:
  db        "long.dat", 0                                       ; name of the file
Name_To:
  db        "copy.dat", 0                                       ; name of the copy
Mode_Write:
  db        "wb", 0                                             ; write bytes, begin empty
Mode_Read:
  db        "rb", 0                                             ; read bytes
Source:
  times     BYTES db "x"                                        ; a long file
Text_Round:
  db        "round with %d bytes", 10, 0                        ; line for one round
Text:
  db        "%d bytes copied", 10, 0                            ; line for the result
Text_No:
  db        "There is no such file.", 10, 0                     ; line for a mistake

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Piece:
  resb      PIECE                                               ; room for one round

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Copies a file.
;
; @details It never needs more room than one piece.
;
; @param   rcx  address of the old name
; @param   rdx  address of the new name
; @retval  eax  how many bytes, or 0 if a file does not open
;
Copy_File:
.Copy_File_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  push      r14                                                 ; push r14 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       r12, rdx                                            ; keep the new name
  xor       r13d, r13d                                          ; nothing is copied yet
  lea       rdx, [Mode_Read]                                    ; load address of the way
  call      fopen                                               ; open the old file
  cmp       rax, 0                                              ; did it work?
  je        .Copy_File_Done                                     ; no, return 0
  mov       rbx, rax                                            ; keep the old file
  mov       rcx, r12                                            ; load the new name
  lea       rdx, [Mode_Write]                                   ; load address of the way
  call      fopen                                               ; open the new file
  mov       r12, rax                                            ; keep the new file
  cmp       rax, 0                                              ; did it work?
  je        .Copy_File_Close                                    ; no, close the old one
.Copy_File_Next:
  lea       rcx, [Piece]                                        ; place 1: address in memory
  mov       edx, 1                                              ; place 2: bytes of one thing
  mov       r8d, PIECE                                          ; place 3: how many things
  mov       r9, rbx                                             ; place 4: the old file
  call      fread                                               ; read one piece
  mov       r14d, eax                                           ; keep how many came
  cmp       r14d, 0                                             ; did anything come?
  je        .Copy_File_End                                      ; no, this is the end
  lea       rcx, [Piece]                                        ; place 1: address in memory
  mov       edx, 1                                              ; place 2: bytes of one thing
  mov       r8d, r14d                                           ; place 3: as many as came
  mov       r9, r12                                             ; place 4: the new file
  call      fwrite                                              ; write the piece
  add       r13d, r14d                                          ; add them to the sum
  lea       rcx, [Text_Round]                                   ; load address of the line
  mov       edx, r14d                                           ; load the bytes of this round
  call      printf                                              ; show it
  jmp       .Copy_File_Next                                     ; read the next piece
.Copy_File_End:
  mov       rcx, r12                                            ; load the new file
  call      fclose                                              ; close it
.Copy_File_Close:
  mov       rcx, rbx                                            ; load the old file
  call      fclose                                              ; close it
.Copy_File_Done:
  mov       eax, r13d                                           ; load the sum
.Copy_File_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r14                                                 ; pop r14 from the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Writes a long file and copies it.
;
; @details 10,000 bytes need three rounds.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rcx, [Name_From]                                    ; load address of the name
  lea       rdx, [Mode_Write]                                   ; load address of the way
  call      fopen                                               ; open the file
  cmp       rax, 0                                              ; did it work?
  je        .main_No_File                                       ; no, say it
  mov       rbx, rax                                            ; keep the file
  lea       rcx, [Source]                                       ; place 1: address in memory
  mov       edx, 1                                              ; place 2: bytes of one thing
  mov       r8d, BYTES                                          ; place 3: how many things
  mov       r9, rbx                                             ; place 4: the file
  call      fwrite                                              ; write the long text
  mov       rcx, rbx                                            ; load the file
  call      fclose                                              ; close it
.main_Copy:
  lea       rcx, [Name_From]                                    ; load address of the old name
  lea       rdx, [Name_To]                                      ; load address of the new name
  call      Copy_File                                           ; copy it
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, eax                                            ; load the sum
  call      printf                                              ; show it
  jmp       .main_Pop_Registers                                 ; done
.main_No_File:
  lea       rcx, [Text_No]                                      ; load address of the line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
