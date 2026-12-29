;
; FILE: clamp.asm
;
; DESCRIPTION:
; Keeps three numbers inside their limits.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

LOWEST                        equ 0                             ; lower limit
HIGHEST                       equ 100                           ; upper limit

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "%d becomes %d", 10, 0                              ; line for one number

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Keeps a number between two limits.
;
; @details It changes only eax.
;
; @param   ecx  the number
; @param   edx  the lower limit
; @param   r8d  the upper limit
; @retval  eax  the number inside the limits
;
Clamp:
.Clamp_Start:
  mov       eax, ecx                                            ; begin with the number
.Clamp_Lower:
  cmp       eax, edx                                            ; compare with the lower limit
  jge       .Clamp_Upper                                        ; branch if it is not too small
  mov       eax, edx                                            ; take the lower limit
.Clamp_Upper:
  cmp       eax, r8d                                            ; compare with the upper limit
  jle       .Clamp_Done                                         ; branch if it is not too large
  mov       eax, r8d                                            ; take the upper limit
.Clamp_Done:
  ret                                                           ; return to caller

;
; @brief   Shows a number and what Clamp makes of it.
;
; @details A function may call other functions.
;
; @param   ecx  the number
; @retval  None
;
Try:
.Try_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ebx, ecx                                            ; keep the number
  mov       edx, LOWEST                                         ; load the lower limit
  mov       r8d, HIGHEST                                        ; load the upper limit
  call      Clamp                                               ; keep it inside
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, ebx                                            ; load the number
  mov       r8d, eax                                            ; load the result
  call      printf                                              ; show it
.Try_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Tries three numbers.
;
; @details One is too small, one is right and one is too large.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ecx, -20                                            ; load a small number
  call      Try                                                 ; show what happens
  mov       ecx, 55                                             ; load a number in between
  call      Try                                                 ; show what happens
  mov       ecx, 130                                            ; load a large number
  call      Try                                                 ; show what happens
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
