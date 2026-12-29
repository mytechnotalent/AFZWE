;
; FILE: padding.asm
;
; DESCRIPTION:
; The same parts in two orders.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

struc Loose                                                     ; parts in a bad order
.kind:
  resb      1                                                   ; a small number
  alignb    8                                                   ; 7 empty bytes
.name:
  resq      1                                                   ; address of its name
.open:
  resb      1                                                   ; 1 or 0
  alignb    8                                                   ; 7 empty bytes
endstruc

struc Tight                                                     ; the same parts in a good order
.name:
  resq      1                                                   ; address of its name
.kind:
  resb      1                                                   ; a small number
.open:
  resb      1                                                   ; 1 or 0
  alignb    8                                                   ; 6 empty bytes
endstruc

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "loose %d, tight %d", 10, 0                         ; line for both sizes

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows the size of two structs.
;
; @details Only the order of the parts is different.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       edx, Loose_size                                     ; load the first size
  mov       r8d, Tight_size                                     ; load the second size
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
