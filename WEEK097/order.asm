;
; FILE: order.asm
;
; DESCRIPTION:
; Solution: tells new packets from old ones, also after 65535.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Numbers:
  dw        65533, 65534, 65535, 1, 0, 2                        ; as they arrive
Numbers_End:
Form_New:
  db        "%5d is new", 10, 0                                 ; line for a new packet
Form_Old:
  db        "%5d comes too late", 10, 0                         ; line for an old packet

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Sorts out packets that come too late.
;
; @details After 65535 comes 0, because the number has 16 bits.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rbx, [Numbers]                                      ; begin with the first packet
  movzx     r12d, word [rbx]                                    ; load its number
  dec       r12d                                                ; the one before was the last one
.main_Next:
  movzx     r13d, word [rbx]                                    ; load the number of the packet
  mov       eax, r13d                                           ; copy it
  sub       eax, r12d                                           ; how far is it from the newest?
  cmp       ax, 0                                               ; only 16 bits, with a sign
  jle       .main_Late                                          ; branch if it is not newer
  mov       r12d, r13d                                          ; it is the newest one now
  lea       rcx, [Form_New]                                     ; load address of the line
  jmp       .main_Show                                          ; show it
.main_Late:
  lea       rcx, [Form_Old]                                     ; load address of the line
.main_Show:
  mov       edx, r13d                                           ; load the number
  call      printf                                              ; write the line
  add       rbx, 2                                              ; go to the next packet
  lea       rax, [Numbers_End]                                  ; load address behind the last one
  cmp       rbx, rax                                            ; compare both
  jb        .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
