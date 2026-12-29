;
; FILE: walls.asm
;
; DESCRIPTION:
; Solution: the player can not walk through walls.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

WIDTH                         equ 12                            ; places in one row

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Map:
  db        "############"                                      ; row 0
  db        "#..........#"                                      ; row 1
  db        "#..##..#...#"                                      ; row 2
  db        "#..#...#...#"                                      ; row 3
  db        "#......#...#"                                      ; row 4
  db        "############"                                      ; row 5
Moves:
  db        "dddddsssddsaa", 0                                  ; what the player types
Text:
  db        "column %d, row %d", 10, 0                          ; line for the place

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Asks if a place of the map is a wall.
;
; @details Every row above has WIDTH places.
;
; @param   ecx  the column
; @param   edx  the row
; @retval  eax  1 for a wall, else 0
;
Is_Wall:
.Is_Wall_Load:
  imul      eax, edx, WIDTH                                     ; places in all rows above
  add       eax, ecx                                            ; add the column
  lea       r10, [Map]                                          ; load address of the map
  cmp       byte [r10+rax], '#'                                 ; is it a wall?
  sete      al                                                  ; 1 for yes, 0 for no
  movzx     eax, al                                             ; make it a dword
  ret                                                           ; return to caller

;
; @brief   Walks through the map with the letters of a text.
;
; @details rbx is the place in the text. r12d and r13d are the player, r14d and r15d the wish.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  push      r14                                                 ; push r14 to the stack
  push      r15                                                 ; push r15 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rbx, [Moves]                                        ; load address of the letters
  mov       r12d, 1                                             ; begin in column 1
  mov       r13d, 1                                             ; begin in row 1
.main_Next:
  movzx     eax, byte [rbx]                                     ; load one letter
  inc       rbx                                                 ; go to the next one
  mov       r14d, r12d                                          ; wish to stay in this column
  mov       r15d, r13d                                          ; wish to stay in this row
  cmp       eax, 0                                              ; is this the end?
  je        .main_Show                                          ; yes, stop
  cmp       eax, 'a'                                            ; left?
  je        .main_Left                                          ; branch if it is
  cmp       eax, 'd'                                            ; right?
  je        .main_Right                                         ; branch if it is
  cmp       eax, 'w'                                            ; up?
  je        .main_Up                                            ; branch if it is
.main_Down:
  inc       r15d                                                ; wish for the row below
  jmp       .main_Check                                         ; ask the map
.main_Left:
  dec       r14d                                                ; wish for the column before
  jmp       .main_Check                                         ; ask the map
.main_Right:
  inc       r14d                                                ; wish for the next column
  jmp       .main_Check                                         ; ask the map
.main_Up:
  dec       r15d                                                ; wish for the row above
.main_Check:
  mov       ecx, r14d                                           ; load the column
  mov       edx, r15d                                           ; load the row
  call      Is_Wall                                             ; is a wall there?
  cmp       eax, 0                                              ; is it free?
  jne       .main_Next                                          ; no, forget the wish
  mov       r12d, r14d                                          ; go to the column
  mov       r13d, r15d                                          ; go to the row
  jmp       .main_Next                                          ; read the next letter
.main_Show:
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, r12d                                           ; load the column
  mov       r8d, r13d                                           ; load the row
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       r15                                                 ; pop r15 from the stack
  pop       r14                                                 ; pop r14 from the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
