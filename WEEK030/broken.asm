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

global main                                                     ; let the linker see main

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Should give 1 if it is colder than 5 degrees.
;
; @details The temperature is -3 degrees.
;
; @param   None
; @retval  eax  should be 1
;
main:
.main_Start:
  mov       ecx, -3                                             ; load the temperature
  mov       eax, 1                                              ; expect that it is cold
  cmp       ecx, 5                                              ; compare with the limit
  jb        .main_Done                                          ; branch if it is less
  mov       eax, 0                                              ; it is not cold
.main_Done:
  ret                                                           ; return to Windows
