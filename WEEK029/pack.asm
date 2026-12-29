;
; FILE: pack.asm
;
; DESCRIPTION:
; Solution: puts a day, a month and a year into 16 bits.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

DAY                           equ 26                            ; 5 bits, 1 to 31
MONTH                         equ 12                            ; 4 bits, 1 to 12
YEAR                          equ 26                            ; 7 bits, years after 2000

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "date %04X  month %d", 10, 0                        ; line for the date

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Packs a date and reads the month.
;
; @details Bits 0 to 4 are the day, 5 to 8 the month, 9 to 15 the year.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       eax, YEAR                                           ; load the year
  shl       eax, 4                                              ; make room for the month
  or        eax, MONTH                                          ; put the month in
  shl       eax, 5                                              ; make room for the day
  or        eax, DAY                                            ; put the day in
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, eax                                            ; load the date
  mov       r8d, eax                                            ; load it again
  shr       r8d, 5                                              ; move the month to the right
  and       r8d, 15                                             ; keep four bits
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
