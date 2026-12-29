;
; FILE: digits6.asm
;
; DESCRIPTION:
; Solution: the score of a game, always with six digits.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern puts                                                     ; writes one line of text

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Score:
  dd        4250                                                ; points of the player

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Digits:
  resb      7                                                   ; six digits and the 0

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Writes a number with exactly six digits.
;
; @details It begins with the last place. The 0 behind the text is there already.
;
; @param   ecx  the number
; @param   rdx  address of the room
; @retval  None
;
Write_Score:
.Write_Score_Start:
  mov       eax, ecx                                            ; load the number
  mov       r10, rdx                                            ; keep the address
  mov       r11d, 10                                            ; load the divisor
  mov       ecx, 5                                              ; begin with the last place
.Write_Score_Next:
  xor       edx, edx                                            ; clear the upper half
  div       r11d                                                ; take the last digit off
  add       edx, '0'                                            ; make it a letter
  mov       [r10+rcx], dl                                       ; store it
  dec       ecx                                                 ; go one place back
  jns       .Write_Score_Next                                   ; repeat until place 0 is written
  ret                                                           ; return to caller

;
; @brief   Shows the score with zeros in front.
;
; @details The number of digits is fixed, so the loop always runs six times.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ecx, [Score]                                        ; load the points
  lea       rdx, [Digits]                                       ; load address of the room
  call      Write_Score                                         ; write six digits
  lea       rcx, [Digits]                                       ; load address of the text
  call      puts                                                ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
