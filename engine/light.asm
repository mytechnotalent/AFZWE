;
; FILE: light.asm
;
; DESCRIPTION:
; Runs our own program on the graphics card.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern BeginShaderMode                                          ; lets our shader draw
extern EndShaderMode                                            ; lets the usual shader draw
extern LoadShaderFromMemory                                     ; builds a program for the card

global Load_Light                                               ; builds our shader
global Start_Light                                              ; lets our shader draw
global Stop_Light                                               ; lets the usual shader draw

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Of_Shader:
  incbin    "light.fs"                                          ; the whole file, byte by byte
  db        0                                                   ; end of the text

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
  alignb    8                                                   ; begin at a multiple of 8
Shader:
  resq      2                                                   ; its number and one address

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Builds our shader.
;
; @details The card has its own compiler. It gets the text.
;
; @param   None
; @retval  eax  number of the shader
;
Load_Light:
.Load_Light_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [Shader]                                       ; here the 16 bytes should go
  xor       edx, edx                                            ; the usual program for corners
  lea       r8, [Text_Of_Shader]                                ; our program for points
  call      LoadShaderFromMemory                                ; build it
  mov       eax, [Shader]                                       ; load the number
.Load_Light_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Lets our shader draw.
;
; @details Call it after Start_View.
;
; @param   None
; @retval  None
;
Start_Light:
.Start_Light_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [Shader]                                       ; Windows wants the address
  call      BeginShaderMode                                     ; use it
.Start_Light_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Lets the usual shader draw.
;
; @details Call it before Stop_View.
;
; @param   None
; @retval  None
;
Stop_Light:
.Stop_Light_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  call      EndShaderMode                                       ; use the usual one
.Stop_Light_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller
