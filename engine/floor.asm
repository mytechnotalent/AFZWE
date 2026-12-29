;
; FILE: floor.asm
;
; DESCRIPTION:
; Cuts the map into simple pieces and draws floors and ceilings.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Corners                                                  ; corners of the shape to draw
extern Draw_Shape                                               ; draws the shape in Corners
extern Find_Part                                                ; finds one of the lumps of the map
extern Line_List                                                ; all lines of the map

global Find_Leaf                                                ; finds the piece at a place
global Find_Room                                                ; finds the room at a place
global Make_Floors                                              ; cuts the whole map into pieces
global Draw_Floors                                              ; draws all floors and ceilings

NODE_BYTES                    equ 28                            ; bytes of one cut in the file
EDGE_BYTES                    equ 12                            ; bytes of one edge in the file
LEAF_BIT                      equ 0x8000                        ; this bit marks a finished piece
MOST_LEAVES                   equ 8192                          ; room for pieces
MOST_POINTS                   equ 65536                         ; room for their points

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Name_Nodes:
  dq        "NODES"                                             ; lump with all cuts
Name_Leaves:
  dq        "SSECTORS"                                          ; lump with all pieces
Name_Edges:
  dq        "SEGS"                                              ; lump with the edges of the pieces
Huge:
  dd        40000.0                                             ; larger than any map
Flat_Size:
  dd        64.0                                                ; units of one floor picture

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Nodes:
  resq      1                                                   ; address of the cuts
Leaves:
  resq      1                                                   ; address of the pieces
Edges:
  resq      1                                                   ; address of the edges
Leaf_Count:
  resd      1                                                   ; number of pieces
Root:
  resd      1                                                   ; number of the first cut
Cut_X:
  resd      1                                                   ; a place on the cut, X
Cut_Y:
  resd      1                                                   ; a place on the cut, Y
Cut_Way_X:
  resd      1                                                   ; direction of the cut, X
Cut_Way_Y:
  resd      1                                                   ; direction of the cut, Y
Leaf_List:
  resb      MOST_LEAVES*Leaf_size                               ; all pieces of the floor
Floor_Points:
  resq      MOST_POINTS                                         ; X and Y of all their corners
Point_Count:
  resd      1                                                   ; number of points so far
This_Side:
  resd      1                                                   ; side of the current point

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Loads the cut of a node.
;
; @details Its first four words are a place and a direction.
;
; @param   ecx  number of the node
; @retval  rax  address of the node
;
Set_Cut:
.Set_Cut_Start:
  imul      eax, ecx, NODE_BYTES                                ; bytes before this node
  add       rax, [Nodes]                                        ; address of this node
  movsx     r10d, word [rax]                                    ; load X with its sign
  cvtsi2ss  xmm4, r10d                                          ; make it a float
  movss     [Cut_X], xmm4                                       ; store it
  movsx     r10d, word [rax+2]                                  ; load Y with its sign
  cvtsi2ss  xmm4, r10d                                          ; make it a float
  movss     [Cut_Y], xmm4                                       ; store it
  movsx     r10d, word [rax+4]                                  ; load the direction, X
  cvtsi2ss  xmm4, r10d                                          ; make it a float
  movss     [Cut_Way_X], xmm4                                   ; store it
  movsx     r10d, word [rax+6]                                  ; load the direction, Y
  cvtsi2ss  xmm4, r10d                                          ; make it a float
  movss     [Cut_Way_Y], xmm4                                   ; store it
  ret                                                           ; return to caller

;
; @brief   Says on which side of the cut a place is.
;
; @details It is a cross product. Above 0 is left, below 0 is right.
;
; @param   xmm0  X
; @param   xmm1  Y
; @retval  xmm0  the cross product
;
Side_Of_Cut:
.Side_Of_Cut_Start:
  subss     xmm0, [Cut_X]                                       ; way from the cut, X
  subss     xmm1, [Cut_Y]                                       ; way from the cut, Y
  mulss     xmm1, [Cut_Way_X]                                   ; X of the cut times Y
  mulss     xmm0, [Cut_Way_Y]                                   ; Y of the cut times X
  subss     xmm1, xmm0                                          ; the difference
  movaps    xmm0, xmm1                                          ; load the result
  ret                                                           ; return to caller

;
; @brief   Finds the piece at a place.
;
; @details At every node it goes to the side where the place is.
;
; @param   xmm0  X
; @param   xmm1  Y
; @retval  eax  number of the piece
;
Find_Leaf:
.Find_Leaf_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 48                                             ; reserve space on the stack
  movss     [rsp+32], xmm0                                      ; keep X
  movss     [rsp+36], xmm1                                      ; keep Y
  mov       ebx, [Root]                                         ; begin with the first cut
.Find_Leaf_Next:
  test      ebx, LEAF_BIT                                       ; is it a piece, not a cut?
  jnz       .Find_Leaf_Found                                    ; branch if it is
  mov       ecx, ebx                                            ; load the number
  call      Set_Cut                                             ; load its cut
  mov       rbx, rax                                            ; keep the node
  movss     xmm0, [rsp+32]                                      ; load X
  movss     xmm1, [rsp+36]                                      ; load Y
  call      Side_Of_Cut                                         ; on which side is it?
  xorps     xmm1, xmm1                                          ; load 0
  comiss    xmm0, xmm1                                          ; compare with 0
  ja        .Find_Leaf_Left                                     ; branch if it is left
  movzx     ebx, word [rbx+24]                                  ; go on at the right side
  jmp       .Find_Leaf_Next                                     ; repeat
.Find_Leaf_Left:
  movzx     ebx, word [rbx+26]                                  ; go on at the left side
  jmp       .Find_Leaf_Next                                     ; repeat
.Find_Leaf_Found:
  mov       eax, ebx                                            ; copy the number
  and       eax, LEAF_BIT-1                                     ; without the mark
.Find_Leaf_Pop_Registers:
  add       rsp, 48                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Finds the side of the map at an edge.
;
; @details An edge knows its line, and the line knows its sides.
;
; @param   rcx  address of the edge
; @retval  rax  address of the side, r10 address of the line
;
Find_Side:
.Find_Side_Start:
  movzx     eax, word [rcx+6]                                   ; load the number of the line
  imul      eax, eax, Line_size                                 ; bytes before this line
  mov       r10, [Line_List+List.items]                         ; load address of the lines
  add       r10, rax                                            ; address of this line
  mov       rax, [r10+Line.front]                               ; expect the right side
  cmp       word [rcx+8], 0                                     ; is that right?
  je        .Find_Side_Done                                     ; branch if it is
  mov       rax, [r10+Line.back]                                ; take the left side
.Find_Side_Done:
  ret                                                           ; return to caller

;
; @brief   Finds the room of a piece.
;
; @details Its first edge knows it.
;
; @param   ecx  number of the piece
; @retval  rax  address of the room
;
Leaf_Room:
.Leaf_Room_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       r10, [Leaves]                                       ; load address of the pieces
  movzx     eax, word [r10+rcx*4+2]                             ; load the number of its first edge
  imul      eax, eax, EDGE_BYTES                                ; bytes before this edge
  mov       rcx, [Edges]                                        ; load address of the edges
  add       rcx, rax                                            ; address of this edge
  call      Find_Side                                           ; find its side
  mov       rax, [rax+Side.sector]                              ; load the room
.Leaf_Room_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Finds the room at a place.
;
; @details That is quick, even in a very large map.
;
; @param   xmm0  X
; @param   xmm1  Y
; @retval  rax  address of the room
;
Find_Room:
.Find_Room_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  call      Find_Leaf                                           ; which piece is there?
  mov       ecx, eax                                            ; load its number
  call      Leaf_Room                                           ; and which room?
.Find_Room_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Adds a point to a shape.
;
; @details A shape that is full stays as it is.
;
; @param   rcx  address of the shape
; @param   xmm0  X
; @param   xmm1  Y
; @retval  None
;
Add_Point:
.Add_Point_Start:
  mov       eax, [rcx+Shape.count]                              ; load the number of points
  cmp       eax, MOST_CORNERS                                   ; compare with the room
  jae       .Add_Point_Done                                     ; branch if it is full
  movss     [rcx+Shape.points+rax*8], xmm0                      ; store X
  movss     [rcx+Shape.points+rax*8+4], xmm1                    ; store Y
  inc       dword [rcx+Shape.count]                             ; one more point
.Add_Point_Done:
  ret                                                           ; return to caller

;
; @brief   Keeps what is right of the cut.
;
; @details Where an edge crosses the cut, a new point appears.
;
; @param   rcx  address of the shape
; @param   rdx  address of the result
; @retval  None
;
Cut_Shape:
.Cut_Shape_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  push      r14                                                 ; push r14 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the shape
  mov       r12, rdx                                            ; keep the result
  mov       dword [r12+Shape.count], 0                          ; the result is empty
  mov       r13d, [rbx+Shape.count]                             ; load the number of points
  test      r13d, r13d                                          ; are there any?
  jz        .Cut_Shape_Pop_Registers                            ; branch if not
  xor       r14d, r14d                                          ; begin with point 0
.Cut_Shape_Next:
  movss     xmm0, [rbx+Shape.points+r14*8]                      ; load X of this point
  movss     xmm1, [rbx+Shape.points+r14*8+4]                    ; load Y of this point
  call      Side_Of_Cut                                         ; on which side is it?
  movss     [This_Side], xmm0                                   ; keep the answer
  xorps     xmm1, xmm1                                          ; load 0
  comiss    xmm0, xmm1                                          ; compare with 0
  ja        .Cut_Shape_Other                                    ; branch if it is left
  mov       rcx, r12                                            ; load the result
  movss     xmm0, [rbx+Shape.points+r14*8]                      ; load X of this point
  movss     xmm1, [rbx+Shape.points+r14*8+4]                    ; load Y of this point
  call      Add_Point                                           ; it stays
.Cut_Shape_Other:
  lea       eax, [r14+1]                                        ; number of the next point
  xor       r10d, r10d                                          ; after the last one comes 0
  cmp       eax, r13d                                           ; is there a next one?
  cmovae    eax, r10d                                           ; if not, take the first one
  movss     xmm0, [rbx+Shape.points+rax*8]                      ; load X of the next point
  movss     xmm1, [rbx+Shape.points+rax*8+4]                    ; load Y of the next point
  movss     xmm4, xmm0                                          ; keep X
  movss     xmm5, xmm1                                          ; keep Y
  call      Side_Of_Cut                                         ; on which side is it?
  movss     xmm2, [This_Side]                                   ; load the first answer
  movaps    xmm3, xmm2                                          ; copy it
  mulss     xmm3, xmm0                                          ; both together
  xorps     xmm1, xmm1                                          ; load 0
  comiss    xmm3, xmm1                                          ; are the signs different?
  jae       .Cut_Shape_Skip                                     ; branch if not
  movaps    xmm3, xmm2                                          ; copy the first answer
  subss     xmm3, xmm0                                          ; the whole way
  divss     xmm2, xmm3                                          ; the part up to the cut
  movss     xmm0, [rbx+Shape.points+r14*8]                      ; load X of this point
  subss     xmm4, xmm0                                          ; way to the next one
  mulss     xmm4, xmm2                                          ; only up to the cut
  addss     xmm0, xmm4                                          ; X of the new point
  movss     xmm1, [rbx+Shape.points+r14*8+4]                    ; load Y of this point
  subss     xmm5, xmm1                                          ; way to the next one
  mulss     xmm5, xmm2                                          ; only up to the cut
  addss     xmm1, xmm5                                          ; Y of the new point
  mov       rcx, r12                                            ; load the result
  call      Add_Point                                           ; add the new point
.Cut_Shape_Skip:
  inc       r14d                                                ; go to the next point
  cmp       r14d, r13d                                          ; compare with the number of points
  jb        .Cut_Shape_Next                                     ; repeat for all
.Cut_Shape_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r14                                                 ; pop r14 from the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Makes the line of an edge the cut.
;
; @details The room of the edge is on the right side.
;
; @param   rcx  address of the edge
; @retval  None
;
Cut_Edge:
.Cut_Edge_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the edge
  call      Find_Side                                           ; r10 is the line now
  movss     xmm0, [r10+Line.x1]                                 ; load the start, X
  movss     [Cut_X], xmm0                                       ; the cut goes through it
  movss     xmm1, [r10+Line.y1]                                 ; load the start, Y
  movss     [Cut_Y], xmm1                                       ; the cut goes through it
  movss     xmm2, [r10+Line.x2]                                 ; load the end, X
  subss     xmm2, xmm0                                          ; direction, X
  movss     xmm3, [r10+Line.y2]                                 ; load the end, Y
  subss     xmm3, xmm1                                          ; direction, Y
  cmp       word [rbx+8], 0                                     ; is it the right side?
  je        .Cut_Edge_Store                                     ; branch if it is
  xorps     xmm0, xmm0                                          ; load 0
  xorps     xmm1, xmm1                                          ; load 0
  subss     xmm0, xmm2                                          ; the other way round, X
  subss     xmm1, xmm3                                          ; the other way round, Y
  movaps    xmm2, xmm0                                          ; back into its place
  movaps    xmm3, xmm1                                          ; back into its place
.Cut_Edge_Store:
  movss     [Cut_Way_X], xmm2                                   ; store the direction, X
  movss     [Cut_Way_Y], xmm3                                   ; store the direction, Y
.Cut_Edge_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Copies a shape.
;
; @details Only the points that exist are copied.
;
; @param   rcx  address of the shape
; @param   rdx  address of the copy
; @retval  None
;
Copy_Shape:
.Copy_Shape_Start:
  mov       r10d, [rcx+Shape.count]                             ; load the number of points
  mov       rax, [rcx]                                          ; load the number again
  mov       [rdx], rax                                          ; store it in the copy
.Copy_Shape_Next:
  dec       r10d                                                ; count down
  js        .Copy_Shape_Done                                    ; branch after point 0
  mov       rax, [rcx+Shape.points+r10*8]                       ; load X and Y at once
  mov       [rdx+Shape.points+r10*8], rax                       ; store both
  jmp       .Copy_Shape_Next                                    ; repeat
.Copy_Shape_Done:
  ret                                                           ; return to caller

;
; @brief   Stores one finished piece of the floor.
;
; @details Its own edges cut off what is too much.
;
; @param   ecx  number of the piece
; @param   rdx  address of the shape
; @retval  None
;
Keep_Leaf:
.Keep_Leaf_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  push      r14                                                 ; push r14 to the stack
  push      r15                                                 ; push r15 to the stack
  sub       rsp, 368                                            ; reserve space on the stack
  mov       ebx, ecx                                            ; keep the number
  mov       r12, rdx                                            ; keep the shape
  mov       r10, [Leaves]                                       ; load address of the pieces
  movzx     r13d, word [r10+rbx*4]                              ; load the number of its edges
  movzx     eax, word [r10+rbx*4+2]                             ; load the number of the first one
  imul      eax, eax, EDGE_BYTES                                ; bytes before it
  mov       r14, [Edges]                                        ; load address of the edges
  add       r14, rax                                            ; address of the first one
  lea       r15, [rsp+32]                                       ; room for a second shape
.Keep_Leaf_Edge:
  mov       rcx, r14                                            ; load the edge
  call      Cut_Edge                                            ; its line is the cut
  mov       rcx, r12                                            ; load the shape
  mov       rdx, r15                                            ; load the result
  call      Cut_Shape                                           ; cut it
  mov       rcx, r15                                            ; load the result
  mov       rdx, r12                                            ; load the shape
  call      Copy_Shape                                          ; the result is the new shape
  add       r14, EDGE_BYTES                                     ; go to the next edge
  dec       r13d                                                ; one less to do
  jnz       .Keep_Leaf_Edge                                     ; repeat for all
  mov       ecx, ebx                                            ; load the number
  call      Leaf_Room                                           ; which room is it?
  shl       rbx, 4                                              ; 16 bytes for each piece
  lea       r10, [Leaf_List]                                    ; load address of the list
  add       rbx, r10                                            ; address of this piece
  mov       [rbx+Leaf.sector], rax                              ; store the room
  mov       eax, [r12+Shape.count]                              ; load the number of points
  mov       ecx, [Point_Count]                                  ; load the number of all points
  lea       r11d, [rax+rcx]                                     ; with the new ones
  cmp       r11d, MOST_POINTS                                   ; compare with the room
  ja        .Keep_Leaf_Pop_Registers                            ; branch if there is none
  mov       [rbx+Leaf.count], eax                               ; store the number of points
  mov       [rbx+Leaf.first], ecx                               ; store the number of the first one
  mov       [Point_Count], r11d                                 ; all of them are used
  lea       r11, [Floor_Points]                                 ; load address of all points
  lea       r11, [r11+rcx*8]                                    ; address of the first new one
.Keep_Leaf_Point:
  dec       eax                                                 ; count down
  js        .Keep_Leaf_Pop_Registers                            ; branch after point 0
  mov       r10, [r12+Shape.points+rax*8]                       ; load X and Y at once
  mov       [r11+rax*8], r10                                    ; store both
  jmp       .Keep_Leaf_Point                                    ; repeat
.Keep_Leaf_Pop_Registers:
  add       rsp, 368                                            ; release the stack
  pop       r15                                                 ; pop r15 from the stack
  pop       r14                                                 ; pop r14 from the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Cuts a shape until only simple pieces are left.
;
; @details It calls itself, once for each side of the cut.
;
; @param   ecx  number of the node or piece
; @param   rdx  address of the shape
; @retval  None
;
Cut_Node:
.Cut_Node_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 368                                            ; reserve space on the stack
  mov       ebx, ecx                                            ; keep the number
  mov       r12, rdx                                            ; keep the shape
  lea       r13, [rsp+32]                                       ; room for one half
  test      ebx, LEAF_BIT                                       ; is it a finished piece?
  jz        .Cut_Node_Right                                     ; branch if not
  and       ecx, LEAF_BIT-1                                     ; without the mark
  cmp       ecx, MOST_LEAVES                                    ; is there room for it?
  jae       .Cut_Node_Pop_Registers                             ; branch if not
  call      Keep_Leaf                                           ; store it, the shape is in rdx
  jmp       .Cut_Node_Pop_Registers                             ; done
.Cut_Node_Right:
  call      Set_Cut                                             ; load the cut
  mov       rcx, r12                                            ; load the shape
  mov       rdx, r13                                            ; load the room for one half
  call      Cut_Shape                                           ; keep the right half
  imul      eax, ebx, NODE_BYTES                                ; bytes before this node
  add       rax, [Nodes]                                        ; address of this node
  movzx     ecx, word [rax+24]                                  ; load what is on the right side
  mov       rdx, r13                                            ; load the right half
  call      Cut_Node                                            ; cut it further
.Cut_Node_Left:
  mov       ecx, ebx                                            ; load the number again
  call      Set_Cut                                             ; others have changed the cut
  xorps     xmm0, xmm0                                          ; load 0
  subss     xmm0, [Cut_Way_X]                                   ; turn the cut round, X
  movss     [Cut_Way_X], xmm0                                   ; now left is right
  xorps     xmm0, xmm0                                          ; load 0
  subss     xmm0, [Cut_Way_Y]                                   ; turn the cut round, Y
  movss     [Cut_Way_Y], xmm0                                   ; now left is right
  mov       rcx, r12                                            ; load the shape
  mov       rdx, r13                                            ; load the room for one half
  call      Cut_Shape                                           ; keep the left half
  imul      eax, ebx, NODE_BYTES                                ; bytes before this node
  add       rax, [Nodes]                                        ; address of this node
  movzx     ecx, word [rax+26]                                  ; load what is on the left side
  mov       rdx, r13                                            ; load the left half
  call      Cut_Node                                            ; cut it further
.Cut_Node_Pop_Registers:
  add       rsp, 368                                            ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Cuts the whole map into pieces.
;
; @details Call it once after Load_Map. The editor has made the cuts.
;
; @param   None
; @retval  eax  1 if it worked, else 0
;
Make_Floors:
.Make_Floors_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 368                                            ; reserve space on the stack
  lea       rbx, [rsp+32]                                       ; room for the first shape
  mov       dword [Point_Count], 0                              ; no points yet
  mov       rcx, [Name_Edges]                                   ; load the name
  call      Find_Part                                           ; find the edges
  test      rax, rax                                            ; are they there?
  jz        .Make_Floors_Pop_Registers                          ; branch if not, eax is 0
  mov       r10, [rax+Lump.address]                             ; load the address
  mov       [Edges], r10                                        ; store it
  mov       rcx, [Name_Leaves]                                  ; load the name
  call      Find_Part                                           ; find the pieces
  test      rax, rax                                            ; are they there?
  jz        .Make_Floors_Pop_Registers                          ; branch if not, eax is 0
  mov       r10, [rax+Lump.address]                             ; load the address
  mov       [Leaves], r10                                       ; store it
  mov       eax, [rax+Lump.size]                                ; load the number of bytes
  shr       eax, 2                                              ; four bytes for each piece
  jz        .Make_Floors_Pop_Registers                          ; branch if there are none
  mov       [Leaf_Count], eax                                   ; store the number
  mov       rcx, [Name_Nodes]                                   ; load the name
  call      Find_Part                                           ; find the cuts
  test      rax, rax                                            ; are they there?
  jz        .Make_Floors_Pop_Registers                          ; branch if not, eax is 0
  mov       r10, [rax+Lump.address]                             ; load the address
  mov       [Nodes], r10                                        ; store it
  mov       eax, [rax+Lump.size]                                ; load the number of bytes
  xor       edx, edx                                            ; div needs edx
  mov       r10d, NODE_BYTES                                    ; load the bytes of one cut
  div       r10d                                                ; how many cuts are that?
  mov       ecx, LEAF_BIT                                       ; expect only one piece, number 0
  test      eax, eax                                            ; is there a cut?
  jz        .Make_Floors_Root                                   ; branch if not
  lea       ecx, [rax-1]                                        ; the last cut is the first one
.Make_Floors_Root:
  mov       [Root], ecx                                         ; store its number
  movss     xmm0, [Huge]                                        ; load a large number
  xorps     xmm1, xmm1                                          ; load 0
  subss     xmm1, xmm0                                          ; the same below zero
  mov       dword [rbx+Shape.count], 4                          ; a square around everything
  movss     [rbx+Shape.points], xmm1                            ; corner 0 is in the west
  movss     [rbx+Shape.points+4], xmm1                          ; and in the south
  movss     [rbx+Shape.points+8], xmm1                          ; corner 1 is in the west
  movss     [rbx+Shape.points+12], xmm0                         ; and in the north
  movss     [rbx+Shape.points+16], xmm0                         ; corner 2 is in the east
  movss     [rbx+Shape.points+20], xmm0                         ; and in the north
  movss     [rbx+Shape.points+24], xmm0                         ; corner 3 is in the east
  movss     [rbx+Shape.points+28], xmm1                         ; and in the south
  mov       rdx, rbx                                            ; load the square
  call      Cut_Node                                            ; cut it into pieces
  mov       eax, 1                                              ; it worked
.Make_Floors_Pop_Registers:
  add       rsp, 368                                            ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Draws one floor or ceiling of a piece.
;
; @details The pictures lie on the map like tiles, every 64 units.
;
; @param   rcx  address of the piece
; @param   rdx  address of the height
; @param   r8d  number of the picture
; @retval  None
;
Draw_Level:
.Draw_Level_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       eax, [rcx+Leaf.count]                               ; load the number of points
  mov       r10d, [rcx+Leaf.first]                              ; load the number of the first one
  lea       r11, [Floor_Points]                                 ; load address of all points
  lea       r10, [r11+r10*8]                                    ; address of the first one
  lea       r11, [Corners]                                      ; load address of the shape
  movss     xmm2, [rdx]                                         ; load the height
  movss     xmm3, [Flat_Size]                                   ; load the size of a tile
.Draw_Level_Next:
  dec       eax                                                 ; count down
  js        .Draw_Level_Draw                                    ; branch after point 0
  movss     xmm0, [r10]                                         ; load X
  movss     [r11+Corner.x], xmm0                                ; store it
  divss     xmm0, xmm3                                          ; as a number of tiles
  movss     [r11+Corner.u], xmm0                                ; store the place across
  movss     xmm1, [r10+4]                                       ; load Y
  movss     [r11+Corner.y], xmm1                                ; store it
  xorps     xmm4, xmm4                                          ; load 0
  subss     xmm4, xmm1                                          ; pictures count down, the map up
  divss     xmm4, xmm3                                          ; as a number of tiles
  movss     [r11+Corner.v], xmm4                                ; store the place down
  movss     [r11+Corner.z], xmm2                                ; store the height
  add       r10, 8                                              ; go to the next point
  add       r11, Corner_size                                    ; go to the next corner
  jmp       .Draw_Level_Next                                    ; repeat
.Draw_Level_Draw:
  mov       edx, [rcx+Leaf.count]                               ; load the number of corners
  mov       r10, [rcx+Leaf.sector]                              ; load the room
  mov       ecx, r8d                                            ; load the picture
  mov       r8d, [r10+Sector.light]                             ; load the light
  call      Draw_Shape                                          ; draw it
.Draw_Level_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Draws all floors and ceilings.
;
; @details The heights come from the rooms, so doors and lifts just work.
;
; @param   None
; @retval  None
;
Draw_Floors:
.Draw_Floors_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rbx, [Leaf_List]                                    ; begin with the first piece
  mov       r12d, [Leaf_Count]                                  ; load the number of pieces
  test      r12d, r12d                                          ; are there any?
  jz        .Draw_Floors_Pop_Registers                          ; branch if not
.Draw_Floors_Next:
  mov       r10, [rbx+Leaf.sector]                              ; load the room
  mov       rcx, rbx                                            ; load the piece
  lea       rdx, [r10+Sector.floor]                             ; load address of the height
  mov       r8d, [r10+Sector.floor_picture]                     ; load the picture
  call      Draw_Level                                          ; draw the floor
  mov       r10, [rbx+Leaf.sector]                              ; load the room
  mov       rcx, rbx                                            ; load the piece
  lea       rdx, [r10+Sector.ceiling]                           ; load address of the height
  mov       r8d, [r10+Sector.ceiling_picture]                   ; load the picture
  call      Draw_Level                                          ; draw the ceiling
  add       rbx, Leaf_size                                      ; go to the next piece
  dec       r12d                                                ; one less to do
  jnz       .Draw_Floors_Next                                   ; repeat for all
.Draw_Floors_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller
