;
; FILE: hexdump.asm
;
; DESCRIPTION:
; Looks into a file byte by byte.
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
extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

ROW                           equ 8                             ; bytes in one row

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Name_File:
  db        "tiny.wad", 0                                       ; name of the file
Mode_Write:
  db        "wb", 0                                             ; write bytes, begin empty
Mode_Read:
  db        "rb", 0                                             ; read bytes
Tiny:
  db        "PWAD"                                              ; kind of file
  dd        1                                                   ; how many parts it has
  dd        16                                                  ; where the list of parts begins
  dd        42                                                  ; the only part: one number
  dd        12, 4                                               ; part 0: its place and its size
  db        "HELLO", 0, 0, 0                                    ; part 0: its name, 8 bytes
Form_Place:
  db        "%04X  ", 0                                         ; place in the file
Form_Byte:
  db        "%02X ", 0                                          ; one byte
Text_No:
  db        "There is no such file.", 10, 0                     ; line for a mistake

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Row:
  resb      ROW                                                 ; one row of the file

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows eight bytes as hex and as letters.
;
; @details A byte that is no letter becomes a point.
;
; @param   rcx  address of the bytes
; @param   edx  place in the file
; @retval  None
;
Show_Row:
.Show_Row_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the address
  lea       rcx, [Form_Place]                                   ; load address of the line
  call      printf                                              ; show the place
  xor       r12d, r12d                                          ; begin with byte 0
.Show_Row_Hex:
  lea       rcx, [Form_Byte]                                    ; load address of the line
  movzx     edx, byte [rbx+r12]                                 ; load one byte
  call      printf                                              ; show it
  inc       r12d                                                ; go to the next one
  cmp       r12d, ROW                                           ; compare with the count
  jl        .Show_Row_Hex                                       ; repeat for all
  mov       ecx, ' '                                            ; load the letter
  call      putchar                                             ; leave a place free
  xor       r12d, r12d                                          ; begin with byte 0 again
.Show_Row_Letter:
  movzx     eax, byte [rbx+r12]                                 ; load one byte
  mov       ecx, '.'                                            ; expect that it is no letter
  lea       r10d, [rax-32]                                      ; the letters begin with 32
  cmp       r10d, 95                                            ; and end before 127
  cmovb     ecx, eax                                            ; take it if it is one
  call      putchar                                             ; show it
  inc       r12d                                                ; go to the next one
  cmp       r12d, ROW                                           ; compare with the count
  jl        .Show_Row_Letter                                    ; repeat for all
  mov       ecx, 10                                             ; load the letter
  call      putchar                                             ; end the line
.Show_Row_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Writes a tiny file and shows all its bytes.
;
; @details It reads eight bytes at a time until nothing is left.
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
  lea       rcx, [Tiny]                                         ; place 1: address in memory
  mov       edx, 1                                              ; place 2: bytes of one thing
  mov       r8d, 32                                             ; place 3: how many things
  mov       r9, rbx                                             ; place 4: the file
  call      fwrite                                              ; write 32 bytes
  mov       rcx, rbx                                            ; load the file
  call      fclose                                              ; close it
  lea       rcx, [Name_File]                                    ; load address of the name
  lea       rdx, [Mode_Read]                                    ; load address of the way
  call      fopen                                               ; open the file
  cmp       rax, 0                                              ; did it work?
  je        .main_No_File                                       ; no, say it
  mov       rbx, rax                                            ; keep the file
  xor       r12d, r12d                                          ; begin at place 0
.main_Next:
  lea       rcx, [Row]                                          ; place 1: address in memory
  mov       edx, 1                                              ; place 2: bytes of one thing
  mov       r8d, ROW                                            ; place 3: how many things
  mov       r9, rbx                                             ; place 4: the file
  call      fread                                               ; read one row
  cmp       eax, ROW                                            ; was it a whole row?
  jne       .main_Close                                         ; no, that is the end
  lea       rcx, [Row]                                          ; load address of the row
  mov       edx, r12d                                           ; load the place
  call      Show_Row                                            ; show it
  add       r12d, ROW                                           ; go to the next row
  jmp       .main_Next                                          ; repeat
.main_Close:
  mov       rcx, rbx                                            ; load the file
  call      fclose                                              ; close it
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
