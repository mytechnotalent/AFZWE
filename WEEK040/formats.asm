;
; FILE: formats.asm
;
; DESCRIPTION:
; Shows one number in many ways.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

NUMBER                        equ 65                            ; number to show

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Decimal:
  db        "%%d    [%d]", 10, 0                                ; decimal
Text_Wide:
  db        "%%6d   [%6d]", 10, 0                               ; six places
Text_Left:
  db        "%%-6d  [%-6d]", 10, 0                              ; six places, at the left
Text_Zeros:
  db        "%%06d  [%06d]", 10, 0                              ; six places with zeros
Text_Hex:
  db        "%%X    [%X]", 10, 0                                ; hex
Text_Letter:
  db        "%%c    [%c]", 10, 0                                ; letter

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Hands the same number to printf six times.
;
; @details Only the text decides what appears.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [Text_Decimal]                                 ; load address of the line
  mov       edx, NUMBER                                         ; load the number
  call      printf                                              ; show it
  lea       rcx, [Text_Wide]                                    ; load address of the line
  mov       edx, NUMBER                                         ; load the number
  call      printf                                              ; show it
  lea       rcx, [Text_Left]                                    ; load address of the line
  mov       edx, NUMBER                                         ; load the number
  call      printf                                              ; show it
  lea       rcx, [Text_Zeros]                                   ; load address of the line
  mov       edx, NUMBER                                         ; load the number
  call      printf                                              ; show it
  lea       rcx, [Text_Hex]                                     ; load address of the line
  mov       edx, NUMBER                                         ; load the number
  call      printf                                              ; show it
  lea       rcx, [Text_Letter]                                  ; load address of the line
  mov       edx, NUMBER                                         ; load the number
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
