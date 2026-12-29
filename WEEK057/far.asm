;
; FILE: far.asm
;
; DESCRIPTION:
; Solution: draws the farthest thing first.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

COUNT                         equ 4                             ; how many things there are

struc Thing                                                     ; something in the room
.name:
  resq      1                                                   ; address of its name
.far:
  resd      1                                                   ; how far away it is
  alignb    16                                                  ; 4 empty bytes
endstruc

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Name_0:
  db        "wall", 0                                           ; name 0
Name_1:
  db        "barrel", 0                                         ; name 1
Name_2:
  db        "imp", 0                                            ; name 2
Name_3:
  db        "key", 0                                            ; name 3
Things:
  dq        Name_0                                              ; thing 0
  dd        40, 0                                               ; its distance, and 4 free bytes
  dq        Name_1                                              ; thing 1
  dd        15, 0                                               ; its distance, and 4 free bytes
  dq        Name_2                                              ; thing 2
  dd        70, 0                                               ; its distance, and 4 free bytes
  dq        Name_3                                              ; thing 3
  dd        25, 0                                               ; its distance, and 4 free bytes
Text:
  db        "%3d %s", 10, 0                                     ; line for one thing

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Sorts the things, the farthest one first.
;
; @details Neighbors in the wrong order are swapped. Four rounds are enough.
;
; @param   None
; @retval  None
;
Sort_Things:
.Sort_Things_Start:
  lea       rax, [Things]                                       ; load address of the list
  mov       r11d, COUNT                                         ; load the number of rounds
.Sort_Things_Round:
  xor       r10d, r10d                                          ; begin with thing 0
.Sort_Things_Next:
  mov       ecx, [rax+r10+Thing.far]                            ; load its distance
  cmp       ecx, [rax+r10+Thing_size+Thing.far]                 ; and the next
  jge       .Sort_Things_Skip                                   ; branch if the order is right
  movdqu    xmm0, [rax+r10]                                     ; load the whole thing
  movdqu    xmm1, [rax+r10+Thing_size]                          ; load its neighbor
  movdqu    [rax+r10], xmm1                                     ; swap them
  movdqu    [rax+r10+Thing_size], xmm0                          ; second half
.Sort_Things_Skip:
  add       r10d, Thing_size                                    ; go to the next thing
  cmp       r10d, (COUNT-1)*Thing_size                          ; compare with the last pair
  jl        .Sort_Things_Next                                   ; repeat for all pairs
  dec       r11d                                                ; one round less
  jnz       .Sort_Things_Round                                  ; repeat for all rounds
  ret                                                           ; return to caller

;
; @brief   Sorts four things by their distance and shows them.
;
; @details A whole struct is moved with one register of 16 bytes.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  call      Sort_Things                                         ; sort them
  xor       ebx, ebx                                            ; begin with thing 0
.main_Next:
  lea       rax, [Things]                                       ; load address of the list
  mov       edx, [rax+rbx+Thing.far]                            ; load the distance
  mov       r8, [rax+rbx+Thing.name]                            ; load the name
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
  add       ebx, Thing_size                                     ; go to the next thing
  cmp       ebx, 4*Thing_size                                   ; compare with the end
  jl        .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
