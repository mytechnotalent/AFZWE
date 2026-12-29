;
; FILE: tile.asm
;
; DESCRIPTION:
; Solution: on which tile does the player stand?
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

global main                                                     ; let the linker see main

PLACE_X                       equ 200                           ; place to the side
PLACE_Y                       equ 330                           ; place downward
SIZE                          equ 64                            ; points of one tile
WIDTH                         equ 16                            ; tiles in one row

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Finds the number of a tile in a map.
;
; @details Row times width plus column, as for a point in a picture.
;
; @param   None
; @retval  eax  the number of the tile, 83
;
main:
.main_Column:
  mov       eax, PLACE_X                                        ; load the place to the side
  xor       edx, edx                                            ; clear the upper half
  mov       ecx, SIZE                                           ; load the size of a tile
  div       ecx                                                 ; divide, eax is the column
  mov       r8d, eax                                            ; keep the column
.main_Row:
  mov       eax, PLACE_Y                                        ; load the place downward
  xor       edx, edx                                            ; clear the upper half
  div       ecx                                                 ; divide, eax is the row
.main_Number:
  imul      eax, eax, WIDTH                                     ; tiles in all rows above
  add       eax, r8d                                            ; add the column
  ret                                                           ; return to Windows
