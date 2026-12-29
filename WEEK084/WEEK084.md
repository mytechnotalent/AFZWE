# Week 84: Floors and Ceilings: The Shape of a Leaf and Drawing It

***

**LEGAL DISCLAIMER:**
The information, tools, and code provided in this repository and course are strictly for educational, research, and defensive purposes only.

You are explicitly prohibited from using any materials contained herein to access, test, modify, or exploit any device, network, or system that you do not own 100% or for which you do not have explicit, documented, and legally binding authorization to interact with.

By using this repository and course, you acknowledge and agree that:

1. Any illegal, unauthorized, or malicious use of this information is solely your responsibility.
2. The author(s) and contributor(s) of this repository and course shall not be held liable for any damages, legal repercussions, criminal charges, or unauthorized actions resulting from the use, misuse, or abuse of the contents herein.
3. You will comply with all applicable local, state, national, and international laws regarding cybersecurity and computer fraud.

**IF YOU DO NOT AGREE WITH THESE TERMS, DO NOT USE THIS REPOSITORY AND COURSE.**

***

## What You'll Learn This Week

By the end of this tutorial, you will be able to:

- Say what convex means, and why the card needs it
- Read a tree of cuts
- Cut a shape along a line
- Ask in which room you are, and get the answer in a few steps

This week belongs to **Chapter 58: Floors and ceilings** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the second half of the chapter.

## Review from Week 83

Last week was about *Floors and Ceilings: Convex Shapes and the Tree of Cuts*. You should be able to explain these sentences in your own words:

- Convex means that no corner points inwards
- Convex shapes are easy to cut into triangles
- The nodes of a map are a tree of cuts
- Follow the tree, and you know in which room you are

---

## Part 1: The shape of a leaf

Now the floors. The map tells us the edges of a leaf, but not all of them! Only where a real line of the map runs, there is an entry in `SEGS`. Where the node builder has cut through the middle of a room, nothing is written down.

But we know the cuts. So we do the same as the node builder:

1. Begin with a square that is larger than any map.
2. At each node, cut it in two. The right half goes to the right child, the left half to the left child.
3. At a leaf, cut off with its own edges what is still too much.

What is left is exactly the shape of the floor.

### Cutting a shape

How do you cut a shape along a line? Go around it, from corner to corner. For each corner ask on which side it is. And if one corner is on this side and the next one on the other side, then **the edge between them crosses the cut**. There a new corner appears:

![Figure](img/WEEK084-FIG01.svg)

*Two corners stay, two go, and two red ones are new.*

Where exactly is the new corner? The cross product isn’t only a sign. Its size says **how far** the corner is from the cut. If one corner is 30 on this side and the other one 90 on that side, the cut is at 30 / (30 + 90) = one quarter of the way. You used the same idea in chapter 53 to cut at the near end.

**`engine/floor.asm`**

```nasm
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
```

A convex shape has a nice property: if you cut it, both halves are convex again. So we never have to check that.

### A function that calls itself

A tree wants recursion. `Cut_Node` cuts the shape, calls itself for the right half, and then for the left half. At a leaf it ends:

**`engine/floor.asm`**

```nasm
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
```

Every call needs a shape of its own. Where does it live? **On the stack!** Look at the first lines of `Cut_Node`: it reserves 368 bytes, room for one `Shape` with 40 corners. While the function works on the right half, its own numbers and its own shape wait below. This is just what the stack is made for, and what no other place could do so simply.

All this happens only once, when the map is loaded. The finished shapes lie in the table `Floor_Points`.

---

## Part 2: Drawing them

Now it is easy. For each leaf, take its corners and add the height of the floor, and once more with the height of the ceiling. And `u` and `v`? For floors, the pictures lie on the map like tiles, one every 64 units, always at the same place. So `u` is X / 64, and `v` is −Y / 64:

**`engine/floor.asm`**

```nasm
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
```

The heights come from the sector, in every picture. So a lift just works, as the doors did.

![rooms](rooms.png)

*No more holes. This is a real place.*

---

## Part 3: The code of this lesson

**`engine/floor.asm`**

```nasm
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
```

The program is nearly the same as in the last chapter:

**`WEEK084/rooms.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Close_Screen                                             ; closes the window
extern Draw_Floors                                              ; draws all floors and ceilings
extern Draw_Walls                                               ; draws all walls of the map
extern Eye                                                      ; where the player looks from
extern Eye_Angle                                                ; where the player looks
extern IsKeyDown                                                ; asks if a key is held down
extern Load_Colors                                              ; loads the 256 colors of the game
extern Load_Map                                                 ; loads all lists of a map
extern Load_Pictures                                            ; loads all pictures of the map
extern Make_Floors                                              ; cuts the whole map into pieces
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Set_View                                                 ; finds the three arrows of the eye
extern Show_Picture                                             ; shows the finished picture
extern Start_View                                               ; lets the card draw the view
extern Step                                                     ; seconds since the last picture
extern Stop_View                                                ; goes back to flat drawing
extern To_Front                                                 ; arrow in front of the eye

global main                                                     ; let the linker see main

KEY_RIGHT                     equ 262                           ; number of the key
KEY_LEFT                      equ 263                           ; number of the key
KEY_UP                        equ 265                           ; number of the key

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Rooms", 0                                          ; title of the window
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; colors, things and sounds
File_Pictures:
  db        "../wads/otex.wad", 0                               ; pictures for walls and floors
File_Map:
  db        "../wads/book.wad", 0                               ; our map
Name_Of_Map:
  db        "MAP01", 0                                          ; name of the map
Start_Eye:
  dd        600.0, 60.0, 56.0                                   ; X, Y and height
  dd        35.0                                                ; degrees where it looks
Turn_Speed:
  dd        90.0                                                ; degrees in one second
Fly_Speed:
  dd        200.0                                               ; units in one second

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Flies through the finished rooms.
;
; @details Walls, floors and ceilings come from the map alone.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 56                                             ; reserve space on the stack
  lea       rcx, [Title]                                        ; load address of the title
  call      Open_Screen                                         ; open the window
  lea       rcx, [File_Base]                                    ; load the name of the file
  call      Add_Wad                                             ; colors, things and sounds
  lea       rcx, [File_Pictures]                                ; load the name of the file
  call      Add_Wad                                             ; pictures for walls and floors
  lea       rcx, [File_Map]                                     ; load the name of the file
  call      Add_Wad                                             ; the map
  call      Load_Colors                                         ; load the colors
  lea       rcx, [Name_Of_Map]                                  ; load the name of the map
  call      Load_Map                                            ; load all lists
  test      eax, eax                                            ; did it work?
  jz        .main_Close                                         ; branch if not
  call      Make_Floors                                         ; cut the floors
  call      Load_Pictures                                       ; load the pictures
  movups    xmm0, [Start_Eye]                                   ; load all four numbers
  movups    [Eye], xmm0                                         ; the angle lies behind the height
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  mov       ecx, KEY_LEFT                                       ; load the key
  call      IsKeyDown                                           ; is it held?
  test      al, al                                              ; is the answer no?
  jz        .main_Right                                         ; branch if it is
  movss     xmm0, [Turn_Speed]                                  ; degrees in one second
  mulss     xmm0, [Step]                                        ; degrees in this picture
  movss     xmm1, [Eye_Angle]                                   ; load the angle
  addss     xmm1, xmm0                                          ; turn to the left
  movss     [Eye_Angle], xmm1                                   ; store it
.main_Right:
  mov       ecx, KEY_RIGHT                                      ; load the key
  call      IsKeyDown                                           ; is it held?
  test      al, al                                              ; is the answer no?
  jz        .main_Fly                                           ; branch if it is
  movss     xmm0, [Turn_Speed]                                  ; degrees in one second
  mulss     xmm0, [Step]                                        ; degrees in this picture
  movss     xmm1, [Eye_Angle]                                   ; load the angle
  subss     xmm1, xmm0                                          ; turn to the right
  movss     [Eye_Angle], xmm1                                   ; store it
.main_Fly:
  mov       ecx, KEY_UP                                         ; load the key
  call      IsKeyDown                                           ; is it held?
  test      al, al                                              ; is the answer no?
  jz        .main_World                                         ; branch if it is
  movss     xmm2, [Fly_Speed]                                   ; units in one second
  mulss     xmm2, [Step]                                        ; units in this picture
  movss     xmm0, [To_Front]                                    ; X of the arrow
  mulss     xmm0, xmm2                                          ; as long as one step
  addss     xmm0, [Eye]                                         ; add the old place
  movss     [Eye], xmm0                                         ; store it
  movss     xmm0, [To_Front+4]                                  ; Y of the arrow
  mulss     xmm0, xmm2                                          ; as long as one step
  addss     xmm0, [Eye+4]                                       ; add the old place
  movss     [Eye+4], xmm0                                       ; store it
.main_World:
  call      Set_View                                            ; make the three arrows
  call      Start_View                                          ; now corners are places on the map
  call      Draw_Walls                                          ; draw all walls
  call      Draw_Floors                                         ; draw floors and ceilings
  call      Stop_View                                           ; now corners are pixels again
  call      Show_Picture                                        ; show it
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      Close_Screen                                        ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

And the one with the colored pieces:

**`WEEK084/pieces.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Close_Screen                                             ; closes the window
extern DrawRectangle                                            ; draws a filled box
extern Find_Leaf                                                ; finds the piece at a place
extern Load_Map                                                 ; loads all lists of a map
extern Make_Floors                                              ; cuts the whole map into pieces
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Show_Picture                                             ; shows the finished picture

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Pieces", 0                                         ; title of the window
File_Map:
  db        "../wads/book.wad", 0                               ; the map of this book
Name_Of_Map:
  db        "MAP01", 0                                          ; name of the map
Units:
  dd        2.8                                                 ; units of the map for one pixel
Left_Units:
  dd        -110.0                                              ; the window begins here, X
Top_Units:
  dd        1080.0                                              ; the window begins here, Y

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Asks for each box of the window in which piece it is.
;
; @details The number of the piece is mixed into a color.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 56                                             ; reserve space on the stack
  lea       rcx, [Title]                                        ; load address of the title
  call      Open_Screen                                         ; open the window
  lea       rcx, [File_Map]                                     ; load the name of the file
  call      Add_Wad                                             ; load it
  lea       rcx, [Name_Of_Map]                                  ; load the name of the map
  call      Load_Map                                            ; load all lists
  call      Make_Floors                                         ; cut the floors
  test      eax, eax                                            ; did it work?
  jz        .main_Close                                         ; branch if not
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  xor       r12d, r12d                                          ; begin at the top
.main_Row:
  xor       ebx, ebx                                            ; begin at the left edge
.main_Box:
  cvtsi2ss  xmm0, ebx                                           ; load X of the box
  mulss     xmm0, [Units]                                       ; as units of the map
  addss     xmm0, [Left_Units]                                  ; from the left edge
  cvtsi2ss  xmm2, r12d                                          ; load Y of the box
  mulss     xmm2, [Units]                                       ; as units of the map
  movss     xmm1, [Top_Units]                                   ; load the upper edge
  subss     xmm1, xmm2                                          ; the map counts up
  call      Find_Leaf                                           ; which piece is there?
  imul      eax, eax, 0x3D4C5B                                  ; mix the number into a color
  and       eax, 0x00FFFFFF                                     ; only red, green and blue
  or        eax, 0xFF303030                                     ; not clear and not too dark
  mov       [rsp+32], eax                                       ; the color is place 5
  mov       ecx, ebx                                            ; load X
  mov       edx, r12d                                           ; load Y
  mov       r8d, 4                                              ; load the width
  mov       r9d, 4                                              ; load the height
  call      DrawRectangle                                       ; draw the box
  add       ebx, 4                                              ; go to the right
  cmp       ebx, WIDTH                                          ; compare with the right edge
  jb        .main_Box                                           ; repeat for the whole row
  add       r12d, 4                                             ; go to the next row
  cmp       r12d, HEIGHT                                        ; compare with the bottom edge
  jb        .main_Row                                           ; repeat for all rows
  call      Show_Picture                                        ; show it
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      Close_Screen                                        ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 56                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

> **Try it**
>
> 1. How many leaves does our map have? Calculate it from the size of `SSECTORS` in chapter 54. Four bytes are one leaf.
> 2. Divide `u` by 32 and not by 64. What happens to the floor?
> 3. Fly up through the ceiling. (Add 200 to the height in `Start_Eye`.) What do you see?

---

## Part 4: Common mistakes

- **The map has no nodes.** You saved it without a node builder. Then `Make_Floors` gives back 0.
- **Left and right are swapped.** Then each piece keeps what it should throw away, and nearly nothing is left.
- **The cut is global.** `Cut_Node` calls itself, and the inner calls load other cuts. So after coming back, the cut must be loaded again.
- **`Make_Floors` before `Load_Map`.** There is no map yet that could be cut.
- **The number of a leaf with its mark.** Bit 15 must be taken away before you use it as a number.

See every line of the programs of this chapter at work in [WEEK084a.md](WEEK084a.md).

---

## Part 5: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Convex or not?

Which of these shapes are convex: a triangle, a star, a circle, the letter T, a trapezoid, a ring? Draw one cut that turns the letter L into two convex pieces. How many do you need for the letter T?

### 2. Walk through the tree

Look at the picture with the red, blue and green cut. A place lies left of the red cut and below the blue one. Which leaf is it? How many questions were necessary? And how many cuts do you need at least for 16 leaves?

### 3. How many questions?

A map has 4,096 leaves, and its tree is well balanced. How many cross products does `Find_Leaf` need? How many tests would it be without the tree, in the worst case?

### 4. Cut on paper

A square has the corners (0, 0), (0, 100), (100, 100) and (100, 0). The cut goes from (0, 50) to (100, 0). Draw it. Which corners has the piece **above** the cut? Mark the new ones.

### 5. Be the repair shop

In `broken.asm` the floors are missing, although `Make_Floors` is called. Find out why. What does `Make_Floors` give back?

### 6. Ask for the room

Write `where.asm`. Without a window, it asks for six places which room is there, and prints the height of the floor. Then find with it a place that lies **outside** of the map. What does the tree say there? Can you trust it?

### 7. The flood

Write `flood.asm`. The floor of the hall (room 5) goes 24 units up and down, softly, like the sea. You need `Sine` and an angle that grows with the time. Watch the walls: who draws the edges that appear?

![flood](flood.png)

*The floor rises.*

### 8. For the game

Write `dance.asm`. The room in which the eye is gets another floor, `OLGHTG12`, and full light. You need `Find_Room` and one `mov`. With the same idea you can build floors that hurt, places that heal, and rooms with secrets: the player steps in, and something happens.

![dance](dance.png)

*Every room that you enter begins to shine.*

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 6: Review

1. What does convex mean?
2. Why does the card need convex shapes?
3. What is a node, and what is a leaf?
4. What question is asked at each node?
5. How do you find a new corner on the cut?
6. Why does each call of `Cut_Node` need a shape on the stack?
7. *Chapter 30:* What must every function have that calls itself?
8. *Chapter 52:* What does the cross product say about a place and a line?
9. *Chapter 57:* Who draws the front of a step?

---

## Part 7: The Programs of This Week

All programs of this chapter lie in the folder `WEEK084`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK084
```

| Program | What it does |
| --- | --- |
| [broken.asm](broken.asm) | A program with a mistake: there are no floors. |
| [dance.asm](dance.asm) | Solution: the floor below the eye begins to shine. *(solution of an exercise)* |
| [fixed.asm](fixed.asm) | Solution: first comes the map, then the floors are cut. *(solution of an exercise)* |
| [flood.asm](flood.asm) | Solution: the floor of the hall goes up and down. *(solution of an exercise)* |
| [pieces.asm](pieces.asm) | Shows the pieces of the map, each in its own color. |
| [rooms.asm](rooms.asm) | The whole map with floors and ceilings. |
| [where.asm](where.asm) | Solution: tells the room and the height for some places. |

A program with the 3D engine is built by the script of the engine:

```powershell
PS> ..\engine\build.ps1 broken
PS> .\broken.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK084a.md](WEEK084a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [58-floors.pdf](../textbook/steps/58-floors.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. Begin with a large square and cut it at every node.
2. A fan of triangles fills a convex shape.
3. Floor and ceiling have the same shape.
4. Flats have 64 by 64 points.

---

## Glossary

|                     |                                                            |
| ------------------- | ---------------------------------------------------------- |
| **convex**          | Without dents: every line between two points stays inside. |
| **BSP tree**        | A tree of cuts that divides a map into convex pieces.      |
| **node**            | One cut of the tree, with two children.                    |
| **leaf, subsector** | A finished piece at the end of a branch.                   |
| **node builder**    | The program that makes the cuts when you save a map.       |
| **seg**             | An edge of a leaf.                                         |

---

## Additional Resources

- [Slides of this week](WEEK084-SLIDES.pdf)
- [Every step in GDB](WEEK084a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/58-floors.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 83](../WEEK083/WEEK083.md) | [All weeks](../README.md#syllabus) | [Week 85](../WEEK085/WEEK085.md)
