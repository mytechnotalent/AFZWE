;
; FILE: double.asm
;
; DESCRIPTION:
; Reads a number and doubles it.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen
extern scanf                                                    ; reads and understands input

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Ask:
  db        "A number, please: ", 0                             ; question
Format:
  db        "%d", 0                                             ; what scanf should look for
Text_Answer:
  db        "Twice as much is %d", 10, 0                        ; answer
Text_Wrong:
  db        "That is not a number.", 10, 0                      ; line for nonsense

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Number:
  resd      1                                                   ; the number that was typed

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Asks for a number and shows its double.
;
; @details scanf gives back how many numbers it understood.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
.main_Ask:
  lea       rcx, [Text_Ask]                                     ; load address of the line
  call      printf                                              ; show it
  lea       rcx, [Format]                                       ; load address of the format
  lea       rdx, [Number]                                       ; load address of the number
  call      scanf                                               ; wait for the number
.main_Check:
  cmp       eax, 1                                              ; was one number understood?
  jne       .main_Wrong                                         ; no, complain
.main_Answer:
  mov       edx, [Number]                                       ; load the number
  add       edx, edx                                            ; double it
  lea       rcx, [Text_Answer]                                  ; load address of the answer
  jmp       .main_Show                                          ; skip the other part
.main_Wrong:
  lea       rcx, [Text_Wrong]                                   ; load address of the bad line
.main_Show:
  call      printf                                              ; show the chosen line
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
