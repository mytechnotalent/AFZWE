;
; FILE: places.asm
;
; DESCRIPTION:
; Shows where the four kinds of memory lie.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern free                                                     ; gives room back to the heap
extern malloc                                                   ; gives room on the heap
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Fixed:
  dd        1                                                   ; a number in .data
Text:
  db        "%-6s %p", 10, 0                                    ; line for one address
Name_Code:
  db        "code", 0                                           ; name of the first kind
Name_Data:
  db        "data", 0                                           ; name of the second kind
Name_Heap:
  db        "heap", 0                                           ; name of the third kind
Name_Stack:
  db        "stack", 0                                          ; name of the last kind

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows four addresses.
;
; @details They are different each time, because the system moves them.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ecx, 16                                             ; load the size of a small room
  call      malloc                                              ; ask for it
  mov       rbx, rax                                            ; keep the address
  lea       rcx, [Text]                                         ; load address of the line
  lea       rdx, [Name_Code]                                    ; load the name
  lea       r8, [main]                                          ; load address of this function
  call      printf                                              ; show it
  lea       rcx, [Text]                                         ; load address of the line
  lea       rdx, [Name_Data]                                    ; load the name
  lea       r8, [Fixed]                                         ; load address of the number
  call      printf                                              ; show it
  lea       rcx, [Text]                                         ; load address of the line
  lea       rdx, [Name_Heap]                                    ; load the name
  mov       r8, rbx                                             ; load address of the room
  call      printf                                              ; show it
  lea       rcx, [Text]                                         ; load address of the line
  lea       rdx, [Name_Stack]                                   ; load the name
  mov       r8, rsp                                             ; load address of the stack
  call      printf                                              ; show it
  mov       rcx, rbx                                            ; load address of the room
  call      free                                                ; give it back
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
