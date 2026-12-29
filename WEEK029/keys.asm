;
; FILE: keys.asm
;
; DESCRIPTION:
; Keeps the keys of a player in single bits.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

KEY_BLUE                      equ 1                             ; bit 0
KEY_YELLOW                    equ 2                             ; bit 1
KEY_RED                       equ 4                             ; bit 2

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "keys %d  red %d", 10, 0                            ; line for the bits

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Sets, tests and clears bits.
;
; @details One number holds all keys.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  xor       ebx, ebx                                            ; no keys at the start
.main_Take:
  or        ebx, KEY_BLUE                                       ; take the blue key
  or        ebx, KEY_RED                                        ; take the red key
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, ebx                                            ; load all keys
  xor       r8d, r8d                                            ; begin with no
  test      ebx, KEY_RED                                        ; is the red bit set?
  setnz     r8b                                                 ; yes, make it 1
  call      printf                                              ; show it
.main_Lose:
  and       ebx, ~KEY_RED                                       ; lose the red key
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, ebx                                            ; load all keys
  xor       r8d, r8d                                            ; begin with no
  test      ebx, KEY_RED                                        ; is the red bit set?
  setnz     r8b                                                 ; yes, make it 1
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
