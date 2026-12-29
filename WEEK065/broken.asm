;
; FILE: broken.asm
;
; DESCRIPTION:
; Exercise: this program has a mistake. Find it.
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
Magic:
  db        "MZ", 0, 0                                          ; first bytes of a file
Text:
  db        "%d", 10, 0                                         ; line for the answer

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Should give 1 for a program for Windows.
;
; @details The two letters are compared as one word.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  xor       r10d, r10d                                          ; expect no
  cmp       word [Magic], 0x4D5A                                ; compare with MZ
  jne       .main_Show                                          ; it is something else
  mov       r10d, 1                                             ; yes, it is one
.main_Show:
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, r10d                                           ; load the answer
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
