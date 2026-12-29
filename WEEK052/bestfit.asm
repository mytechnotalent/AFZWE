;
; FILE: bestfit.asm
;
; DESCRIPTION:
; An allocator that takes the smallest piece that is large enough.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 27, 2026
; UPDATE DATE: December 27, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen
extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

SIZE                          equ 256                           ; bytes of the big block
SMALLEST                      equ 32                            ; smallest piece worth a cut

struc Piece                                                     ; header in front of every room
.size:
  resq      1                                                   ; bytes, together with the header
.free:
  resq      1                                                   ; 1 if nobody uses it
endstruc

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Form:
  db        "[%d%c] ", 0                                        ; one piece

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
; @brief   Makes one free piece out of the whole block.
;
; @details It must run before the first room is given.
;
; @param   None
; @retval  None
;
Start_Heap:
.Start_Heap_Write:
  lea       rax, [Block]                                        ; load address of the block
  mov       qword [rax+Piece.size], SIZE                        ; it has all bytes
  mov       qword [rax+Piece.free], 1                           ; nobody uses it
  ret                                                           ; return to caller

;
; @brief   Searches the smallest free piece that is large enough.
;
; @details It must look at all pieces before it can decide.
;
; @param   ecx  how many bytes
; @retval  rax  address of the room, or 0 if there is none
;
Give:
.Give_Start:
  lea       r10d, [rcx+Piece_size+15]                           ; add the header and a rest
  and       r10d, ~15                                           ; round to a multiple of 16
  lea       rax, [Block]                                        ; begin with the first piece
  lea       r11, [Block+SIZE]                                   ; load address behind the block
  xor       r8d, r8d                                            ; no piece is found yet
.Give_Look:
  cmp       qword [rax+Piece.free], 0                           ; does somebody use it?
  je        .Give_Next                                          ; yes, go on
  cmp       [rax+Piece.size], r10                               ; is it large enough?
  jb        .Give_Next                                          ; no, go on
  cmp       r8, 0                                               ; is it the first one we find?
  je        .Give_Better                                        ; yes, keep it
  mov       r9, [r8+Piece.size]                                 ; load the size of the best one
  cmp       [rax+Piece.size], r9                                ; is this one smaller?
  jae       .Give_Next                                          ; no, go on
.Give_Better:
  mov       r8, rax                                             ; it is the best one so far
.Give_Next:
  add       rax, [rax+Piece.size]                               ; go to the next piece
  cmp       rax, r11                                            ; is this the end?
  jb        .Give_Look                                          ; no, look at it
  mov       rax, r8                                             ; load the best one
  cmp       rax, 0                                              ; did we find one?
  jne       .Give_Found                                         ; yes, take it
  ret                                                           ; return to caller
.Give_Found:
  mov       r11, [rax+Piece.size]                               ; load its size
  sub       r11, r10                                            ; how much is left over?
  cmp       r11, SMALLEST                                       ; is it worth a cut?
  jb        .Give_Take                                          ; no, take all of it
  mov       [rax+Piece.size], r10                               ; the first part is the room
  mov       [rax+r10+Piece.size], r11                           ; the second part is a new piece
  mov       qword [rax+r10+Piece.free], 1                       ; nobody uses it
.Give_Take:
  mov       qword [rax+Piece.free], 0                           ; the piece is used now
  add       rax, Piece_size                                     ; the room begins behind the header
  ret                                                           ; return to caller

;
; @brief   Makes a piece free and glues free neighbors together.
;
; @details It walks through the block once.
;
; @param   rcx  address of the room
; @retval  None
;
Take_Back:
.Take_Back_Free:
  mov       qword [rcx-Piece_size+Piece.free], 1                ; nobody uses it any more
  lea       rax, [Block]                                        ; begin with the first piece
  lea       r11, [Block+SIZE]                                   ; load address behind the block
.Take_Back_Look:
  mov       r10, rax                                            ; copy the address
  add       r10, [rax+Piece.size]                               ; here begins the next piece
  cmp       r10, r11                                            ; is there none?
  jae       .Take_Back_Done                                     ; then stop
  cmp       qword [rax+Piece.free], 0                           ; is the first one used?
  je        .Take_Back_Next                                     ; yes, go on
  cmp       qword [r10+Piece.free], 0                           ; is the second one used?
  je        .Take_Back_Next                                     ; yes, go on
  mov       r10, [r10+Piece.size]                               ; load the size of the second one
  add       [rax+Piece.size], r10                               ; the first one takes it
  jmp       .Take_Back_Look                                     ; look at the same piece again
.Take_Back_Next:
  mov       rax, r10                                            ; go to the next piece
  jmp       .Take_Back_Look                                     ; look at it
.Take_Back_Done:
  ret                                                           ; return to caller

;
; @brief   Shows the size of all pieces and who is free.
;
; @details It walks from header to header.
;
; @param   None
; @retval  None
;
Show_Pieces:
.Show_Pieces_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rbx, [Block]                                        ; begin with the first piece
.Show_Pieces_Next:
  mov       rdx, [rbx+Piece.size]                               ; load the size
  mov       eax, '-'                                            ; expect a free piece
  mov       r10d, '#'                                           ; and this for a used one
  cmp       qword [rbx+Piece.free], 0                           ; is it used?
  cmove     eax, r10d                                           ; yes, take the other letter
  lea       rcx, [Form]                                         ; load address of the line
  mov       r8d, eax                                            ; load the letter
  call      printf                                              ; show it
  add       rbx, [rbx+Piece.size]                               ; go to the next piece
  lea       rax, [Block+SIZE]                                   ; load address behind the block
  cmp       rbx, rax                                            ; compare both
  jb        .Show_Pieces_Next                                   ; repeat for all
  mov       ecx, 10                                             ; load the letter
  call      putchar                                             ; end the line
.Show_Pieces_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Makes a large and a small hole and asks for a small room.
;
; @details The small room goes into the small hole, so the large one stays.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  call      Start_Heap                                          ; begin with one free piece
  mov       ecx, 100                                            ; load the size
  call      Give                                                ; ask for a large room
  mov       rbx, rax                                            ; keep it
  mov       ecx, 16                                             ; load the size
  call      Give                                                ; a small one between them
  mov       ecx, 48                                             ; load the size
  call      Give                                                ; ask for a middle room
  mov       r12, rax                                            ; keep it
  mov       ecx, 16                                             ; load the size
  call      Give                                                ; a small one at the end
  call      Show_Pieces                                         ; show all pieces
  mov       rcx, rbx                                            ; load the large room
  call      Take_Back                                           ; give it back
  mov       rcx, r12                                            ; load the middle room
  call      Take_Back                                           ; give it back
  call      Show_Pieces                                         ; show both holes
  mov       ecx, 40                                             ; load the size
  call      Give                                                ; ask for a room again
  call      Show_Pieces                                         ; which hole did it take?
  mov       ecx, 100                                            ; load the size
  call      Give                                                ; ask for a large room
  call      Show_Pieces                                         ; show all pieces
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
