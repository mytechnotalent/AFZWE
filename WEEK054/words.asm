;
; FILE: words.asm
;
; DESCRIPTION:
; Counts the words of a file.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 27, 2026
; UPDATE DATE: December 27, 2026
;

default rel                                                     ; addresses are relative to rip

extern fclose                                                   ; closes a file
extern fopen                                                    ; opens a file
extern fread                                                    ; reads bytes from a file
extern free                                                     ; gives room back to the heap
extern fseek                                                    ; moves the place in a file
extern ftell                                                    ; gives the place in a file
extern fwrite                                                   ; writes bytes into a file
extern malloc                                                   ; gives room on the heap
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

FROM_END                      equ 2                             ; count from the end of the file

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Name_File:
  db        "notes.txt", 0                                      ; name of the file
Mode_Write:
  db        "wb", 0                                             ; write bytes, begin empty
Mode_Read:
  db        "rb", 0                                             ; read bytes
Notes:
  db        "The server room is behind the red door.", 10       ; line 1
  db        "Bring the card.", 10                               ; line 2
Notes_End:
Size:
  dd        0                                                   ; bytes of the file
Text:
  db        "%d bytes, %d words", 10, 0                         ; line for the answer
Text_No:
  db        "There is no such file.", 10, 0                     ; line for a mistake

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Reads a whole file into a new room.
;
; @details First it asks how long the file is.
;
; @param   rcx  address of the name
; @retval  rax  address of the bytes, or 0
;
Load_File:
.Load_File_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rdx, [Mode_Read]                                    ; load address of the way
  call      fopen                                               ; open the file
  xor       r13d, r13d                                          ; expect that it fails
  cmp       rax, 0                                              ; did it work?
  je        .Load_File_Done                                     ; no, return 0
  mov       rbx, rax                                            ; keep the file
.Load_File_Measure:
  mov       rcx, rbx                                            ; load the file
  xor       edx, edx                                            ; load the distance 0
  mov       r8d, FROM_END                                       ; count from the end
  call      fseek                                               ; go to the end
  mov       rcx, rbx                                            ; load the file
  call      ftell                                               ; at which place are we?
  mov       r12d, eax                                           ; that is the size
  mov       [Size], eax                                         ; keep it for the caller
  mov       rcx, rbx                                            ; load the file
  xor       edx, edx                                            ; load the distance 0
  xor       r8d, r8d                                            ; count from the beginning
  call      fseek                                               ; go back to the beginning
.Load_File_Read:
  mov       ecx, r12d                                           ; load the size
  call      malloc                                              ; ask for a room
  mov       r13, rax                                            ; keep the address
  mov       rcx, rax                                            ; place 1: address in memory
  mov       edx, 1                                              ; place 2: bytes of one thing
  mov       r8d, r12d                                           ; place 3: how many things
  mov       r9, rbx                                             ; place 4: the file
  call      fread                                               ; read everything
  mov       rcx, rbx                                            ; load the file
  call      fclose                                              ; close it
.Load_File_Done:
  mov       rax, r13                                            ; load the address
.Load_File_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Writes a text file, loads it and counts its words.
;
; @details A word begins where a letter stands behind a space or a new line.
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
  lea       rcx, [Notes]                                        ; place 1: address in memory
  mov       edx, 1                                              ; place 2: bytes of one thing
  mov       r8d, Notes_End-Notes                                ; place 3: how many things
  mov       r9, rbx                                             ; place 4: the file
  call      fwrite                                              ; write the text
  mov       rcx, rbx                                            ; load the file
  call      fclose                                              ; close it
.main_Load:
  lea       rcx, [Name_File]                                    ; load address of the name
  call      Load_File                                           ; load it
  cmp       rax, 0                                              ; did it work?
  je        .main_No_File                                       ; no, say it
  mov       rbx, rax                                            ; keep the address
  xor       r12d, r12d                                          ; no word is counted yet
  mov       r11d, ' '                                           ; as if a space came before
  xor       r10d, r10d                                          ; begin with byte 0
.main_Next:
  movzx     eax, byte [rbx+r10]                                 ; load one byte
  cmp       eax, ' '                                            ; is it a space?
  je        .main_Skip                                          ; yes, no word begins here
  cmp       eax, 10                                             ; is it the end of a line?
  je        .main_Skip                                          ; yes, no word begins here
  cmp       r11d, ' '                                           ; did a space come before it?
  je        .main_Count                                         ; yes, a word begins
  cmp       r11d, 10                                            ; did a new line come before it?
  jne       .main_Skip                                          ; no, we are inside a word
.main_Count:
  inc       r12d                                                ; count the word
.main_Skip:
  mov       r11d, eax                                           ; this byte is the last one now
  inc       r10d                                                ; go to the next byte
  cmp       r10d, [Size]                                        ; compare with the size
  jl        .main_Next                                          ; repeat for all
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, [Size]                                         ; load the size
  mov       r8d, r12d                                           ; load the words
  call      printf                                              ; show it
  mov       rcx, rbx                                            ; load address of the room
  call      free                                                ; give it back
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
