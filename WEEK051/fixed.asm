;
; FILE: fixed.asm
;
; DESCRIPTION:
; Solution: the repaired program.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern malloc                                                   ; gives room on the heap
extern printf                                                   ; writes text on the screen
extern puts                                                     ; writes one line of text

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "room for a number", 0                              ; first line
Text:
  db        "%d", 10, 0                                         ; line for the answer

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Should show a line and the number 8.
;
; @details The number lies on the heap.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ecx, 4                                              ; load the size
  call      malloc                                              ; ask for a room
  mov       rbx, rax                                            ; keep the address
  mov       dword [rbx], 8                                      ; store the number
  lea       rcx, [Title]                                        ; load address of the first line
  call      puts                                                ; show it
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, [rbx]                                          ; load the number
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
