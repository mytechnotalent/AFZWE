;
; FILE: route.asm
;
; DESCRIPTION:
; Solution: how many steps to the treasure?
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

global main                                                     ; let the linker see main

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Subtracts two numbers and removes the sign.
;
; @details The order of the two numbers does not matter.
;
; @param   ecx  the first number
; @param   edx  the second number
; @retval  eax  the distance
;
Distance:
.Distance_Calculate:
  mov       eax, ecx                                            ; copy the first number
  sub       eax, edx                                            ; subtract the second one
  jns       .Distance_Done                                      ; branch if it is not below 0
  neg       eax                                                 ; remove the sign
.Distance_Done:
  ret                                                           ; return to caller

;
; @brief   Adds the steps to the side and the steps down.
;
; @details The player stands at 3, 9 and the treasure lies at 10, 4.
;
; @param   None
; @retval  eax  the number of steps
;
main:
.main_Start:
  push      rbp                                                 ; push rbp to the stack
  mov       rbp, rsp                                            ; the frame begins here
  sub       rsp, 48                                             ; room, and 32 bytes for calls
  mov       ecx, 3                                              ; load the column of the player
  mov       edx, 10                                             ; load the column of the treasure
  call      Distance                                            ; steps to the side
  mov       [rbp-4], eax                                        ; keep them
  mov       ecx, 9                                              ; load the row of the player
  mov       edx, 4                                              ; load the row of the treasure
  call      Distance                                            ; steps up or down
  add       eax, [rbp-4]                                        ; add both
  leave                                                         ; release the room and pop rbp
  ret                                                           ; return to Windows
