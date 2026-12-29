;
; FILE: length8.asm
;
; DESCRIPTION:
; Solution: how many letters has a text in UTF-8?
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Phrase:
  db        "caf", 0xC3, 0xA9, " 5", 0xE2, 0x82, 0xAC, 0        ; 10 bytes
Text:
  db        "%d", 10, 0                                         ; line for the answer

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Counts letters and not bytes.
;
; @details A byte that begins with the bits 10 only continues a letter.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rbx, [Phrase]                                       ; load address of the text
  xor       r12d, r12d                                          ; nothing is counted yet
.main_Next:
  movzx     eax, byte [rbx]                                     ; load one byte
  inc       rbx                                                 ; go to the next one
  cmp       eax, 0                                              ; is this the end?
  je        .main_Show                                          ; yes, stop
  and       eax, 0xC0                                           ; keep the two highest bits
  cmp       eax, 0x80                                           ; are they 1 and 0?
  je        .main_Next                                          ; yes, no new letter
  inc       r12d                                                ; count the letter
  jmp       .main_Next                                          ; repeat
.main_Show:
  mov       edx, r12d                                           ; load the count
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
