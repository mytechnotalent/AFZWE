;
; FILE: health.asm
;
; DESCRIPTION:
; Keeps the health of a player in memory.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

DAMAGE                        equ 35                            ; what one hit costs

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Health:
  dd        100                                                 ; health at the start
Text:
  db        "health %d  hits %d", 10, 0                         ; line for both numbers

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Hits:
  resd      1                                                   ; number of hits, 0 at the start

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Loads, changes and stores numbers in memory.
;
; @details The first hit goes through a register, the second one works in memory directly.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
.main_First:
  mov       eax, [Health]                                       ; load the health
  sub       eax, DAMAGE                                         ; subtract the damage
  mov       [Health], eax                                       ; store the new health
  add       dword [Hits], 1                                     ; count the hit
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, [Health]                                       ; load the health
  mov       r8d, [Hits]                                         ; load the hits
  call      printf                                              ; show it
.main_Second:
  sub       dword [Health], DAMAGE                              ; subtract in memory
  inc       dword [Hits]                                        ; count the hit
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, [Health]                                       ; load the health
  mov       r8d, [Hits]                                         ; load the hits
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
