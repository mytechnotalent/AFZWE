;
; FILE: parts.asm
;
; DESCRIPTION:
; Cuts an address into its five parts.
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
Address:
  dq        0x7FF612345678                                      ; address to cut
Text:
  db        "table %d: entry %3d", 10, 0                        ; line for one table
Text_Rest:
  db        "place in the page: %d", 10, 0                      ; last line

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Does what the processor does for every access.
;
; @details Four times 9 bits choose an entry. The last 12 bits stay.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rbx, [Address]                                      ; load the address
  shl       rbx, 16                                             ; throw the highest 16 bits away
  mov       r12d, 4                                             ; begin with table 4
.main_Next:
  mov       r8, rbx                                             ; copy the address
  shr       r8, 55                                              ; keep the highest 9 bits
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, r12d                                           ; load the number of the table
  call      printf                                              ; show it
  shl       rbx, 9                                              ; the next 9 bits come to the top
  dec       r12d                                                ; go to the next table
  jnz       .main_Next                                          ; repeat for all four
.main_Rest:
  lea       rcx, [Text_Rest]                                    ; load address of the line
  mov       rdx, rbx                                            ; copy what is left
  shr       rdx, 52                                             ; keep the last 12 bits
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
