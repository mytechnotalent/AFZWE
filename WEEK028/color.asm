;
; FILE: color.asm
;
; DESCRIPTION:
; Puts a color together and takes it apart again.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

RED                           equ 0x3D                          ; how much red
GREEN                         equ 0xFF                          ; how much green
BLUE                          equ 0x8B                          ; how much blue

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Color:
  db        "color %06X", 10, 0                                 ; line for the whole color
Text_Green:
  db        "green %02X", 10, 0                                 ; line for one part
Text_Dark:
  db        "dark  %06X", 10, 0                                 ; line for the darker color

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Packs three bytes into one number.
;
; @details Shifts move the parts, or joins them, and and takes one out.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
.main_Pack:
  mov       ebx, RED                                            ; load red
  shl       ebx, 8                                              ; make room for green
  or        ebx, GREEN                                          ; put green in
  shl       ebx, 8                                              ; make room for blue
  or        ebx, BLUE                                           ; put blue in
  lea       rcx, [Text_Color]                                   ; load address of the line
  mov       edx, ebx                                            ; load the color
  call      printf                                              ; show it
.main_Unpack:
  lea       rcx, [Text_Green]                                   ; load address of the line
  mov       edx, ebx                                            ; copy the color
  shr       edx, 8                                              ; move green to the right
  and       edx, 0xFF                                           ; keep only green
  call      printf                                              ; show it
.main_Dark:
  lea       rcx, [Text_Dark]                                    ; load address of the line
  mov       edx, ebx                                            ; copy the color
  shr       edx, 1                                              ; halve everything
  and       edx, 0x7F7F7F                                       ; remove bits from the neighbor
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
