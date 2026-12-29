;
; FILE: binary.asm
;
; DESCRIPTION:
; Shows a number the way it stands in the machine.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

NUMBER                        equ 42                            ; number to show
BITS_OF_BYTE                  equ 8                             ; bits in one byte

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Start:
  db        "%d is ", 0                                         ; words before the bits
Text_Bit:
  db        "%d", 0                                             ; one bit
Text_End:
  db        10, 0                                               ; new line

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows the eight bits of a number.
;
; @details It always looks at the highest bit, and then moves all bits one place to the left.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ebx, NUMBER                                         ; load the number
  mov       r12d, BITS_OF_BYTE                                  ; load the number of bits
  lea       rcx, [Text_Start]                                   ; load address of the words
  mov       edx, ebx                                            ; load the number
  call      printf                                              ; show both
.main_Next:
  mov       edx, ebx                                            ; copy the number
  shr       edx, 7                                              ; move the highest bit down
  and       edx, 1                                              ; keep only this bit
  lea       rcx, [Text_Bit]                                     ; load address of the text
  call      printf                                              ; show the bit
  shl       ebx, 1                                              ; move all bits to the left
  dec       r12d                                                ; count down
  jnz       .main_Next                                          ; repeat for all bits
  lea       rcx, [Text_End]                                     ; load address of the new line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
