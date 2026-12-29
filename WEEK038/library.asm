;
; FILE: library.asm
;
; DESCRIPTION:
; Uses three functions of the C library.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern atoi                                                     ; turns text into a number
extern printf                                                   ; writes text on the screen
extern strlen                                                   ; counts the letters of a text
extern toupper                                                  ; makes a letter large

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Name:
  db        "fightervex", 0                                     ; some text
Digits:
  db        "35", 0                                             ; a number, written as text
Text:
  db        "%d letters, number %d, letter %c", 10, 0           ; line for the results

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Calls strlen, atoi and toupper, and shows what they give.
;
; @details rbx, r12 and r13 keep the results over the other calls.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
.main_Length:
  lea       rcx, [Name]                                         ; load address of the text
  call      strlen                                              ; count its letters
  mov       ebx, eax                                            ; keep the result
.main_Number:
  lea       rcx, [Digits]                                       ; load address of the digits
  call      atoi                                                ; turn them into a number
  mov       r12d, eax                                           ; keep the result
.main_Letter:
  movzx     ecx, byte [Name]                                    ; load the first letter
  call      toupper                                             ; make it large
  mov       r13d, eax                                           ; keep the result
.main_Show:
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, ebx                                            ; load the length
  mov       r8d, r12d                                           ; load the number
  mov       r9d, r13d                                           ; load the letter
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
