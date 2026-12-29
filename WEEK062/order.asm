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
  align     16                                                  ; begin at a multiple of 16
Places:
  dd        10, 20, 30, 40                                      ; four enemies
Steps:
  dd        1, 2, 3, 4                                          ; their speeds
Text:
  db        "%d %d %d", 10, 0                                   ; line for three numbers

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Moves four enemies at once.
;
; @details paddd adds four dwords.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  movdqa    xmm0, [Places]                                      ; load four places
  paddd     xmm0, [Steps]                                       ; add four speeds
  movdqa    [Places], xmm0                                      ; store four places
.main_Show:
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, [Places]                                       ; load the first place
  mov       r8d, [Places+4]                                     ; load the second place
  mov       r9d, [Places+12]                                    ; load the last place
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
