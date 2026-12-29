;
; FILE: walk.asm
;
; DESCRIPTION:
; Solution: walks through a room with four keys.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern getchar                                                  ; reads one letter
extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

WIDTH                         equ 10                            ; places in one row
HEIGHT                        equ 4                             ; number of rows

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws the room with the player in it.
;
; @details @ is the player, . is the floor.
;
; @param   ecx  column of the player
; @param   edx  row of the player
; @retval  None
;
Draw_Room:
.Draw_Room_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  push      r14                                                 ; push r14 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       r13d, ecx                                           ; keep the column
  mov       r14d, edx                                           ; keep the row
  mov       ebx, 0                                              ; begin with the first row
.Draw_Room_Row:
  mov       r12d, 0                                             ; begin with the first column
.Draw_Room_Column:
  mov       ecx, '.'                                            ; expect the floor
  cmp       ebx, r14d                                           ; is it the row of the player?
  jne       .Draw_Room_Draw                                     ; no, floor
  cmp       r12d, r13d                                          ; is it the column of the player?
  jne       .Draw_Room_Draw                                     ; no, floor
  mov       ecx, '@'                                            ; it is the player
.Draw_Room_Draw:
  call      putchar                                             ; draw one place
  inc       r12d                                                ; go to the next column
  cmp       r12d, WIDTH                                         ; compare with the width
  jl        .Draw_Room_Column                                   ; repeat for the whole row
  mov       ecx, 10                                             ; load the code for a new line
  call      putchar                                             ; end the row
  inc       ebx                                                 ; go to the next row
  cmp       ebx, HEIGHT                                         ; compare with the height
  jl        .Draw_Room_Row                                      ; repeat for all rows
.Draw_Room_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r14                                                 ; pop r14 from the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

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
; @brief   Moves the player with w, a, s and d until q.
;
; @details rbx is the column and r12 is the row.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ebx, 4                                              ; begin in the middle
  mov       r12d, 1                                             ; second row
.main_Draw:
  mov       ecx, ebx                                            ; load the column
  mov       edx, r12d                                           ; load the row
  call      Draw_Room                                           ; draw everything
.main_Read:
  call      getchar                                             ; read one letter
  cmp       eax, 'q'                                            ; quit?
  je        .main_Done                                          ; branch if it is
  cmp       eax, -1                                             ; is there no more input?
  je        .main_Done                                          ; branch if there is none
  cmp       eax, 'a'                                            ; left?
  je        .main_Left                                          ; branch if it is
  cmp       eax, 'd'                                            ; right?
  je        .main_Right                                         ; branch if it is
  cmp       eax, 'w'                                            ; up?
  je        .main_Up                                            ; branch if it is
  cmp       eax, 's'                                            ; down?
  je        .main_Down                                          ; branch if it is
  jmp       .main_Read                                          ; ignore everything else
.main_Left:
  dec       ebx                                                 ; one place to the left
  jmp       .main_Stay_Inside                                   ; go on
.main_Right:
  inc       ebx                                                 ; one place to the right
  jmp       .main_Stay_Inside                                   ; go on
.main_Up:
  dec       r12d                                                ; one row up
  jmp       .main_Stay_Inside                                   ; go on
.main_Down:
  inc       r12d                                                ; one row down
.main_Stay_Inside:
  mov       ecx, ebx                                            ; load the column
  mov       edx, 0                                              ; load the first column
  mov       r8d, WIDTH-1                                        ; load the last column
  call      Clamp                                               ; keep it inside
  mov       ebx, eax                                            ; keep the new column
  mov       ecx, r12d                                           ; load the row
  mov       edx, 0                                              ; load the first row
  mov       r8d, HEIGHT-1                                       ; load the last row
  call      Clamp                                               ; keep it inside
  mov       r12d, eax                                           ; keep the new row
  jmp       .main_Draw                                          ; draw the new picture
.main_Done:
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
