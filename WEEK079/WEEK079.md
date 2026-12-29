# Week 79: The Map: From Above and Standing Up in 3D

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

- Say what vertexes, linedefs, sidedefs, sectors and things are
- Read all five lists with one single function
- Draw a map from above
- Let the map stand up

This week belongs to **Chapter 55: The map: points, lines, sides and sectors** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the second half of the chapter.

## Review from Week 78

Last week was about *The Map: Vertexes, Linedefs, Sidedefs, Sectors and Things*. You should be able to explain these sentences in your own words:

- Vertexes are points, linedefs connect them
- Sidedefs carry the textures, sectors carry the heights
- Things are the player, enemies and items
- One function can read five lists if you tell it the sizes

---

## Part 1: The map from above

Drawing it is easy now. Make every line smaller, because the map is 1584 units wide and the window only 640 pixels. Turn Y around. Done:

**`WEEK079/above.asm`**

```nasm
.Flat_Place_Start:
  mulss     xmm0, [Small]                                       ; make it smaller
  addss     xmm0, [Left_Edge]                                   ; leave some room
  cvtss2si  eax, xmm0                                           ; X as a whole number
  mulss     xmm1, [Small]                                       ; make it smaller
  movss     xmm0, [Lower_Edge]                                  ; load the lower edge
  subss     xmm0, xmm1                                          ; the screen counts down
  cvtss2si  r10d, xmm0                                          ; Y as a whole number
  ret                                                           ; return to caller
```

A line without a back is green. One with a back is gray, because one can look through it:

**`WEEK079/above.asm`**

```nasm
  mov       r11d, GREEN                                         ; expect a wall
  mov       r9d, GRAY                                           ; color of an open line
  cmp       qword [rbx+Line.back], 0                            ; is there a room behind it?
  cmovne    r11d, r9d                                           ; if so, one can look through
```

![above](above.png)

![things](things.png)

*The map of this book. On the right with all its things, that is one of your tasks.*

You see a room in the west, a door, a hall with two pillars, stairs to the north, and a lift to a small balcony in the east. Doom has such a map, too, and calls it the *automap*.

---

## Part 2: The map stands up

At the end of the last part I promised that the map would stand up. You have everything for it. A line has two corners. Its room has a floor and a ceiling. That makes a frame with four corners in space:

![Figure](img/WEEK079-FIG01.svg)

*X and Y come from the corners, the heights from the room.*

Draw these edges with `Draw_Edge` from chapter 53, for each line. And look:

![frame](frame.png)

*The hall of our map, seen from the south-west. In front you see the first pillar.*

This is the moment when a drawing becomes a place. The walls are still made of air. In the next three chapters they get their pictures.

---

## Part 3: The code of this lesson

**`engine/map.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Find_Lump                                                ; finds a lump by its name
extern free                                                     ; gives room back to the heap
extern malloc                                                   ; gives room on the heap
extern Pack_Name                                                ; packs a name into one number

global Vertex_List                                              ; all corners of the map
global Sector_List                                              ; all rooms of the map
global Side_List                                                ; all sides of the map
global Line_List                                                ; all lines of the map
global Place_List                                               ; all things that the map asks for
global Find_Part                                                ; finds one of the lumps of the map
global Load_Map                                                 ; loads all lists of a map
global Free_Map                                                 ; gives the room of the map back

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
  align     8                                                   ; begin at a multiple of 8
Vertex_List:
  dq        "VERTEXES", Read_Vertex, 0                          ; name and reader, no items yet
  dd        0, 4, Vertex_size, 0                                ; count, bytes there and here
Sector_List:
  dq        "SECTORS", Read_Sector, 0                           ; name and reader, no items yet
  dd        0, 26, Sector_size, 0                               ; count, bytes there and here
Side_List:
  dq        "SIDEDEFS", Read_Side, 0                            ; name and reader, no items yet
  dd        0, 30, Side_size, 0                                 ; count, bytes there and here
Line_List:
  dq        "LINEDEFS", Read_Line, 0                            ; name and reader, no items yet
  dd        0, 14, Line_size, 0                                 ; count, bytes there and here
Place_List:
  dq        "THINGS", Read_Place, 0                             ; name and reader, no items yet
  dd        0, 10, Place_size, 0                                ; count, bytes there and here
Lists_End:

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Map_Lump:
  resq      1                                                   ; entry with the name of the map
Faults:
  resd      1                                                   ; number of faults in this map

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Reads one corner.
;
; @details Two words become two floats.
;
; @param   rcx  address in the file
; @param   rdx  address in memory
; @retval  None
;
Read_Vertex:
.Read_Vertex_Start:
  movsx     eax, word [rcx]                                     ; load X with its sign
  cvtsi2ss  xmm0, eax                                           ; make it a float
  movss     [rdx+Vertex.x], xmm0                                ; store it
  movsx     eax, word [rcx+2]                                   ; load Y with its sign
  cvtsi2ss  xmm0, eax                                           ; make it a float
  movss     [rdx+Vertex.y], xmm0                                ; store it
  ret                                                           ; return to caller

;
; @brief   Reads one room.
;
; @details The numbers of the pictures come later.
;
; @param   rcx  address in the file
; @param   rdx  address in memory
; @retval  None
;
Read_Sector:
.Read_Sector_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the address in the file
  mov       r12, rdx                                            ; keep the address in memory
  movsx     eax, word [rbx]                                     ; load the height of the floor
  cvtsi2ss  xmm0, eax                                           ; make it a float
  movss     [r12+Sector.floor], xmm0                            ; store it
  movsx     eax, word [rbx+2]                                   ; load the height of the ceiling
  cvtsi2ss  xmm0, eax                                           ; make it a float
  movss     [r12+Sector.ceiling], xmm0                          ; store it
  lea       rcx, [rbx+4]                                        ; picture of the floor
  call      Pack_Name                                           ; make it one number
  mov       [r12+Sector.floor_name], rax                        ; store it
  lea       rcx, [rbx+12]                                       ; picture of the ceiling
  call      Pack_Name                                           ; make it one number
  mov       [r12+Sector.ceiling_name], rax                      ; store it
  movzx     eax, word [rbx+20]                                  ; load the light
  mov       [r12+Sector.light], eax                             ; store it
  movzx     eax, word [rbx+22]                                  ; load what is special
  mov       [r12+Sector.special], eax                           ; store it
  movzx     eax, word [rbx+24]                                  ; load the tag
  mov       [r12+Sector.tag], eax                               ; store it
  mov       qword [r12+Sector.mover], 0                         ; nothing moves it
.Read_Sector_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Finds an entry by its number.
;
; @details A number that is too large counts as a fault of the map.
;
; @param   rcx  address of the list
; @param   edx  number
; @retval  rax  address of the entry
;
Get_Item:
.Get_Item_Compare:
  cmp       edx, [rcx+List.count]                               ; compare with the count
  jb        .Get_Item_Find                                      ; branch if it is there
  inc       dword [Faults]                                      ; count the fault
  xor       edx, edx                                            ; use the first one instead
.Get_Item_Find:
  imul      edx, [rcx+List.own]                                 ; bytes before this entry
  mov       rax, [rcx+List.items]                               ; address of the first one
  add       rax, rdx                                            ; address of this one
  ret                                                           ; return to caller

;
; @brief   Reads one side of a line.
;
; @details It keeps the address of its room, not the number.
;
; @param   rcx  address in the file
; @param   rdx  address in memory
; @retval  None
;
Read_Side:
.Read_Side_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the address in the file
  mov       r12, rdx                                            ; keep the address in memory
  movsx     eax, word [rbx]                                     ; load how far it moves left
  cvtsi2ss  xmm0, eax                                           ; make it a float
  movss     [r12+Side.x], xmm0                                  ; store it
  movsx     eax, word [rbx+2]                                   ; load how far it moves up
  cvtsi2ss  xmm0, eax                                           ; make it a float
  movss     [r12+Side.y], xmm0                                  ; store it
  lea       rcx, [rbx+4]                                        ; picture above
  call      Pack_Name                                           ; make it one number
  mov       [r12+Side.upper_name], rax                          ; store it
  lea       rcx, [rbx+12]                                       ; picture below
  call      Pack_Name                                           ; make it one number
  mov       [r12+Side.lower_name], rax                          ; store it
  lea       rcx, [rbx+20]                                       ; picture in the middle
  call      Pack_Name                                           ; make it one number
  mov       [r12+Side.middle_name], rax                         ; store it
  lea       rcx, [Sector_List]                                  ; load address of the rooms
  movzx     edx, word [rbx+28]                                  ; load the number of the room
  call      Get_Item                                            ; find it
  mov       [r12+Side.sector], rax                              ; store its address
.Read_Side_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Reads one line.
;
; @details It gets both ends and the addresses of its sides.
;
; @param   rcx  address in the file
; @param   rdx  address in memory
; @retval  None
;
Read_Line:
.Read_Line_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the address in the file
  mov       r12, rdx                                            ; keep the address in memory
  lea       rcx, [Vertex_List]                                  ; load address of the corners
  movzx     edx, word [rbx]                                     ; load the number of the start
  call      Get_Item                                            ; find it
  mov       rax, [rax]                                          ; load X and Y at once
  mov       [r12+Line.x1], rax                                  ; store both
  lea       rcx, [Vertex_List]                                  ; load address of the corners
  movzx     edx, word [rbx+2]                                   ; load the number of the end
  call      Get_Item                                            ; find it
  mov       rax, [rax]                                          ; load X and Y at once
  mov       [r12+Line.x2], rax                                  ; store both
  movzx     eax, word [rbx+4]                                   ; load the flags
  mov       [r12+Line.flags], eax                               ; store them
  movzx     eax, word [rbx+6]                                   ; load the action
  mov       [r12+Line.action], eax                              ; store it
  movzx     eax, word [rbx+8]                                   ; load the tag
  mov       [r12+Line.tag], eax                                 ; store it
  lea       rcx, [Side_List]                                    ; load address of the sides
  movzx     edx, word [rbx+10]                                  ; load the number of the right side
  call      Get_Item                                            ; find it
  mov       [r12+Line.front], rax                               ; store its address
  mov       qword [r12+Line.back], 0                            ; expect no left side
  movzx     edx, word [rbx+12]                                  ; load the number of the left side
  cmp       edx, 0xFFFF                                         ; does it mean none?
  je        .Read_Line_Pop_Registers                            ; branch if it does
  lea       rcx, [Side_List]                                    ; load address of the sides
  call      Get_Item                                            ; find it
  mov       [r12+Line.back], rax                                ; store its address
.Read_Line_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Reads one thing.
;
; @details It only says what should be where.
;
; @param   rcx  address in the file
; @param   rdx  address in memory
; @retval  None
;
Read_Place:
.Read_Place_Start:
  movsx     eax, word [rcx]                                     ; load X with its sign
  cvtsi2ss  xmm0, eax                                           ; make it a float
  movss     [rdx+Place.x], xmm0                                 ; store it
  movsx     eax, word [rcx+2]                                   ; load Y with its sign
  cvtsi2ss  xmm0, eax                                           ; make it a float
  movss     [rdx+Place.y], xmm0                                 ; store it
  movsx     eax, word [rcx+4]                                   ; load the angle
  cvtsi2ss  xmm0, eax                                           ; make it a float
  movss     [rdx+Place.angle], xmm0                             ; store it
  movzx     eax, word [rcx+6]                                   ; load the number of its kind
  mov       [rdx+Place.type], eax                               ; store it
  movzx     eax, word [rcx+8]                                   ; load the flags
  mov       [rdx+Place.flags], eax                              ; store them
  ret                                                           ; return to caller

;
; @brief   Finds one of the lumps of the map.
;
; @details They all follow the name of the map.
;
; @param   rcx  name, packed into one number
; @retval  rax  address of its entry, or 0
;
Find_Part:
.Find_Part_Start:
  mov       rax, [Map_Lump]                                     ; begin with the name of the map
  test      rax, rax                                            ; is there a map at all?
  jz        .Find_Part_Done                                     ; branch if not, rax is 0
  mov       r10d, 10                                            ; at most ten lumps follow
.Find_Part_Next:
  add       rax, Lump_size                                      ; go to the next lump
  cmp       [rax+Lump.name], rcx                                ; is it this one?
  je        .Find_Part_Done                                     ; branch if it is
  dec       r10d                                                ; one less to look at
  jnz       .Find_Part_Next                                     ; repeat
  xor       eax, eax                                            ; there is no such lump
.Find_Part_Done:
  ret                                                           ; return to caller

;
; @brief   Reads one list of the map.
;
; @details The list itself says how. That is why one function is enough.
;
; @param   rcx  address of the list
; @retval  eax  1 if it worked, else 0
;
Read_List:
.Read_List_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  push      r14                                                 ; push r14 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the list
  mov       rcx, [rbx+List.name]                                ; load the name of the lump
  call      Find_Part                                           ; find it
  test      rax, rax                                            ; is it there?
  jz        .Read_List_Pop_Registers                            ; branch if not, eax is 0
  mov       r12, [rax+Lump.address]                             ; keep the address of the bytes
  mov       eax, [rax+Lump.size]                                ; load the number of bytes
  xor       edx, edx                                            ; div needs edx
  div       dword [rbx+List.disk]                               ; how many entries are that?
  mov       [rbx+List.count], eax                               ; store the number
  mov       r14d, eax                                           ; count them down
  mov       ecx, eax                                            ; copy the number
  imul      ecx, [rbx+List.own]                                 ; bytes in memory
  add       rcx, 1                                              ; malloc should never get 0
  call      malloc                                              ; get room for them
  mov       [rbx+List.items], rax                               ; store the address
  mov       r13, rax                                            ; begin with the first one
  test      rax, rax                                            ; is there room?
  jz        .Read_List_Pop_Registers                            ; branch if not, eax is 0
.Read_List_Next:
  test      r14d, r14d                                          ; is there one more?
  jz        .Read_List_Good                                     ; branch if not
  mov       rcx, r12                                            ; load the address in the file
  mov       rdx, r13                                            ; load the address in memory
  call      [rbx+List.reader]                                   ; the list knows its reader
  mov       eax, [rbx+List.disk]                                ; load the bytes in the file
  add       r12, rax                                            ; go to the next one there
  mov       eax, [rbx+List.own]                                 ; load the bytes in memory
  add       r13, rax                                            ; go to the next one here
  dec       r14d                                                ; one less to do
  jmp       .Read_List_Next                                     ; repeat
.Read_List_Good:
  mov       eax, 1                                              ; it worked
.Read_List_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r14                                                 ; pop r14 from the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Loads all lists of a map.
;
; @details A map that names something that isn't there is refused.
;
; @param   rcx  name of the map, such as MAP01
; @retval  eax  1 if it worked, else 0
;
Load_Map:
.Load_Map_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  call      Pack_Name                                           ; make the name one number
  mov       rcx, rax                                            ; load it
  call      Find_Lump                                           ; find the map
  mov       [Map_Lump], rax                                     ; store its entry
  test      rax, rax                                            ; is it there?
  jz        .Load_Map_Bad                                       ; branch if not
  mov       dword [Faults], 0                                   ; no faults yet
  lea       rbx, [Vertex_List]                                  ; begin with the first list
  lea       r12, [Lists_End]                                    ; load address behind the last one
.Load_Map_Next:
  mov       rcx, rbx                                            ; load the list
  call      Read_List                                           ; read it
  test      eax, eax                                            ; did it work?
  jz        .Load_Map_Bad                                       ; branch if not
  add       rbx, List_size                                      ; go to the next list
  cmp       rbx, r12                                            ; compare with the end
  jb        .Load_Map_Next                                      ; repeat for all
  xor       eax, eax                                            ; expect a bad map
  cmp       dword [Faults], 0                                   ; were there faults?
  sete      al                                                  ; 1 if there were none
  jmp       .Load_Map_Pop_Registers                             ; done
.Load_Map_Bad:
  xor       eax, eax                                            ; it did not work
.Load_Map_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Gives the room of the map back.
;
; @details Call it before the next map is loaded.
;
; @param   None
; @retval  None
;
Free_Map:
.Free_Map_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rbx, [Vertex_List]                                  ; begin with the first list
  lea       r12, [Lists_End]                                    ; load address behind the last one
.Free_Map_Next:
  mov       rcx, [rbx+List.items]                               ; load address of the room
  call      free                                                ; give it back, 0 is allowed
  mov       qword [rbx+List.items], 0                           ; forget the address
  mov       dword [rbx+List.count], 0                           ; there are no entries now
  add       rbx, List_size                                      ; go to the next list
  cmp       rbx, r12                                            ; compare with the end
  jb        .Free_Map_Next                                      ; repeat for all
.Free_Map_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller
```

The map as a frame:

**`WEEK079/frame.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Close_Screen                                             ; closes the window
extern Draw_Edge                                                ; draws a line between two places
extern Eye                                                      ; where the player looks from
extern Line_List                                                ; all lines of the map
extern Load_Map                                                 ; loads all lists of a map
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Set_View                                                 ; finds the three arrows of the eye
extern Show_Picture                                             ; shows the finished picture

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Frame", 0                                          ; title of the window
File_Map:
  db        "../wads/book.wad", 0                               ; the map of this book
Name_Of_Map:
  db        "MAP01", 0                                          ; name of the map
Start_Eye:
  dd        580.0, 60.0, 56.0                                   ; X, Y and height
  dd        25.0                                                ; degrees where it looks

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
One_End:
  resd      3                                                   ; X, Y and height of one end
Other_End:
  resd      3                                                   ; X, Y and height of the other end

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws an edge between two corners of a wall.
;
; @details It fills both ends and calls Draw_Edge.
;
; @param   xmm0  X of one end
; @param   xmm1  Y of one end
; @param   xmm2  its height
; @param   xmm3  height of the other end
; @retval  None
;
Draw_Post:
.Draw_Post_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  movss     [One_End], xmm0                                     ; X of one end
  movss     [One_End+4], xmm1                                   ; Y of one end
  movss     [One_End+8], xmm2                                   ; its height
  movss     [Other_End+8], xmm3                                 ; height of the other end
  lea       rcx, [One_End]                                      ; load one end
  lea       rdx, [Other_End]                                    ; load the other end
  mov       r8d, GREEN                                          ; load the color
  call      Draw_Edge                                           ; draw the edge
.Draw_Post_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Draws one line of the map as a frame.
;
; @details Below runs the floor, above the ceiling, and between them a post.
;
; @param   rcx  address of the line
; @retval  None
;
Draw_Wire:
.Draw_Wire_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the line
  mov       r12, [rbx+Line.front]                               ; load its right side
  mov       r12, [r12+Side.sector]                              ; load the room there
  mov       rax, [rbx+Line.x2]                                  ; load X and Y of the end
  mov       [Other_End], rax                                    ; store both
  movss     xmm0, [rbx+Line.x1]                                 ; load X of the start
  movss     xmm1, [rbx+Line.y1]                                 ; load Y of the start
  movss     xmm2, [r12+Sector.floor]                            ; load the floor
  movaps    xmm3, xmm2                                          ; it is equally high at both ends
  call      Draw_Post                                           ; draw the lower edge
  movss     xmm0, [rbx+Line.x1]                                 ; load X of the start
  movss     xmm1, [rbx+Line.y1]                                 ; load Y of the start
  movss     xmm2, [r12+Sector.ceiling]                          ; load the ceiling
  movaps    xmm3, xmm2                                          ; it is equally high at both ends
  call      Draw_Post                                           ; draw the upper edge
  mov       rax, [rbx+Line.x1]                                  ; load X and Y of the start
  mov       [Other_End], rax                                    ; now both ends are there
  movss     xmm0, [rbx+Line.x1]                                 ; load X of the start
  movss     xmm1, [rbx+Line.y1]                                 ; load Y of the start
  movss     xmm2, [r12+Sector.floor]                            ; load the floor
  movss     xmm3, [r12+Sector.ceiling]                          ; load the ceiling
  call      Draw_Post                                           ; draw the post
.Draw_Wire_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Draws every line of the map.
;
; @details The list knows where they are and how many.
;
; @param   None
; @retval  None
;
Draw_All_Lines:
.Draw_All_Lines_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rbx, [Line_List+List.items]                         ; begin with the first line
  mov       r12d, [Line_List+List.count]                        ; load the number of lines
.Draw_All_Lines_Next:
  mov       rcx, rbx                                            ; load the line
  call      Draw_Wire                                           ; draw it
  add       rbx, Line_size                                      ; go to the next line
  dec       r12d                                                ; one less to do
  jnz       .Draw_All_Lines_Next                                ; repeat for all
.Draw_All_Lines_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Shows a map as a frame of lines.
;
; @details Each line of the map becomes three edges.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 56                                             ; reserve space on the stack
  lea       rcx, [Title]                                        ; load address of the title
  call      Open_Screen                                         ; open the window
  lea       rcx, [File_Map]                                     ; load the name of the file
  call      Add_Wad                                             ; load it
  lea       rcx, [Name_Of_Map]                                  ; load the name of the map
  call      Load_Map                                            ; load all lists
  movups    xmm0, [Start_Eye]                                   ; load all four numbers
  movups    [Eye], xmm0                                         ; the angle lies behind the height
  call      Set_View                                            ; make the three arrows
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  call      Draw_All_Lines                                      ; draw all lines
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

> **Try it**
>
> 1. Change `Start_Eye` so that you look from the balcony into the hall. (Look at the map from above to find the numbers.)
> 2. What happens in `above.asm` if you load `MAP02`? Is that right?
> 3. Let `above.asm` load `freedoom2.wad`. The map is too large. Which two numbers must you change?

---

## Part 4: Common mistakes

- **`movzx` for places.** X and Y have a sign. With `movzx`, −64 becomes 65,472, and the corner is far away.
- **`movsx` for numbers of entries.** They have no sign. Here `movzx` is right.
- **The left side of a wall is used.** `back` is 0 there. Always ask first.
- **The lists are read in the wrong order.** Then the addresses point at lists that don’t exist yet.
- **Y isn’t turned around.** The map is a mirror picture.

See every line of the programs of this chapter at work in [WEEK079a.md](WEEK079a.md).

---

## Part 5: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Read a vertex

A lump `VERTEXES` begins with `00 00 00 00 00 02 00 00 00 02 80 01`. Which three corners are these? And what would `C0 FF` be?

### 2. How many?

The lumps of a map have these sizes: `THINGS` 340, `LINEDEFS` 1,960, `SIDEDEFS` 5,880, `SECTORS` 624. How many things, lines, sides and rooms are that? How many lines have two sides, if every side is used once?

### 3. Right or left?

A line runs from (0, 0) to (0, 100), to the north. Is its front side in the west or in the east? And if it runs from (0, 100) to (0, 0)? Draw it. Which function from chapter 52 could answer this?

### 4. Build it on paper

Draw two rooms with a door between them. Write a number at each corner and at each line. How many vertexes, lines, sides and sectors does your drawing have? (The door is a room of its own.)

### 5. Be the repair shop

In `broken.asm` the map is upside down. The stairs should go to the north, up. Look at `Flat_Place`. There are two mistakes that belong together.

![broken](broken.png)

*The first room should be at the lower left.*

### 6. A list of rooms

Write `rooms.asm`. It prints floor, ceiling, light and tag for every sector. Which one is the door? Which one is the lift? How do you see that?

### 7. Doors in red

Write `actions.asm`: the map from above, but all lines with an action are red. How many places are there where the player can do something?

![actions](actions.png)

*Door, lift and exit switch.*

### 8. Things

Write `things.asm`. Draw a point for each thing: green for the start of the player (type 1), red for soldiers (3004) and imps (3001), white for all others.

### 9. For the game

Write `walker.asm`. The player begins at thing 1 and walks over the map from above with the arrow keys. You have written the walking in chapter 51 and the map here. Now put them together. A map that you can switch on with a key is a feature that every player loves. Walls don’t stop anybody yet. That comes in chapter 61.

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 6: Review

1. Which five lists make a map?
2. On which hand is the front side of a line?
3. What is a line with only one side?
4. What is a door in this format?
5. Why does our `Line` hold floats and addresses, and not numbers like the file?
6. Why must the sectors be loaded before the sides?
7. *Chapter 54:* How does the engine find the `THINGS` that belong to `MAP01`?
8. *Chapter 16:* What is the difference between `movsx` and `movzx`?
9. *Chapter 53:* Which function draws an edge between two places in space?

---

## Part 7: The Programs of This Week

All programs of this chapter lie in the folder `WEEK079`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK079
```

| Program | What it does |
| --- | --- |
| [above.asm](above.asm) | Draws a map from above. |
| [actions.asm](actions.asm) | Solution: lines that do something are red. *(solution of an exercise)* |
| [broken.asm](broken.asm) | A program with a mistake: the map is upside down. |
| [fixed.asm](fixed.asm) | Solution: Y of the map goes up, Y of the screen goes down. *(solution of an exercise)* |
| [frame.asm](frame.asm) | The map stands up: every line becomes a frame. |
| [lists.asm](lists.asm) | Counts what is on a map. |
| [rooms.asm](rooms.asm) | Solution: shows all rooms of a map. *(solution of an exercise)* |
| [things.asm](things.asm) | Solution: the map with all its things. |
| [walker.asm](walker.asm) | Solution: the player walks over the map. *(solution of an exercise)* |

A program with the 3D engine is built by the script of the engine:

```powershell
PS> ..\engine\build.ps1 above
PS> .\above.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK079a.md](WEEK079a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [55-map.pdf](../textbook/steps/55-map.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. Find the edges of a map before you draw it.
2. Scale and move to make it fit the window.
3. A line with two heights is a wall.
4. The first 3D view needs only what you know already.

---

## Glossary

|             |                                                          |
| ----------- | -------------------------------------------------------- |
| **vertex**  | A corner of the map.                                     |
| **linedef** | A line between two corners.                              |
| **sidedef** | One side of a line, with its pictures.                   |
| **sector**  | A room: an area with one floor and one ceiling.          |
| **thing**   | Something that stands on the map.                        |
| **tag**     | A number that joins a line with the rooms that it moves. |
| **automap** | The map from above, inside of the game.                  |

---

## Additional Resources

- [Slides of this week](WEEK079-SLIDES.pdf)
- [Every step in GDB](WEEK079a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/55-map.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 78](../WEEK078/WEEK078.md) | [All weeks](../README.md#syllabus) | [Week 80](../WEEK080/WEEK080.md)
