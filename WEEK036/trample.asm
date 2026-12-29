;
; FILE: trample.asm
;
; DESCRIPTION:
; A list that grows over its neighbor.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

COUNT                         equ 5                             ; numbers to write, room is for 4

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "door before %d, door after %d", 10, 0              ; line for the results

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Writes five numbers into a list with room for four.
;
; @details The list lies at rbp-32, and the door behind it at rbp-16.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbp                                                 ; push rbp to the stack
  mov       rbp, rsp                                            ; the frame begins here
  sub       rsp, 64                                             ; room for the frame and printf
.main_Prepare:
  mov       dword [rbp-16], 0                                   ; the door is closed
  mov       eax, [rbp-16]                                       ; load the door
  mov       [rbp-12], eax                                       ; remember how it was
  mov       ecx, 0                                              ; begin with the first place
.main_Next:
  mov       dword [rbp-32+rcx*4], 1                             ; write one number
  inc       ecx                                                 ; go to the next place
  cmp       ecx, COUNT                                          ; compare with the count
  jl        .main_Next                                          ; repeat for all numbers
.main_Show:
  mov       edx, [rbp-12]                                       ; load the door from before
  mov       r8d, [rbp-16]                                       ; load the door from now
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show both
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  mov       rsp, rbp                                            ; release the room
  pop       rbp                                                 ; pop rbp from the stack
  ret                                                           ; return to Windows
