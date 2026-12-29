;
; FILE: sections.asm
;
; DESCRIPTION:
; Lists the sections of its own file.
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
  db        "%-8.8s %6d bytes", 10, 0                           ; line for one section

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
; @brief   Walks through the list of sections or segments.
;
; @details Every entry is a struct with a fixed size.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  call      Load_Myself                                         ; read the file
  lea       rbx, [Bytes]                                        ; load address of the bytes
  mov       eax, [rbx+0x3C]                                     ; place of the header
  add       rbx, rax                                            ; go to the header
  movzx     r12d, word [rbx+6]                                  ; load the number of sections
  movzx     eax, word [rbx+20]                                  ; size of the second header
  lea       rbx, [rbx+rax+24]                                   ; the list begins behind it
.main_Next:
  lea       rcx, [Text]                                         ; load address of the line
  mov       rdx, rbx                                            ; the name is the first field
  mov       r8d, [rbx+16]                                       ; load the size in the file
  call      printf                                              ; show it
  add       rbx, 40                                             ; every entry has 40 bytes
  dec       r12d                                                ; one entry less
  jnz       .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
