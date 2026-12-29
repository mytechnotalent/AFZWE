;
; FILE: health.asm
;
; DESCRIPTION:
; Chooses one of three messages.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

HEALTH                        equ 25                            ; health of the player
LOW                           equ 30                            ; below this it gets dangerous

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Defeated:
  db        "You are defeated.", 10, 0                          ; line for no health
Text_Careful:
  db        "Be careful!", 10, 0                                ; line for little health
Text_Fine:
  db        "You are fine.", 10, 0                              ; line for much health

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Compares the health and shows one line.
;
; @details Only one of the three parts runs. All of them meet again at .main_Show.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       eax, HEALTH                                         ; load the health
.main_Ask:
  cmp       eax, 0                                              ; compare with 0
  jle       .main_Defeated                                      ; branch if nothing is left
  cmp       eax, LOW                                            ; compare with the limit
  jl        .main_Careful                                       ; branch if it is less
.main_Fine:
  lea       rcx, [Text_Fine]                                    ; load address of the good line
  jmp       .main_Show                                          ; skip the other parts
.main_Careful:
  lea       rcx, [Text_Careful]                                 ; load address of the warning
  jmp       .main_Show                                          ; skip the last part
.main_Defeated:
  lea       rcx, [Text_Defeated]                                ; load address of the bad line
.main_Show:
  call      printf                                              ; show the chosen line
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
