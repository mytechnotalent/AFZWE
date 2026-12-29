;
; FILE: passable.asm
;
; DESCRIPTION:
; Solution: may a player walk through this line of a map?
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

global main                                                     ; let the linker see main

BLOCKS                        equ 1                             ; bit 0, the line stops everybody
TWO_SIDES                     equ 4                             ; bit 2, there is a room behind it
LINE                          equ 0b0100_0100                   ; the flags of a line in a map

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Looks at two bits of a line at the same time.
;
; @details It is open if it has two sides and does not block.
;
; @param   None
; @retval  eax  1 if the line is open
;
main:
.main_Start:
  mov       ecx, LINE                                           ; load the flags
  xor       eax, eax                                            ; clear the answer
  and       ecx, BLOCKS | TWO_SIDES                             ; keep only the two bits
  cmp       ecx, TWO_SIDES                                      ; is only the second one set?
  setz      al                                                  ; yes, the line is open
  ret                                                           ; return to Windows
