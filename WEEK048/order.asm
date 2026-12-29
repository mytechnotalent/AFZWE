;
; FILE: order.asm
;
; DESCRIPTION:
; Exercise: the lines of this program are mixed in the book.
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
  db        "banana", 0                                         ; text to search
Text:
  db        "%d", 10, 0                                         ; line for the answer

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Counts the letter a.
;
; @details rbx walks through the text.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rbx, [Phrase]                                       ; load address of the text
  xor       eax, eax                                            ; nothing is counted yet
.main_Next:
  movzx     ecx, byte [rbx]                                     ; load one letter
  inc       rbx                                                 ; go to the next one
  cmp       ecx, 'a'                                            ; is it an a?
  sete      dl                                                  ; 1 for yes, 0 for no
  movzx     edx, dl                                             ; make it a dword
  add       eax, edx                                            ; count it
  cmp       ecx, 0                                              ; was this the end?
  jne       .main_Next                                          ; no, go on
.main_Show:
  mov       edx, eax                                            ; load the count
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
