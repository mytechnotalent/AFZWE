;
; FILE: average.asm
;
; DESCRIPTION:
; A function with room of its own.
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
Text:
  db        "average %d, rest %d", 10, 0                        ; line for the results

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Calculates and shows the average of three numbers.
;
; @details sum lies at rbp-4 and rest at rbp-8.
;
; @param   ecx  the first number
; @param   edx  the second number
; @param   r8d  the third number
; @retval  None
;
Show_Average:
.Show_Average_Push_Registers:
  push      rbp                                                 ; push rbp to the stack
  mov       rbp, rsp                                            ; the frame begins here
  sub       rsp, 48                                             ; room for the numbers and printf
.Show_Average_Add:
  mov       [rbp-4], ecx                                        ; sum is the first number
  add       [rbp-4], edx                                        ; add the second number
  add       [rbp-4], r8d                                        ; add the third number
.Show_Average_Divide:
  mov       eax, [rbp-4]                                        ; load the sum
  xor       edx, edx                                            ; clear the upper half
  mov       ecx, 3                                              ; three numbers
  div       ecx                                                 ; eax is the average
  mov       [rbp-8], edx                                        ; keep the rest
.Show_Average_Show:
  mov       edx, eax                                            ; load the average
  mov       r8d, [rbp-8]                                        ; load the rest
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show both
.Show_Average_Pop_Registers:
  mov       rsp, rbp                                            ; release the room
  pop       rbp                                                 ; pop rbp from the stack
  ret                                                           ; return to caller

;
; @brief   Shows two averages.
;
; @details Each call gets a fresh frame.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ecx, 10                                             ; load the first number
  mov       edx, 20                                             ; load the second number
  mov       r8d, 60                                             ; load the third number
  call      Show_Average                                        ; calculate and show
  mov       ecx, 1                                              ; load the first number
  mov       edx, 2                                              ; load the second number
  mov       r8d, 5                                              ; load the third number
  call      Show_Average                                        ; calculate and show
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
