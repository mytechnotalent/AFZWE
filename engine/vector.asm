;
; FILE: vector.asm
;
; DESCRIPTION:
; Calculates with arrows made of two numbers.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

global Length                                                   ; measures the length of an arrow
global Dot                                                      ; measures how two arrows agree
global Cross                                                    ; finds the side of an arrow

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Measures the length of an arrow.
;
; @details It is the rule of Pythagoras.
;
; @param   xmm0  X of the arrow
; @param   xmm1  Y of the arrow
; @retval  xmm0  length
;
Length:
.Length_Start:
  mulss     xmm0, xmm0                                          ; X times X
  mulss     xmm1, xmm1                                          ; Y times Y
  addss     xmm0, xmm1                                          ; add both
  sqrtss    xmm0, xmm0                                          ; and the root
  ret                                                           ; return to caller

;
; @brief   Measures how two arrows agree.
;
; @details Above 0 they point the same way, below 0 against each other.
;
; @param   xmm0  X of the first arrow
; @param   xmm1  Y of the first arrow
; @param   xmm2  X of the second arrow
; @param   xmm3  Y of the second arrow
; @retval  xmm0  the dot product
;
Dot:
.Dot_Start:
  mulss     xmm0, xmm2                                          ; X times X
  mulss     xmm1, xmm3                                          ; Y times Y
  addss     xmm0, xmm1                                          ; add both
  ret                                                           ; return to caller

;
; @brief   Finds the side of an arrow.
;
; @details Above 0 the second arrow points to the left of the first one.
;
; @param   xmm0  X of the first arrow
; @param   xmm1  Y of the first arrow
; @param   xmm2  X of the second arrow
; @param   xmm3  Y of the second arrow
; @retval  xmm0  the cross product
;
Cross:
.Cross_Start:
  mulss     xmm0, xmm3                                          ; X times Y
  mulss     xmm1, xmm2                                          ; Y times X
  subss     xmm0, xmm1                                          ; the difference
  ret                                                           ; return to caller
