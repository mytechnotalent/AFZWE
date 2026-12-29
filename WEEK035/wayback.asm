;
; FILE: wayback.asm
;
; DESCRIPTION:
; Looks at its own return address.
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
Text:
  db        "The same: %d", 10, 0                               ; line for the answer

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Gives the address to which it will return.
;
; @details At the first line of a function it lies on top of the stack.
;
; @param   None
; @retval  rax  the return address
;
Top:
.Top_Read:
  mov       rax, [rsp]                                          ; read the top of the stack
  ret                                                           ; return to caller

;
; @brief   Compares the return address with the next line.
;
; @details lea gives the address of a line, just as it does for data.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  call      Top                                                 ; ask for the return address
.main_Next_Line:
  lea       rcx, [.main_Next_Line]                              ; load address of this line
  xor       edx, edx                                            ; clear the answer
  cmp       rax, rcx                                            ; compare both addresses
  sete      dl                                                  ; 1 if they are the same
.main_Show:
  mov       edx, edx                                            ; load the answer
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
