;
; FILE: fall.asm
;
; DESCRIPTION:
; Solution: something falls 100 points.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

global main                                                     ; let the linker see main

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Counts the pictures until it reaches the ground.
;
; @details The speed grows by 1 in each picture.
;
; @param   None
; @retval  eax  how many pictures
;
main:
.main_Start:
  mov       eax, 0                                              ; no picture is shown yet
  mov       ecx, 0                                              ; the speed at the start
  mov       edx, 0                                              ; the place at the start
.main_Next:
  inc       ecx                                                 ; it falls faster
  add       edx, ecx                                            ; move it
  inc       eax                                                 ; count the picture
  cmp       edx, 100                                            ; compare with the ground
  jl        .main_Next                                          ; repeat while it is above
  ret                                                           ; return to Windows
