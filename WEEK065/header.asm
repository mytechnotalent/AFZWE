;
; FILE: header.asm
;
; DESCRIPTION:
; A program that looks at its own file.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern fclose                                                   ; closes a file
extern fopen                                                    ; opens a file
extern fread                                                    ; reads bytes from a file
extern GetModuleFileNameA                                       ; gives the name of our own file
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

MOST                          equ 4096                          ; how much of the file we read

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Mode_Read:
  db        "rb", 0                                             ; read bytes
Text:
  db        "%c%c, %c%c, machine %04X", 10, 0                   ; line

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Bytes:
  resb      MOST                                                ; the beginning of the file
Path:
  resb      260                                                 ; name of the file

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Reads the beginning of its own file.
;
; @details The system knows where the file lies.
;
; @param   None
; @retval  eax  how many bytes were read
;
Load_Myself:
.Load_Myself_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  xor       ecx, ecx                                            ; place 1: 0 means this program
  lea       rdx, [Path]                                         ; place 2: room for the name
  mov       r8d, 260                                            ; place 3: size of the room
  call      GetModuleFileNameA                                  ; ask Windows
  lea       rcx, [Path]                                         ; load address of the name
  lea       rdx, [Mode_Read]                                    ; load address of the way
  call      fopen                                               ; open the file
  mov       rbx, rax                                            ; keep the file
  lea       rcx, [Bytes]                                        ; place 1: address in memory
  mov       edx, 1                                              ; place 2: bytes of one thing
  mov       r8d, MOST                                           ; place 3: how many things
  mov       r9, rbx                                             ; place 4: the file
  call      fread                                               ; read the beginning
  mov       rcx, rbx                                            ; load the file
  call      fclose                                              ; close it
.Load_Myself_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Shows the first signs of its own file.
;
; @details These bytes tell the system what kind of file it is.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 48                                             ; 32 bytes and places 5 and 6
  call      Load_Myself                                         ; read the file
  lea       rbx, [Bytes]                                        ; load address of the bytes
  mov       r10d, [rbx+0x3C]                                    ; place of the header
  add       r10, rbx                                            ; address of the header
  movzx     edx, byte [rbx]                                     ; load the letter M
  movzx     r8d, byte [rbx+1]                                   ; load the letter Z
  movzx     r9d, byte [r10]                                     ; load the letter P
  movzx     eax, byte [r10+1]                                   ; load the letter E
  mov       [rsp+32], rax                                       ; place 5
  movzx     eax, word [r10+4]                                   ; load the kind of processor
  mov       [rsp+40], rax                                       ; place 6
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 48                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
