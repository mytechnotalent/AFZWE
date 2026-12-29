;
; FILE: picture.asm
;
; DESCRIPTION:
; Makes pictures out of the lumps and sends them to the card.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Find_Lump                                                ; finds a lump by its name
extern memset                                                   ; fills memory with one byte
extern Pack_Name                                                ; packs a name into one number
extern rlLoadTexture                                            ; sends a picture to the card
extern Sector_List                                              ; all rooms of the map
extern Side_List                                                ; all sides of the map

global Picture_Count                                            ; number of pictures so far
global Canvas                                                   ; here a picture is painted
global Canvas_Width                                             ; width of the canvas in points
global Canvas_Height                                            ; height of the canvas in points
global Pictures                                                 ; table with all pictures
global Load_Colors                                              ; loads the 256 colors of the game
global Clear_Canvas                                             ; prepares the canvas for a picture
global Paint_Patch                                              ; paints a patch on the canvas
global Get_Flat                                                 ; gets a picture for floors
global Get_Wall                                                 ; gets a picture for walls
global Get_Sprite                                               ; gets a picture of a thing
global Load_Pictures                                            ; loads all pictures of the map

CANVAS_SIZE                   equ 512                           ; largest width and height
MOST_PICTURES                 equ 1024                          ; room in the table of pictures

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Name_Colors:
  dq        "PLAYPAL"                                           ; lump with the 256 colors
Name_Lists:
  dq        "TEXTURE2"                                          ; lump that says how walls are made
Name_Parts:
  dq        "PNAMES"                                            ; lump with the names of patches
Name_None:
  dq        "-"                                                 ; this name means no picture
Picture_Count:
  dd        1                                                   ; number 0 means no picture

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Colors:
  resd      256                                                 ; all colors, four bytes each
Canvas:
  resd      CANVAS_SIZE*CANVAS_SIZE                             ; one color for each point
Canvas_Width:
  resd      1                                                   ; number of points
Canvas_Height:
  resd      1                                                   ; number of points
Pictures:
  resb      MOST_PICTURES*Picture_size                          ; room for all of them

Middle:
  resd      2                                                   ; points left and above the feet

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Loads the 256 colors of the game.
;
; @details Three bytes become four. The last one says that it is not clear.
;
; @param   None
; @retval  eax  1 if it worked, else 0
;
Load_Colors:
.Load_Colors_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rcx, [Name_Colors]                                  ; load the name
  call      Find_Lump                                           ; find the lump
  test      rax, rax                                            ; is it there?
  jz        .Load_Colors_Pop_Registers                          ; branch if not, eax is 0
  mov       r10, [rax+Lump.address]                             ; load address of the bytes
  lea       r11, [Colors]                                       ; load address of our table
  xor       ecx, ecx                                            ; begin with color 0
.Load_Colors_Next:
  movzx     eax, byte [r10+2]                                   ; load blue
  shl       eax, 8                                              ; make room
  mov       al, [r10+1]                                         ; load green
  shl       eax, 8                                              ; make room
  mov       al, [r10]                                           ; load red
  or        eax, 0xFF000000                                     ; it is not clear
  mov       [r11+rcx*4], eax                                    ; store the color
  add       r10, 3                                              ; go to the next color
  inc       ecx                                                 ; count it
  cmp       ecx, 256                                            ; compare with the number of colors
  jb        .Load_Colors_Next                                   ; repeat for all
  mov       eax, 1                                              ; it worked
.Load_Colors_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Prepares the canvas for a picture.
;
; @details All points are clear at first, like glass.
;
; @param   ecx  width
; @param   edx  height
; @retval  eax  1 if it fits, else 0
;
Clear_Canvas:
.Clear_Canvas_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  xor       eax, eax                                            ; expect that it is too large
  cmp       ecx, CANVAS_SIZE                                    ; compare the width
  ja        .Clear_Canvas_Pop_Registers                         ; branch if it is too wide
  cmp       edx, CANVAS_SIZE                                    ; compare the height
  ja        .Clear_Canvas_Pop_Registers                         ; branch if it is too high
  mov       [Canvas_Width], ecx                                 ; store the width
  mov       [Canvas_Height], edx                                ; store the height
  imul      ecx, edx                                            ; number of points
  shl       ecx, 2                                              ; number of bytes
  mov       r8d, ecx                                            ; it is the third value
  lea       rcx, [Canvas]                                       ; load address of the canvas
  xor       edx, edx                                            ; fill it with zeros
  call      memset                                              ; clear it
  mov       eax, 1                                              ; it fits
.Clear_Canvas_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Paints one column of a patch.
;
; @details It is made of posts. Between them the patch is clear.
;
; @param   rcx  address of the first post
; @param   edx  X on the canvas
; @param   r8d  Y of the patch on the canvas
; @retval  None
;
Paint_Column:
.Paint_Column_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       r10, rcx                                            ; address of the post
  mov       ebx, r8d                                            ; Y of the patch
  mov       r12d, edx                                           ; X on the canvas
  lea       r11, [Colors]                                       ; load address of the colors
.Paint_Column_Post:
  movzx     eax, byte [r10]                                     ; load where the post begins
  cmp       eax, 255                                            ; does it mean the end?
  je        .Paint_Column_Pop_Registers                         ; branch if it does
  movzx     ecx, byte [r10+1]                                   ; load the number of its points
  add       r10, 3                                              ; the points come after 3 bytes
  add       eax, ebx                                            ; Y on the canvas
.Paint_Column_Point:
  test      ecx, ecx                                            ; are there more points?
  jz        .Paint_Column_Next                                  ; branch if not
  cmp       eax, [Canvas_Height]                                ; is it on the canvas?
  jae       .Paint_Column_Skip                                  ; branch if not, also below 0
  mov       edx, eax                                            ; copy Y
  imul      edx, [Canvas_Width]                                 ; points in the rows above
  add       edx, r12d                                           ; number of this point
  movzx     r8d, byte [r10]                                     ; load the number of the color
  mov       r8d, [r11+r8*4]                                     ; load the color
  lea       r9, [Canvas]                                        ; load address of the canvas
  mov       [r9+rdx*4], r8d                                     ; paint the point
.Paint_Column_Skip:
  inc       eax                                                 ; one point down
  inc       r10                                                 ; go to the next color
  dec       ecx                                                 ; one less to do
  jmp       .Paint_Column_Point                                 ; repeat
.Paint_Column_Next:
  inc       r10                                                 ; the byte after them means nothing
  jmp       .Paint_Column_Post                                  ; next post
.Paint_Column_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Paints a patch on the canvas.
;
; @details What does not fit on the canvas is left out.
;
; @param   rcx  address of the patch
; @param   edx  X on the canvas
; @param   r8d  Y on the canvas
; @retval  None
;
Paint_Patch:
.Paint_Patch_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  push      r14                                                 ; push r14 to the stack
  push      r15                                                 ; push r15 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the patch
  mov       r12d, edx                                           ; keep X
  mov       r13d, r8d                                           ; keep Y
  movzx     r14d, word [rbx]                                    ; load the number of columns
  xor       r15d, r15d                                          ; begin with column 0
.Paint_Patch_Next:
  cmp       r15d, r14d                                          ; compare with their number
  jae       .Paint_Patch_Pop_Registers                          ; branch if all are done
  lea       eax, [r12+r15]                                      ; X of this column
  cmp       eax, [Canvas_Width]                                 ; is it on the canvas?
  jae       .Paint_Patch_Skip                                   ; branch if not, also below 0
  mov       edx, eax                                            ; load X
  mov       eax, [rbx+8+r15*4]                                  ; where does the column begin?
  lea       rcx, [rbx+rax]                                      ; load its address
  mov       r8d, r13d                                           ; load Y
  call      Paint_Column                                        ; paint it
.Paint_Patch_Skip:
  inc       r15d                                                ; go to the next column
  jmp       .Paint_Patch_Next                                   ; repeat
.Paint_Patch_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       r15                                                 ; pop r15 from the stack
  pop       r14                                                 ; pop r14 from the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Paints a picture for floors.
;
; @details It is 64 times 64 numbers of colors, nothing else.
;
; @param   rcx  name, packed
; @retval  eax  1 if it worked, else 0
;
Paint_Flat:
.Paint_Flat_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  call      Find_Lump                                           ; find the lump
  test      rax, rax                                            ; is it there?
  jz        .Paint_Flat_Pop_Registers                           ; branch if not, eax is 0
  cmp       dword [rax+Lump.size], 4096                         ; is it 64 times 64?
  jb        .Paint_Flat_Bad                                     ; branch if it is too small
  mov       rbx, [rax+Lump.address]                             ; keep the address
  mov       ecx, 64                                             ; load the width
  mov       edx, 64                                             ; load the height
  call      Clear_Canvas                                        ; prepare the canvas
  lea       r10, [Canvas]                                       ; load address of the canvas
  lea       r11, [Colors]                                       ; load address of the colors
  xor       ecx, ecx                                            ; begin with point 0
.Paint_Flat_Next:
  movzx     eax, byte [rbx+rcx]                                 ; load the number of the color
  mov       eax, [r11+rax*4]                                    ; load the color
  mov       [r10+rcx*4], eax                                    ; paint the point
  inc       ecx                                                 ; go to the next point
  cmp       ecx, 4096                                           ; compare with the number of points
  jb        .Paint_Flat_Next                                    ; repeat for all
  mov       eax, 1                                              ; it worked
  jmp       .Paint_Flat_Pop_Registers                           ; done
.Paint_Flat_Bad:
  xor       eax, eax                                            ; it did not work
.Paint_Flat_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Finds out how a wall picture is made.
;
; @details The lump begins with the places of all entries.
;
; @param   rcx  name, packed
; @retval  rax  address of the entry, or 0
;
Find_Wall:
.Find_Wall_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  push      r14                                                 ; push r14 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       r12, rcx                                            ; keep the name
  mov       rcx, [Name_Lists]                                   ; load the name of the lump
  call      Find_Lump                                           ; find it
  test      rax, rax                                            ; is it there?
  jz        .Find_Wall_Pop_Registers                            ; branch if not
  mov       rbx, [rax+Lump.address]                             ; keep the address
  mov       r13d, [rbx]                                         ; load the number of entries
  xor       r14d, r14d                                          ; begin with entry 0
.Find_Wall_Next:
  cmp       r14d, r13d                                          ; compare with the number
  jae       .Find_Wall_None                                     ; branch if all were wrong
  mov       eax, [rbx+4+r14*4]                                  ; load the place of the entry
  lea       rcx, [rbx+rax]                                      ; load its address
  call      Pack_Name                                           ; its name comes first
  inc       r14d                                                ; go to the next one
  cmp       rax, r12                                            ; is it this name?
  jne       .Find_Wall_Next                                     ; repeat if not
  mov       eax, [rbx+r14*4]                                    ; load the place of the entry
  add       rax, rbx                                            ; load its address
  jmp       .Find_Wall_Pop_Registers                            ; done
.Find_Wall_None:
  xor       eax, eax                                            ; there is no such picture
.Find_Wall_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r14                                                 ; pop r14 from the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Finds a patch by its number.
;
; @details The list of names begins after four bytes.
;
; @param   ecx  number
; @retval  rax  address of its bytes, or 0
;
Find_Patch:
.Find_Patch_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ebx, ecx                                            ; keep the number
  mov       rcx, [Name_Parts]                                   ; load the name of the list
  call      Find_Lump                                           ; find it
  test      rax, rax                                            ; is it there?
  jz        .Find_Patch_Pop_Registers                           ; branch if not
  mov       rax, [rax+Lump.address]                             ; load its address
  lea       rcx, [rax+4+rbx*8]                                  ; load address of the name
  call      Pack_Name                                           ; make it one number
  mov       rcx, rax                                            ; load it
  call      Find_Lump                                           ; find the patch
  test      rax, rax                                            ; is it there?
  jz        .Find_Patch_Pop_Registers                           ; branch if not
  mov       rax, [rax+Lump.address]                             ; load its address
.Find_Patch_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Paints a picture for walls.
;
; @details It is put together from one or more patches.
;
; @param   rcx  name, packed
; @retval  eax  1 if it worked, else 0
;
Paint_Wall:
.Paint_Wall_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  call      Find_Wall                                           ; how is it made?
  mov       rbx, rax                                            ; keep the entry
  test      rax, rax                                            ; is it there?
  jz        .Paint_Wall_Pop_Registers                           ; branch if not, eax is 0
  movzx     ecx, word [rbx+12]                                  ; load the width
  movzx     edx, word [rbx+14]                                  ; load the height
  call      Clear_Canvas                                        ; prepare the canvas
  test      eax, eax                                            ; does it fit?
  jz        .Paint_Wall_Pop_Registers                           ; branch if not
  movzx     r12d, word [rbx+20]                                 ; load the number of patches
  add       rbx, 22                                             ; go to the first one
.Paint_Wall_Next:
  test      r12d, r12d                                          ; are there more patches?
  jz        .Paint_Wall_Good                                    ; branch if not
  movzx     ecx, word [rbx+4]                                   ; load the number of the patch
  call      Find_Patch                                          ; find it
  test      rax, rax                                            ; is it there?
  jz        .Paint_Wall_Skip                                    ; branch if not
  mov       rcx, rax                                            ; load its address
  movsx     edx, word [rbx]                                     ; load X with its sign
  movsx     r8d, word [rbx+2]                                   ; load Y with its sign
  call      Paint_Patch                                         ; paint it
.Paint_Wall_Skip:
  add       rbx, 10                                             ; go to the next patch
  dec       r12d                                                ; one less to do
  jmp       .Paint_Wall_Next                                    ; repeat
.Paint_Wall_Good:
  mov       eax, 1                                              ; it worked
.Paint_Wall_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Paints a picture that stands for itself.
;
; @details A sprite is a single patch.
;
; @param   rcx  name, packed
; @retval  eax  1 if it worked, else 0
;
Paint_Sprite:
.Paint_Sprite_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  call      Find_Lump                                           ; find the lump
  test      rax, rax                                            ; is it there?
  jz        .Paint_Sprite_Pop_Registers                         ; branch if not, eax is 0
  mov       rbx, [rax+Lump.address]                             ; keep the address
  movzx     ecx, word [rbx]                                     ; load the width
  movzx     edx, word [rbx+2]                                   ; load the height
  call      Clear_Canvas                                        ; prepare the canvas
  test      eax, eax                                            ; does it fit?
  jz        .Paint_Sprite_Pop_Registers                         ; branch if not
  mov       rcx, rbx                                            ; load the patch
  xor       edx, edx                                            ; at the left edge
  xor       r8d, r8d                                            ; at the top
  call      Paint_Patch                                         ; paint it
  movsx     eax, word [rbx+4]                                   ; load the points to the left
  movsx     edx, word [rbx+6]                                   ; load the points above the feet
  shl       rdx, 32                                             ; into the upper half
  mov       eax, eax                                            ; the lower half stays
  or        rax, rdx                                            ; both in one number
  mov       [Middle], rax                                       ; keep them for Send_Canvas
  mov       eax, 1                                              ; it worked
.Paint_Sprite_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Paints a picture that nobody can miss.
;
; @details It shows that a name is wrong or that a WAD is missing.
;
; @param   None
; @retval  None
;
Paint_Fault:
.Paint_Fault_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ecx, 64                                             ; load the width
  mov       edx, 64                                             ; load the height
  call      Clear_Canvas                                        ; prepare the canvas
  lea       r10, [Canvas]                                       ; load address of the canvas
  xor       ecx, ecx                                            ; begin with point 0
.Paint_Fault_Next:
  mov       eax, ecx                                            ; copy the number of the point
  shr       eax, 6                                              ; its row
  xor       eax, ecx                                            ; row and column together
  mov       edx, RED                                            ; load one color
  mov       r11d, BLACK                                         ; load the other one
  test      eax, 8                                              ; which box of the board is it?
  cmovz     edx, r11d                                           ; take the other color
  mov       [r10+rcx*4], edx                                    ; paint the point
  inc       ecx                                                 ; go to the next point
  cmp       ecx, 4096                                           ; compare with the number of points
  jb        .Paint_Fault_Next                                   ; repeat for all
.Paint_Fault_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Sends the canvas to the graphics card.
;
; @details The card gives the picture a number of its own.
;
; @param   rcx  name, packed
; @retval  eax  number of the picture
;
Send_Canvas:
.Send_Canvas_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 48                                             ; reserve space on the stack
  mov       ebx, [Picture_Count]                                ; load the number of the next one
  cmp       ebx, MOST_PICTURES                                  ; compare with the room
  jae       .Send_Canvas_Full                                   ; branch if the table is full
  inc       dword [Picture_Count]                               ; one more picture
  shl       rbx, 5                                              ; 32 bytes for each
  lea       r10, [Pictures]                                     ; load address of the table
  add       rbx, r10                                            ; address of this entry
  mov       [rbx+Picture.name], rcx                             ; store the name
  mov       rax, [Middle]                                       ; load both places
  mov       [rbx+Picture.left], rax                             ; store them
  mov       edx, [Canvas_Width]                                 ; load the width
  mov       [rbx+Picture.width], edx                            ; store it
  mov       r8d, [Canvas_Height]                                ; load the height
  mov       [rbx+Picture.height], r8d                           ; store it
  lea       rcx, [Canvas]                                       ; load address of the points
  mov       r9d, 7                                              ; four bytes for each point
  mov       dword [rsp+32], 1                                   ; only this size
  call      rlLoadTexture                                       ; send it
  mov       [rbx+Picture.card], eax                             ; store the number of the card
  mov       eax, [Picture_Count]                                ; load the number behind it
  dec       eax                                                 ; this is ours
  jmp       .Send_Canvas_Pop_Registers                          ; done
.Send_Canvas_Full:
  xor       eax, eax                                            ; no picture
.Send_Canvas_Pop_Registers:
  add       rsp, 48                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Looks if we have a picture already.
;
; @details Each picture goes to the card only once.
;
; @param   rcx  name, packed
; @retval  eax  number of the picture, or 0
;
Look_Up:
.Look_Up_Start:
  mov       eax, [Picture_Count]                                ; begin behind the last one
  mov       r10d, eax                                           ; copy the number
  shl       r10, 5                                              ; 32 bytes for each
  lea       r11, [Pictures]                                     ; load address of the table
  add       r10, r11                                            ; address behind the last one
.Look_Up_Next:
  sub       r10, Picture_size                                   ; go one entry back
  dec       eax                                                 ; and one number
  jz        .Look_Up_Done                                       ; branch if there is none
  cmp       [r10+Picture.name], rcx                             ; is it this name?
  jne       .Look_Up_Next                                       ; repeat if not
.Look_Up_Done:
  ret                                                           ; return to caller

;
; @brief   Gets a picture, new or from before.
;
; @details The second value is the function that can paint it.
;
; @param   rcx  name, packed
; @param   rdx  address of the function
; @retval  eax  number of the picture
;
Get_Picture:
.Get_Picture_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the name
  mov       r12, rdx                                            ; keep the function
  xor       eax, eax                                            ; expect no picture
  test      rbx, rbx                                            ; is there a name?
  jz        .Get_Picture_Pop_Registers                          ; branch if not
  cmp       rbx, [Name_None]                                    ; does it mean no picture?
  je        .Get_Picture_Pop_Registers                          ; branch if it does
  call      Look_Up                                             ; do we have it already?
  test      eax, eax                                            ; is there a number?
  jnz       .Get_Picture_Pop_Registers                          ; branch if there is
  mov       [Middle], rax                                       ; no places yet, rax is 0
  mov       rcx, rbx                                            ; load the name
  call      r12                                                 ; paint it
  test      eax, eax                                            ; did it work?
  jnz       .Get_Picture_Send                                   ; branch if it did
  call      Paint_Fault                                         ; everybody should see it
.Get_Picture_Send:
  mov       rcx, rbx                                            ; load the name
  call      Send_Canvas                                         ; send it to the card
.Get_Picture_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Gets a picture for floors.
;
; @details The names of floors are not the names of walls.
;
; @param   rcx  name, packed
; @retval  eax  number of the picture
;
Get_Flat:
.Get_Flat_Jump:
  lea       rdx, [Paint_Flat]                                   ; this function can paint it
  jmp       Get_Picture                                         ; its ret goes to our caller

;
; @brief   Gets a picture for walls.
;
; @details It comes from the list TEXTURE2.
;
; @param   rcx  name, packed
; @retval  eax  number of the picture
;
Get_Wall:
.Get_Wall_Jump:
  lea       rdx, [Paint_Wall]                                   ; this function can paint it
  jmp       Get_Picture                                         ; its ret goes to our caller

;
; @brief   Gets a picture of a thing.
;
; @details It comes from a single patch.
;
; @param   rcx  name, packed
; @retval  eax  number of the picture
;
Get_Sprite:
.Get_Sprite_Jump:
  lea       rdx, [Paint_Sprite]                                 ; this function can paint it
  jmp       Get_Picture                                         ; its ret goes to our caller

;
; @brief   Loads all pictures of the map.
;
; @details Then every room and every side knows its numbers.
;
; @param   None
; @retval  None
;
Load_Pictures:
.Load_Pictures_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rbx, [Sector_List+List.items]                       ; begin with the first room
  mov       r12d, [Sector_List+List.count]                      ; load the number of rooms
.Load_Pictures_Room:
  mov       rcx, [rbx+Sector.floor_name]                        ; load the name on the floor
  call      Get_Flat                                            ; get the picture
  mov       [rbx+Sector.floor_picture], eax                     ; store its number
  mov       rcx, [rbx+Sector.ceiling_name]                      ; load the name on the ceiling
  call      Get_Flat                                            ; get the picture
  mov       [rbx+Sector.ceiling_picture], eax                   ; store its number
  add       rbx, Sector_size                                    ; go to the next room
  dec       r12d                                                ; one less to do
  jnz       .Load_Pictures_Room                                 ; repeat for all
  mov       rbx, [Side_List+List.items]                         ; begin with the first side
  mov       r12d, [Side_List+List.count]                        ; load the number of sides
.Load_Pictures_Side:
  mov       rcx, [rbx+Side.upper_name]                          ; load the name above
  call      Get_Wall                                            ; get the picture
  mov       [rbx+Side.upper], eax                               ; store its number
  mov       rcx, [rbx+Side.lower_name]                          ; load the name below
  call      Get_Wall                                            ; get the picture
  mov       [rbx+Side.lower], eax                               ; store its number
  mov       rcx, [rbx+Side.middle_name]                         ; load the name in the middle
  call      Get_Wall                                            ; get the picture
  mov       [rbx+Side.middle], eax                              ; store its number
  add       rbx, Side_size                                      ; go to the next side
  dec       r12d                                                ; one less to do
  jnz       .Load_Pictures_Side                                 ; repeat for all
.Load_Pictures_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller
