;
; FILE: to_text.asm
;
; DESCRIPTION:
; Turns a number into text, without printf.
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
Number:
  dd        45210                                               ; number to show

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Digits:
  resb      16                                                  ; room for the digits
Digits_End:

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Writes a number as decimal digits.
;
; @details The digits come out in the wrong order, so it writes from the end.
;
; @param   ecx  the number
; @param   rdx  address behind the last place
; @retval  rax  address of the first digit
;
To_Text:
.To_Text_Start:
  mov       eax, ecx                                            ; load the number
  mov       r10, rdx                                            ; begin behind the last place
  mov       r11d, 10                                            ; load the divisor
  dec       r10                                                 ; go one place back
  mov       byte [r10], 0                                       ; the text ends here
.To_Text_Next:
  xor       edx, edx                                            ; clear the upper half
  div       r11d                                                ; take the last digit off
  add       edx, '0'                                            ; make it a letter
  dec       r10                                                 ; go one place back
  mov       [r10], dl                                           ; store the letter
  cmp       eax, 0                                              ; is anything left?
  jne       .To_Text_Next                                       ; yes, go on
  mov       rax, r10                                            ; the text begins here
  ret                                                           ; return to caller

;
; @brief   Shows a number as text.
;
; @details puts knows nothing about numbers.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ecx, [Number]                                       ; load the number
  lea       rdx, [Digits_End]                                   ; load address behind the room
  call      To_Text                                             ; make a text
  mov       rcx, rax                                            ; load address of the text
  call      puts                                                ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
