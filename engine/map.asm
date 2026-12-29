;
; FILE: map.asm
;
; DESCRIPTION:
; Loads a map, exactly as Ultimate Doom Builder saves it.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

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
