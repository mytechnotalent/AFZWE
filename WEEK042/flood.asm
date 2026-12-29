;
; FILE: flood.asm
;
; DESCRIPTION:
; Solution: lets water flow through a room.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

WIDTH                         equ 11                            ; bytes in one row, with its end

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Map:
  db        "##########", 10                                    ; row 0
  db        "#...#....#", 10                                    ; row 1
  db        "#...#....#", 10                                    ; row 2
  db        "#...######", 10                                    ; row 3
  db        "#........#", 10                                    ; row 4
  db        "##########", 10                                    ; row 5
  db        0                                                   ; end of the map
Text:
  db        "%s", 0                                             ; the whole map

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Fills one place and all places that can be reached from it.
;
; @details The walls and the water stop it.
;
; @param   rbx  address of the map
; @param   ecx  place in the map
; @retval  None
;
Flood:
.Flood_Push_Registers:
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       r12d, ecx                                           ; keep the place
  cmp       byte [rbx+r12], '.'                                 ; is it free floor?
  jne       .Flood_Pop_Registers                                ; no, nothing to do
  mov       byte [rbx+r12], '~'                                 ; fill it
.Flood_Neighbors:
  lea       ecx, [r12-1]                                        ; the place to the left
  call      Flood                                               ; go there
  lea       ecx, [r12+1]                                        ; the place to the right
  call      Flood                                               ; go there
  lea       ecx, [r12-WIDTH]                                    ; the place above
  call      Flood                                               ; go there
  lea       ecx, [r12+WIDTH]                                    ; the place below
  call      Flood                                               ; go there
.Flood_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  ret                                                           ; return to caller

;
; @brief   Begins at one place and shows the map.
;
; @details The room at the upper right stays dry.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rbx, [Map]                                          ; load address of the map
  mov       ecx, WIDTH+1                                        ; row 1, column 1
  call      Flood                                               ; let the water flow
  lea       rcx, [Text]                                         ; load address of the line
  mov       rdx, rbx                                            ; load address of the map
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
