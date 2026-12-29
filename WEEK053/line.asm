;
; FILE: line.asm
;
; DESCRIPTION:
; A tiny heap that only moves on.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

SIZE                          equ 256                           ; bytes of the big block

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Used:
  dd        0                                                   ; bytes that are used already
Text:
  db        "%3d bytes: place %d", 10, 0                        ; line for one room

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
  alignb    16                                                  ; begin at a multiple of 16
Block:
  resb      SIZE                                                ; the big block

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Gives a room from the big block.
;
; @details It only moves one address on. Every room begins at a multiple of 16.
;
; @param   ecx  how many bytes
; @retval  rax  address of the room, or 0 if the block is full
;
Give:
.Give_Round:
  lea       eax, [rcx+15]                                       ; expect a rest
  and       eax, ~15                                            ; round up to a multiple of 16
  mov       r10d, [Used]                                        ; load how much is used
  add       eax, r10d                                           ; add the new room
  cmp       eax, SIZE                                           ; does it fit?
  ja        .Give_Full                                          ; no, the block is full
  mov       [Used], eax                                         ; keep the new end
  lea       rax, [Block]                                        ; load address of the block
  add       rax, r10                                            ; the room begins at the old end
  ret                                                           ; return to caller
.Give_Full:
  xor       eax, eax                                            ; there is no room
  ret                                                           ; return to caller

;
; @brief   Asks for a room and shows where it lies.
;
; @details -1 means that there was none.
;
; @param   ecx  how many bytes
; @retval  rax  address of the room
;
Show_Room:
.Show_Room_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ebx, ecx                                            ; keep the size
  call      Give                                                ; ask for a room
  mov       r12, rax                                            ; keep the address
  mov       r8d, -1                                             ; expect that there is none
  cmp       r12, 0                                              ; is there one?
  je        .Show_Room_Show                                     ; no, show it
  lea       r10, [Block]                                        ; load address of the block
  sub       rax, r10                                            ; how far is it from the start?
  mov       r8d, eax                                            ; load the place
.Show_Room_Show:
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, ebx                                            ; load the size
  call      printf                                              ; show it
  mov       rax, r12                                            ; load the address
.Show_Room_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Asks for four rooms.
;
; @details The last wish is too large for the rest.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ecx, 10                                             ; load the size
  call      Show_Room                                           ; ask for a room
  mov       ecx, 40                                             ; load the size
  call      Show_Room                                           ; ask for a room
  mov       ecx, 100                                            ; load the size
  call      Show_Room                                           ; ask for a room
  mov       ecx, 200                                            ; load the size
  call      Show_Room                                           ; ask for a room
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
