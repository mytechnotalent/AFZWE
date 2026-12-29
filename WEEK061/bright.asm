;
; FILE: bright.asm
;
; DESCRIPTION:
; Makes 16 points of a picture brighter.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen
extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
  align     16                                                  ; begin at a multiple of 16
Points:
  db        0, 20, 40, 60, 80, 100, 120, 140                    ; first 8 points
  db        160, 180, 200, 210, 220, 230, 240, 255              ; last 8 points
More:
  times     16 db 50                                            ; add 50 to every point
Form:
  db        "%d ", 0                                            ; one number

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Adds 50 to 16 bytes, and stops at 255.
;
; @details paddusb means: add bytes without a sign and saturate.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  movdqa    xmm0, [Points]                                      ; load 16 points at once
  paddusb   xmm0, [More]                                        ; add 50 to each of them
  movdqa    [Points], xmm0                                      ; store 16 points at once
  xor       ebx, ebx                                            ; begin with point 0
.main_Next:
  lea       rax, [Points]                                       ; load address of the points
  lea       rcx, [Form]                                         ; load address of the line
  movzx     edx, byte [rax+rbx]                                 ; load one point
  call      printf                                              ; show it
  inc       ebx                                                 ; go to the next one
  cmp       ebx, 16                                             ; compare with the count
  jl        .main_Next                                          ; repeat for all
  mov       ecx, 10                                             ; load the letter
  call      putchar                                             ; end the line
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
