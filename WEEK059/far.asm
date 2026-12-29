;
; FILE: far.asm
;
; DESCRIPTION:
; Solution: the straight way between two points.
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
Player:
  dd        1.0, 2.0                                            ; place of the player
Enemy:
  dd        4.0, 6.0                                            ; place of the enemy
Text:
  db        "%.2f", 10, 0                                       ; line for the answer

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Measures the straight way between two points.
;
; @details The root of the sum of both squares.
;
; @param   rcx  address of the first point
; @param   rdx  address of the second point
; @retval  xmm0  the distance
;
Distance:
.Distance_Calculate:
  movss     xmm0, [rdx]                                         ; load x of the second point
  subss     xmm0, [rcx]                                         ; how far to the side?
  mulss     xmm0, xmm0                                          ; its square
  movss     xmm1, [rdx+4]                                       ; load y of the second point
  subss     xmm1, [rcx+4]                                       ; how far up or down?
  mulss     xmm1, xmm1                                          ; its square
  addss     xmm0, xmm1                                          ; add both squares
  sqrtss    xmm0, xmm0                                          ; the root is the distance
  ret                                                           ; return to caller

;
; @brief   Measures with the rule of Pythagoras.
;
; @details 3 to the side and 4 up make 5 through the air.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [Player]                                       ; load address of the first point
  lea       rdx, [Enemy]                                        ; load address of the second point
  call      Distance                                            ; measure
.main_Show:
  cvtss2sd  xmm1, xmm0                                          ; make it a number with 64 bits
  movq      rdx, xmm1                                           ; Windows wants a copy
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
