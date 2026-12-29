# Week 91: Things: Eight Sides, Solid Bodies and New Things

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

- Explain why a flat picture always faces you
- Describe all kinds of things in one table
- Choose one of eight pictures from two angles
- Add things to a world while it runs

This week belongs to **Chapter 63: Things: pictures that face you** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the second half of the chapter.

## Review from Week 90

Last week was about *Things: Flat Pictures That Always Face You*. You should be able to explain these sentences in your own words:

- A sprite is a flat picture that turns to the eye
- The right arrow of the eye gives its left and right edge
- One table describes all kinds of things
- A new kind is a new row

---

## Part 1: Eight sides

A lamp looks the same from all sides. An enemy doesn’t. So the artists drew it from eight sides, and the names tell which one it is:

![Figure](img/WEEK091-FIG01.svg)

*One lump for two sides. That saves nearly half of the memory.*

Side 1 is the front, side 5 is the back. Side 2 seen in a mirror is side 8. The engine swaps left and right with one bit, `MIRROR`.

Which side do we see? It depends on two angles: from where we look, and where the thing looks. **Only the difference counts.** A full turn has 360 degrees, so one side has 45. Half a side is added, so that the front is in the middle of its piece:

**`engine/thing.asm`**

```nasm
  call      Angle_Of                                            ; from where do we look?
  subss     xmm0, [rbx+Body.angle]                              ; compare with where it looks
  addss     xmm0, [Half_Turn]                                   ; its face is side 0
  mulss     xmm0, [Side_Size]                                   ; as a number of sides
  addss     xmm0, [Eight]                                       ; never below 0
  cvttss2si eax, xmm0                                           ; cut off what is behind the point
  and       eax, 7                                              ; after 7 comes 0
  mov       [Side_Now], eax                                     ; keep the side
```

> **Stop and predict**
>
> An enemy looks to the west, and you stand in the west and look at it. Which side do you see? And after you have walked around it?

You see the front, side 1, and later the back, side 5. The `and eax, 7` makes the circle closed: after 7 comes 0 again. You remember this trick from the ring in chapter 21.

---

## Part 2: Solid things

Barrels and enemies are in the way. We could calculate with them as with walls. But there is something simpler: whenever the player is too near, `Push_Player` pushes the player **out**, exactly as far as needed. Both are circles, so it is enough to compare the way between their middles with the sum of their radii.

And the push is done with `Move_Body`. So nobody is ever pushed into a wall.

---

## Part 3: The code of this lesson

**`engine/thing.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Angle_Of                                                 ; finds the angle of a direction
extern Corners                                                  ; corners of the shape to draw
extern Draw_Shape                                               ; draws the shape in Corners
extern Drop_Body                                                ; puts a body on the floor at once
extern Eye                                                      ; where the player looks from
extern Find_Room                                                ; finds the room at a place
extern Get_Sprite                                               ; gets a picture of a thing
extern Length                                                   ; measures the length of an arrow
extern Lump_Count                                               ; number of lumps in the table
extern Lumps                                                    ; table with all lumps
extern memset                                                   ; fills memory with one byte
extern Move_Body                                                ; moves a body along the walls
extern Pictures                                                 ; table with all pictures
extern Place_List                                               ; all things that the map asks for
extern Player                                                   ; the player as a body
extern Step                                                     ; seconds since the last picture
extern To_Right                                                 ; arrow to the right of the eye

global Things                                                   ; all things of the running game
global Add_Thing                                                ; puts a new thing on the map
global Load_Things                                              ; puts all things in their places
global Draw_Things                                              ; draws all things
global Step_Things                                              ; runs all items and effects

MOST_KINDS                    equ 32                            ; room for kinds
MOST_FRAMES                   equ 32                            ; pictures of one kind
MIRROR                        equ 0x8000                        ; this bit marks a mirror picture

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Kinds:
  dd        3004, 'POSS', SOLID | ENEMY                         ; soldier
  dd        20.0, 56.0, 20, 800.0, 9, 75.0                      ; size, health and fight
  dd        0, 11, 7                                            ; gift, amount and pictures
  dd        9, 'SPOS', SOLID | ENEMY                            ; soldier with a shotgun
  dd        20.0, 56.0, 30, 700.0, 15, 70.0                     ; size, health and fight
  dd        0, 11, 7                                            ; gift, amount and pictures
  dd        3001, 'TROO', SOLID | ENEMY                         ; imp, it bites
  dd        20.0, 56.0, 60, 68.0, 18, 100.0                     ; size, health and fight
  dd        0, 12, 8                                            ; gift, amount and pictures
  dd        3002, 'SARG', SOLID | ENEMY                         ; demon, it bites hard
  dd        30.0, 56.0, 150, 72.0, 24, 150.0                    ; size, health and fight
  dd        0, 13, 8                                            ; gift, amount and pictures
  dd        2001, 'SHOT', ITEM                                  ; shotgun
  dd        20.0, 16.0, 0, 0.0, 0, 0.0                          ; size, health and fight
  dd        GIVES_SHOTGUN, 8, 1                                 ; gift, amount and pictures
  dd        2007, 'CLIP', ITEM                                  ; bullets
  dd        20.0, 16.0, 0, 0.0, 0, 0.0                          ; size, health and fight
  dd        GIVES_BULLETS, 10, 1                                ; gift, amount and pictures
  dd        2008, 'SHEL', ITEM                                  ; shells
  dd        20.0, 16.0, 0, 0.0, 0, 0.0                          ; size, health and fight
  dd        GIVES_SHELLS, 4, 1                                  ; gift, amount and pictures
  dd        2011, 'STIM', ITEM                                  ; small health
  dd        20.0, 16.0, 0, 0.0, 0, 0.0                          ; size, health and fight
  dd        GIVES_HEALTH, 10, 1                                 ; gift, amount and pictures
  dd        2012, 'MEDI', ITEM                                  ; large health
  dd        20.0, 16.0, 0, 0.0, 0, 0.0                          ; size, health and fight
  dd        GIVES_HEALTH, 25, 1                                 ; gift, amount and pictures
  dd        2014, 'BON1', ITEM                                  ; a little health
  dd        20.0, 16.0, 0, 0.0, 0, 0.0                          ; size, health and fight
  dd        GIVES_HEALTH, 1, 4                                  ; gift, amount and pictures
  dd        2018, 'ARM1', ITEM                                  ; green armor
  dd        20.0, 16.0, 0, 0.0, 0, 0.0                          ; size, health and fight
  dd        GIVES_ARMOR, 100, 2                                 ; gift, amount and pictures
  dd        2028, 'COLU', SOLID                                 ; lamp
  dd        16.0, 48.0, 0, 0.0, 0, 0.0                          ; size, health and fight
  dd        0, 0, 1                                             ; gift, amount and pictures
  dd        2035, 'BAR1', SOLID                                 ; barrel
  dd        10.0, 42.0, 0, 0.0, 0, 0.0                          ; size, health and fight
  dd        0, 0, 2                                             ; gift, amount and pictures
  dd        5000, 'PUFF', EFFECT                                ; dust of a bullet
  dd        1.0, 1.0, 0, 0.0, 0, 0.0                            ; size, health and fight
  dd        0, 0, 4                                             ; gift, amount and pictures
  dd        5001, 'BLUD', EFFECT                                ; blood
  dd        1.0, 1.0, 0, 0.0, 0, 0.0                            ; size, health and fight
  dd        0, 0, 3                                             ; gift, amount and pictures
Kinds_End:
Half_Turn:
  dd        202.5                                               ; half a turn and half of one side
Side_Size:
  dd        0.022222222                                         ; one divided by 45 degrees
Eight:
  dd        8.0                                                 ; one full turn has eight sides
Whole_One:
  dd        1.0                                                 ; the last row or column
Item_Rate:
  dd        5.0                                                 ; pictures of an item in one second
Effect_Rate:
  dd        14.0                                                ; effect pictures in one second

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
  alignb    8                                                   ; begin at a multiple of 8
Things:
  resb      MOST_THINGS*Thing_size                              ; room for all of them
Kind_Loaded:
  resd      MOST_KINDS                                          ; 1 if the pictures are there
Looks:
  resw      MOST_KINDS*MOST_FRAMES*8                            ; number of the picture of a side
Side_Now:
  resd      1                                                   ; side that we see
Thin:
  resd      2                                                   ; from the middle to both edges

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Finds a kind by its number in the editor.
;
; @details A number that nobody knows gives 0.
;
; @param   ecx  number
; @retval  rax  address of the kind, or 0
;
Find_Kind:
.Find_Kind_Start:
  lea       rax, [Kinds]                                        ; begin with the first kind
  lea       r10, [Kinds_End]                                    ; load address behind the last one
.Find_Kind_Next:
  cmp       [rax+Kind.type], ecx                                ; is it this one?
  je        .Find_Kind_Done                                     ; branch if it is
  add       rax, Kind_size                                      ; go to the next one
  cmp       rax, r10                                            ; compare with the end
  jb        .Find_Kind_Next                                     ; repeat
  xor       eax, eax                                            ; nobody knows this number
.Find_Kind_Done:
  ret                                                           ; return to caller

;
; @brief   Gives the place of a kind in the table.
;
; @details The first one has number 0.
;
; @param   rcx  address of the kind
; @retval  eax  number
;
Kind_Number:
.Kind_Number_Start:
  mov       rax, rcx                                            ; copy the address
  lea       r10, [Kinds]                                        ; load address of the first one
  sub       rax, r10                                            ; bytes before it
  xor       edx, edx                                            ; div needs edx
  mov       r10d, Kind_size                                     ; load the bytes of one kind
  div       r10d                                                ; how many kinds are that?
  ret                                                           ; return to caller

;
; @brief   Keeps the picture for one side of a kind.
;
; @details Side 0 means that all eight sides look the same.
;
; @param   ecx  number of the kind
; @param   edx  letter of the picture
; @param   r8d  letter of the side
; @param   r9d  number to keep
; @retval  None
;
Put_Look:
.Put_Look_Start:
  sub       edx, 'A'                                            ; A is picture 0
  cmp       edx, MOST_FRAMES                                    ; compare with the room
  jae       .Put_Look_Done                                      ; branch if there is none
  imul      r10d, ecx, MOST_FRAMES*8                            ; places before this kind
  lea       r10d, [r10+rdx*8]                                   ; places before this picture
  lea       r11, [Looks]                                        ; load address of the table
  lea       r10, [r11+r10*2]                                    ; two bytes for each place
  sub       r8d, '1'                                            ; side 1 is place 0
  js        .Put_Look_All                                       ; branch if it was side 0
  cmp       r8d, 8                                              ; compare with the number of sides
  jae       .Put_Look_Done                                      ; branch if it makes no sense
  mov       [r10+r8*2], r9w                                     ; keep it for this side
  ret                                                           ; return to caller
.Put_Look_All:
  mov       r11d, 7                                             ; begin with the last side
.Put_Look_Next:
  mov       [r10+r11*2], r9w                                    ; keep it for this side
  dec       r11d                                                ; go to the side before
  jns       .Put_Look_Next                                      ; repeat for all eight
.Put_Look_Done:
  ret                                                           ; return to caller

;
; @brief   Loads all pictures of a kind.
;
; @details POSSA2A8 is picture A from side 2, and from side 8 as in a mirror.
;
; @param   rcx  address of the kind
; @retval  None
;
Load_Kind:
.Load_Kind_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  push      r14                                                 ; push r14 to the stack
  push      r15                                                 ; push r15 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       r14d, [rcx+Kind.name]                               ; keep the first four letters
  call      Kind_Number                                         ; which number is it?
  mov       r15d, eax                                           ; keep it
  lea       r10, [Kind_Loaded]                                  ; load address of the marks
  cmp       dword [r10+r15*4], 0                                ; are the pictures there already?
  jne       .Load_Kind_Pop_Registers                            ; branch if they are
  mov       dword [r10+r15*4], 1                                ; they will be there now
  lea       rbx, [Lumps]                                        ; begin with the first lump
  mov       r12d, [Lump_Count]                                  ; load the number of lumps
.Load_Kind_Next:
  cmp       [rbx+Lump.name], r14d                               ; do the first four letters fit?
  jne       .Load_Kind_Skip                                     ; branch if not
  mov       rcx, [rbx+Lump.name]                                ; load the whole name
  call      Get_Sprite                                          ; get the picture
  mov       r13d, eax                                           ; keep its number
  mov       ecx, r15d                                           ; load the number of the kind
  movzx     edx, byte [rbx+Lump.name+4]                         ; load the letter of the picture
  movzx     r8d, byte [rbx+Lump.name+5]                         ; load the letter of the side
  mov       r9d, r13d                                           ; load the number of the picture
  call      Put_Look                                            ; keep it
  cmp       byte [rbx+Lump.name+6], 0                           ; is it good for a second side?
  je        .Load_Kind_Skip                                     ; branch if not
  mov       ecx, r15d                                           ; load the number of the kind
  movzx     edx, byte [rbx+Lump.name+6]                         ; load the letter of the picture
  movzx     r8d, byte [rbx+Lump.name+7]                         ; load the letter of the side
  mov       r9d, r13d                                           ; load the number of the picture
  or        r9d, MIRROR                                         ; as in a mirror
  call      Put_Look                                            ; keep it
.Load_Kind_Skip:
  add       rbx, Lump_size                                      ; go to the next lump
  dec       r12d                                                ; one less to do
  jnz       .Load_Kind_Next                                     ; repeat for all
.Load_Kind_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       r15                                                 ; pop r15 from the stack
  pop       r14                                                 ; pop r14 from the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Puts a new thing on the map.
;
; @details It gets the first free entry of the table.
;
; @param   ecx  number of its kind
; @param   rdx  address of X and Y
; @retval  rax  address of the thing, or 0
;
Add_Thing:
.Add_Thing_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       r12, rdx                                            ; keep the address
  call      Find_Kind                                           ; which kind is it?
  mov       r11, rax                                            ; keep the kind
  test      rax, rax                                            ; does anybody know it?
  jz        .Add_Thing_Pop_Registers                            ; branch if not
  lea       rbx, [Things]                                       ; begin with the first entry
  mov       r10d, MOST_THINGS                                   ; load the number of entries
.Add_Thing_Next:
  cmp       qword [rbx+Thing.kind], 0                           ; is it free?
  je        .Add_Thing_Found                                    ; branch if it is
  add       rbx, Thing_size                                     ; go to the next one
  dec       r10d                                                ; one less to look at
  jnz       .Add_Thing_Next                                     ; repeat
  xor       eax, eax                                            ; all are used
  jmp       .Add_Thing_Pop_Registers                            ; done
.Add_Thing_Found:
  mov       [rbx+Thing.kind], r11                               ; store the kind
  mov       rax, [r12]                                          ; load X and Y at once
  mov       [rbx+Body.x], rax                                   ; store both
  mov       dword [rbx+Body.angle], 0                           ; it looks to the east
  mov       eax, [r11+Kind.radius]                              ; load the radius
  mov       [rbx+Body.radius], eax                              ; store it
  mov       eax, [r11+Kind.height]                              ; load the height
  mov       [rbx+Body.height], eax                              ; store it
  mov       dword [rbx+Body.fall], 0                            ; it doesn't fall
  mov       dword [rbx+Thing.state], WAITS                      ; it waits
  mov       eax, [r11+Kind.health]                              ; load the health
  mov       [rbx+Thing.health], eax                             ; store it
  mov       dword [rbx+Thing.clock], 0                          ; no time has gone by
  mov       dword [rbx+Thing.frame], 0                          ; begin with picture A
  mov       dword [rbx+Thing.aim], 0                            ; think at once
  mov       eax, [r11+Kind.flags]                               ; load the flags
  mov       [rbx+Thing.flags], eax                              ; store them
  mov       rcx, r11                                            ; load the kind
  call      Load_Kind                                           ; load its pictures
  mov       rcx, rbx                                            ; load the thing
  call      Drop_Body                                           ; put it on the floor
  mov       rax, rbx                                            ; load the result
.Add_Thing_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Puts all things in their places.
;
; @details Things for a game with others stay away.
;
; @param   None
; @retval  None
;
Load_Things:
.Load_Things_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [Things]                                       ; load address of the entries
  xor       edx, edx                                            ; fill them with zeros
  mov       r8d, MOST_THINGS*Thing_size                         ; load the number of bytes
  call      memset                                              ; clear them
  mov       rbx, [Place_List+List.items]                        ; begin with the first one
  mov       r12d, [Place_List+List.count]                       ; load their number
.Load_Things_Next:
  test      r12d, r12d                                          ; are there more?
  jz        .Load_Things_Effects                                ; branch if not
  test      dword [rbx+Place.flags], 16                         ; only for a game with others?
  jnz       .Load_Things_Skip                                   ; branch if it is
  test      dword [rbx+Place.flags], 2                          ; is it there at middle skill?
  jz        .Load_Things_Skip                                   ; branch if not
  mov       ecx, [rbx+Place.type]                               ; load the number of the kind
  mov       rdx, rbx                                            ; X and Y are at the start
  call      Add_Thing                                           ; put it on the map
  test      rax, rax                                            ; did it work?
  jz        .Load_Things_Skip                                   ; branch if not
  mov       r10d, [rbx+Place.angle]                             ; load the angle
  mov       [rax+Body.angle], r10d                              ; it looks there
.Load_Things_Skip:
  add       rbx, Place_size                                     ; go to the next one
  dec       r12d                                                ; one less to do
  jmp       .Load_Things_Next                                   ; repeat
.Load_Things_Effects:
  mov       ecx, DUST                                           ; load the number of the dust
  call      Find_Kind                                           ; find it
  mov       rcx, rax                                            ; load the kind
  call      Load_Kind                                           ; load its pictures already now
  mov       ecx, BLOOD                                          ; load the number of the blood
  call      Find_Kind                                           ; find it
  mov       rcx, rax                                            ; load the kind
  call      Load_Kind                                           ; load its pictures
.Load_Things_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Finds the picture that a thing shows us.
;
; @details It depends on where we stand and where the thing looks.
;
; @param   rcx  address of the thing
; @retval  eax  number of the picture, maybe with MIRROR
;
Find_Look:
.Find_Look_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the thing
  movss     xmm0, [rbx+Body.x]                                  ; load X
  subss     xmm0, [Eye]                                         ; way from the eye, X
  movss     xmm1, [rbx+Body.y]                                  ; load Y
  subss     xmm1, [Eye+4]                                       ; way from the eye, Y
  call      Angle_Of                                            ; from where do we look?
  subss     xmm0, [rbx+Body.angle]                              ; compare with where it looks
  addss     xmm0, [Half_Turn]                                   ; its face is side 0
  mulss     xmm0, [Side_Size]                                   ; as a number of sides
  addss     xmm0, [Eight]                                       ; never below 0
  cvttss2si eax, xmm0                                           ; cut off what is behind the point
  and       eax, 7                                              ; after 7 comes 0
  mov       [Side_Now], eax                                     ; keep the side
  mov       rcx, [rbx+Thing.kind]                               ; load the kind
  call      Kind_Number                                         ; which number is it?
  imul      eax, eax, MOST_FRAMES                               ; pictures before this kind
  add       eax, [rbx+Thing.frame]                              ; the picture of now
  shl       eax, 3                                              ; eight sides for each
  add       eax, [Side_Now]                                     ; and our side
  lea       r10, [Looks]                                        ; load address of the table
  movzx     eax, word [r10+rax*2]                               ; load the number of the picture
.Find_Look_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Draws a thing as a picture that stands upright.
;
; @details It always turns to the eye.
;
; @param   rcx  address of the thing
; @retval  None
;
Draw_Thing:
.Draw_Thing_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the thing
  call      Find_Look                                           ; which picture is it?
  mov       r12d, eax                                           ; keep it with its mark
  and       eax, MIRROR-1                                       ; without the mark
  jz        .Draw_Thing_Pop_Registers                           ; branch if there is none
  mov       r13d, eax                                           ; copy the number
  shl       r13, 5                                              ; 32 bytes for each picture
  lea       r10, [Pictures]                                     ; load address of the table
  add       r13, r10                                            ; address of this picture
  cvtsi2ss  xmm0, dword [r13+Picture.left]                      ; load what is left of the middle
  cvtsi2ss  xmm1, dword [r13+Picture.width]                     ; load the width
  subss     xmm1, xmm0                                          ; what is right of the middle
  movss     [Thin+4], xmm1                                      ; keep it
  xorps     xmm1, xmm1                                          ; load 0
  subss     xmm1, xmm0                                          ; left is minus
  movss     [Thin], xmm1                                        ; keep it
  cvtsi2ss  xmm2, dword [r13+Picture.top]                       ; load what is above the feet
  cvtsi2ss  xmm3, dword [r13+Picture.height]                    ; load the height
  test      dword [rbx+Thing.flags], EFFECT                     ; does it float in the air?
  jnz       .Draw_Thing_Height                                  ; branch if it does
  maxss     xmm2, xmm3                                          ; nothing sinks into the floor
.Draw_Thing_Height:
  addss     xmm2, [rbx+Body.z]                                  ; height of the upper edge
  movaps    xmm4, xmm2                                          ; copy it
  subss     xmm4, xmm3                                          ; height of the lower edge
  lea       r10, [Corners]                                      ; load address of the shape
  movss     [r10+Corner.z], xmm4                                ; corner 0 is at the bottom
  movss     [r10+Corner_size+Corner.z], xmm2                    ; corner 1 is at the top
  movss     [r10+Corner_size*2+Corner.z], xmm2                  ; corner 2 is at the top
  movss     [r10+Corner_size*3+Corner.z], xmm4                  ; corner 3 is at the bottom
  mov       r11d, [Whole_One]                                   ; load 1.0
  mov       [r10+Corner.v], r11d                                ; the last row of the picture
  mov       dword [r10+Corner_size+Corner.v], 0                 ; the first row
  mov       dword [r10+Corner_size*2+Corner.v], 0               ; the first row
  mov       [r10+Corner_size*3+Corner.v], r11d                  ; the last row
  xor       eax, eax                                            ; the left edge is column 0
  test      r12d, MIRROR                                        ; is it a mirror picture?
  cmovnz    eax, r11d                                           ; then left is right
  mov       [r10+Corner.u], eax                                 ; corner 0 is left
  mov       [r10+Corner_size+Corner.u], eax                     ; corner 1 is left
  xor       eax, r11d                                           ; the other edge
  mov       [r10+Corner_size*2+Corner.u], eax                   ; corner 2 is right
  mov       [r10+Corner_size*3+Corner.u], eax                   ; corner 3 is right
  mov       rcx, rbx                                            ; load the thing
  movss     xmm0, [Thin]                                        ; load the way to the left edge
  call      Side_Step                                           ; go there
  movss     [Corners+Corner.x], xmm0                            ; store X of corner 0
  movss     [Corners+Corner.y], xmm1                            ; store Y of corner 0
  movss     [Corners+Corner_size+Corner.x], xmm0                ; store X of corner 1
  movss     [Corners+Corner_size+Corner.y], xmm1                ; store Y of corner 1
  mov       rcx, rbx                                            ; load the thing
  movss     xmm0, [Thin+4]                                      ; load the way to the right edge
  call      Side_Step                                           ; go there
  movss     [Corners+Corner_size*2+Corner.x], xmm0              ; store X of corner 2
  movss     [Corners+Corner_size*2+Corner.y], xmm1              ; store Y of corner 2
  movss     [Corners+Corner_size*3+Corner.x], xmm0              ; store X of corner 3
  movss     [Corners+Corner_size*3+Corner.y], xmm1              ; store Y of corner 3
  movss     xmm0, [rbx+Body.x]                                  ; load X
  movss     xmm1, [rbx+Body.y]                                  ; load Y
  call      Find_Room                                           ; which room is there?
  mov       r8d, [rax+Sector.light]                             ; load its light
  mov       ecx, r12d                                           ; load the picture
  and       ecx, MIRROR-1                                       ; without the mark
  mov       edx, 4                                              ; four corners
  call      Draw_Shape                                          ; draw it
.Draw_Thing_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Goes from a thing to the right, as the eye sees it.
;
; @details Minus goes to the left.
;
; @param   rcx  address of the thing
; @param   xmm0  units
; @retval  xmm0  X, xmm1 Y
;
Side_Step:
.Side_Step_Start:
  movss     xmm1, [To_Right+4]                                  ; load the arrow to the right, Y
  mulss     xmm1, xmm0                                          ; so far
  addss     xmm1, [rcx+Body.y]                                  ; from the thing
  mulss     xmm0, [To_Right]                                    ; the same for X
  addss     xmm0, [rcx+Body.x]                                  ; from the thing
  ret                                                           ; return to caller

;
; @brief   Draws all things.
;
; @details The order doesn't matter, near ones hide far ones.
;
; @param   None
; @retval  None
;
Draw_Things:
.Draw_Things_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rbx, [Things]                                       ; begin with the first entry
  mov       r12d, MOST_THINGS                                   ; load the number of entries
.Draw_Things_Next:
  cmp       qword [rbx+Thing.kind], 0                           ; is it free?
  je        .Draw_Things_Skip                                   ; branch if it is
  mov       rcx, rbx                                            ; load the thing
  call      Draw_Thing                                          ; draw it
.Draw_Things_Skip:
  add       rbx, Thing_size                                     ; go to the next one
  dec       r12d                                                ; one less to do
  jnz       .Draw_Things_Next                                   ; repeat for all
.Draw_Things_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Shows the next picture of an item or effect.
;
; @details Enemies do that themselves.
;
; @param   rcx  address of the thing
; @retval  None
;
Step_Thing:
.Step_Thing_Start:
  mov       r10, [rcx+Thing.kind]                               ; load the kind
  movss     xmm0, [rcx+Thing.clock]                             ; load its time
  addss     xmm0, [Step]                                        ; add the time of this picture
  movss     [rcx+Thing.clock], xmm0                             ; store it
  test      dword [rcx+Thing.flags], EFFECT                     ; is it an effect?
  jnz       .Step_Thing_Effect                                  ; branch if it is
  mulss     xmm0, [Item_Rate]                                   ; as a number of pictures
  cvttss2si eax, xmm0                                           ; cut off what is behind the point
  xor       edx, edx                                            ; div needs edx
  div       dword [r10+Kind.frames]                             ; after the last one the first
  mov       [rcx+Thing.frame], edx                              ; the rest is the picture
  ret                                                           ; return to caller
.Step_Thing_Effect:
  mulss     xmm0, [Effect_Rate]                                 ; as a number of pictures
  cvttss2si eax, xmm0                                           ; cut off what is behind the point
  mov       [rcx+Thing.frame], eax                              ; it is the picture
  cmp       eax, [r10+Kind.frames]                              ; was that the last one?
  jb        .Step_Thing_Done                                    ; branch if not
  mov       qword [rcx+Thing.kind], 0                           ; the entry is free again
.Step_Thing_Done:
  ret                                                           ; return to caller

;
; @brief   Pushes the player out of a solid thing.
;
; @details Walls still stop the player on the way.
;
; @param   rcx  address of the thing
; @retval  None
;
Push_Player:
.Push_Player_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  movss     xmm0, [Player+Body.x]                               ; load X
  subss     xmm0, [rcx+Body.x]                                  ; arrow from the thing, X
  movss     xmm1, [Player+Body.y]                               ; load Y
  subss     xmm1, [rcx+Body.y]                                  ; arrow from the thing, Y
  movaps    xmm4, xmm0                                          ; keep X
  movaps    xmm5, xmm1                                          ; keep Y
  call      Length                                              ; how far is it?
  movss     xmm2, [rcx+Body.radius]                             ; load one radius
  addss     xmm2, [Player+Body.radius]                          ; and the other one
  subss     xmm2, xmm0                                          ; how much is missing?
  xorps     xmm3, xmm3                                          ; load 0
  comiss    xmm2, xmm3                                          ; is anything missing?
  jbe       .Push_Player_Pop_Registers                          ; branch if not
  comiss    xmm0, xmm3                                          ; are both at the same place?
  jbe       .Push_Player_Pop_Registers                          ; branch if they are
  divss     xmm2, xmm0                                          ; as a part of the arrow
  mulss     xmm4, xmm2                                          ; way to go, X
  mulss     xmm5, xmm2                                          ; way to go, Y
  movaps    xmm0, xmm4                                          ; load X
  movaps    xmm1, xmm5                                          ; load Y
  lea       rcx, [Player]                                       ; load the player
  call      Move_Body                                           ; push
.Push_Player_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Runs all items and effects.
;
; @details Enemies run in a part of their own.
;
; @param   None
; @retval  None
;
Step_Things:
.Step_Things_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rbx, [Things]                                       ; begin with the first entry
  mov       r12d, MOST_THINGS                                   ; load the number of entries
.Step_Things_Next:
  cmp       qword [rbx+Thing.kind], 0                           ; is it free?
  je        .Step_Things_Skip                                   ; branch if it is
  test      dword [rbx+Thing.flags], SOLID                      ; is it in the way?
  jz        .Step_Things_Picture                                ; branch if not
  mov       rcx, rbx                                            ; load the thing
  call      Push_Player                                         ; keep the player out
.Step_Things_Picture:
  mov       r10, [rbx+Thing.kind]                               ; load the kind
  test      dword [r10+Kind.flags], ENEMY                       ; is it an enemy?
  jnz       .Step_Things_Skip                                   ; branch if it is
  mov       rcx, rbx                                            ; load the thing
  call      Step_Thing                                          ; show its next picture
.Step_Things_Skip:
  add       rbx, Thing_size                                     ; go to the next one
  dec       r12d                                                ; one less to do
  jnz       .Step_Things_Next                                   ; repeat for all
.Step_Things_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller
```

**`WEEK091/things.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Close_Screen                                             ; closes the window
extern Draw_Floors                                              ; draws all floors and ceilings
extern Draw_Things                                              ; draws all things
extern Draw_Walls                                               ; draws all walls of the map
extern Drop_Body                                                ; puts a body on the floor at once
extern Fall_Body                                                ; lets a body stand or fall
extern IsKeyPressed                                             ; asks if a key was just pressed
extern Load_Colors                                              ; loads the 256 colors of the game
extern Load_Light                                               ; builds our shader
extern Load_Map                                                 ; loads all lists of a map
extern Load_Pictures                                            ; loads all pictures of the map
extern Load_Things                                              ; puts all things in their places
extern Make_Floors                                              ; cuts the whole map into pieces
extern Move_Body                                                ; moves a body along the walls
extern Move_Doors                                               ; moves all doors and lifts
extern Move_X                                                   ; way to go in this picture, X
extern Move_Y                                                   ; way to go in this picture, Y
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Place_Player                                             ; puts the player on the start
extern Player                                                   ; the player as a body
extern Set_Eye                                                  ; puts the eye above the player
extern Show_Picture                                             ; shows the finished picture
extern Start_Light                                              ; lets our shader draw
extern Start_View                                               ; lets the card draw the view
extern Step_Things                                              ; runs all items and effects
extern Stop_Light                                               ; lets the usual shader draw
extern Stop_View                                                ; goes back to flat drawing
extern Turn_Player                                              ; turns the player
extern Use_Hand                                                 ; uses what is in front of us
extern Walk_Player                                              ; finds the way of the player

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Things", 0                                         ; title of the window
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; colors, things and sounds
File_Pictures:
  db        "../wads/otex.wad", 0                               ; pictures for walls and floors
File_Map:
  db        "../wads/book.wad", 0                               ; our map
Name_Of_Map:
  db        "MAP01", 0                                          ; name of the map
My_Place:
  dd        620.0, 256.0                                        ; X and Y of the start
My_Angle:
  dd        20.0                                                ; it looks there

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Walks through the map with all its things.
;
; @details The things come from the map, the pictures from the WAD.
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
  call      Load_Light                                          ; build the shader
  call      Load_Things                                         ; put things in place
  call      Place_Player                                        ; go to the start
  lea       rcx, [Player]                                       ; load the player
  call      Drop_Body                                           ; stand on the floor
  mov       rax, [My_Place]                                     ; load X and Y at once
  mov       [Player+Body.x], rax                                ; stand there
  mov       eax, [My_Angle]                                     ; load the angle
  mov       [Player+Body.angle], eax                            ; look there
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  call      Turn_Player                                         ; where does the player look?
  call      Walk_Player                                         ; where does the player go?
  lea       rcx, [Player]                                       ; load the player
  movss     xmm0, [Move_X]                                      ; load the way, X
  movss     xmm1, [Move_Y]                                      ; load the way, Y
  call      Move_Body                                           ; go there, if there is room
  lea       rcx, [Player]                                       ; load the player
  call      Fall_Body                                           ; stand on the floor, or fall
  mov       ecx, 'E'                                            ; load the key
  call      IsKeyPressed                                        ; was it just pressed?
  test      al, al                                              ; is the answer no?
  jz        .main_Doors                                         ; branch if it is
  call      Use_Hand                                            ; use what is in front
.main_Doors:
  call      Move_Doors                                          ; doors and lifts go on
  call      Step_Things                                         ; items turn, lamps are solid
  call      Set_Eye                                             ; the eye follows
  call      Start_View                                          ; now corners are places on the map
  call      Start_Light                                         ; our shader draws
  call      Draw_Walls                                          ; draw all walls
  call      Draw_Floors                                         ; draw floors and ceilings
  call      Draw_Things                                         ; draw all things
  call      Stop_Light                                          ; the usual shader draws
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

![things](things.png)

*Soldiers, bullets, and far behind on the stairs an imp.*

> **Try it**
>
> 1. Walk around a soldier. Count the pictures.
> 2. Run against a barrel or a lamp at an angle. What happens?
> 3. Give the lamp the flags `SOLID | ITEM`. What does the engine do with it? (It is no real item until chapter 66.)

---

## Part 4: Common mistakes

- **Too many or too few sides.** A lump like `BAR1A0` has the side 0: it means all eight.
- **The thing sinks into the floor.** Its picture reaches a little below its feet. `maxss` in `Draw_Thing` lifts it.
- **The table is full.** `Add_Thing` gives back 0 then. If you use this 0 as an address, the program crashes.
- **`Load_Things` before `Load_Map`.** There are no places yet.

See every line of the programs of this chapter at work in [WEEK091a.md](WEEK091a.md).

---

## Part 5: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Read names

What do these names tell you? `POSSA1`, `SARGB3B7`, `COLUA0`, `TROOC5`. (`COLU` is a lamp.)

### 2. Which side?

An enemy looks to the east. You stand **a)** in the east of it, **b)** in the west, **c)** in the north. From which side do you see it: from the front, from the back, or from its left?

### 3. How much memory?

An enemy has 4 pictures for walking and 2 for shooting, each from 8 sides. How many lumps are that without mirrors? How many are needed with mirrors? (Sides 1 and 5 have no partner.)

### 4. Be the repair shop

In `broken.asm` the hall is empty: no enemies, no items, no lamps. `Load_Things` is there. What is wrong?

### 5. Turntable

Write `turn.asm`. An imp (3001) stands in the start room at (200, 192) and turns by 60 degrees per second. `Add_Thing` gives you its address. Keep it. Then you see all eight sides without walking.

![turn](turn.png)

*Side after side.*

### 6. Barrels

Write `barrels.asm`: 12 barrels (2035) stand in a circle around the start, with a radius of 90 units. Can you still get out? Calculate first how much room there is between two barrels.

![barrels](barrels.png)

*Locked in?*

### 7. Smoke

Write `smoke.asm`. Every 0.05 seconds a new `DUST` appears at (180, 192). All effects rise by 160 units per second. Who takes the old ones away?

![smoke](smoke.png)

*Many short lives look like one cloud.*

### 8. For the game

Write `magnet.asm`. All items fly to the player. In each second, an item goes about two thirds of the way that is left. Why does it get slower and slower? Why do the ones from the balcony float in the air? How would you change that?

![magnet](magnet.png)

*Everything comes to you.*

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 6: Review

1. What is a billboard?
2. Which arrow does the engine need to turn a picture to you?
3. What is the difference between `Kinds` and `Things`?
4. How many degrees belong to one side?
5. What does a name like `TROOA2A8` mean?
6. How does the engine keep you out of a barrel?
7. *Chapter 56:* What is a post?
8. *Chapter 59:* What does `discard` do for enemies?
9. *Chapter 21:* Why does `and eax, 7` give a number from 0 to 7?

---

## Part 7: The Programs of This Week

All programs of this chapter lie in the folder `WEEK091`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK091
```

| Program | What it does |
| --- | --- |
| [barrels.asm](barrels.asm) | Solution: a circle of barrels around the player. *(solution of an exercise)* |
| [broken.asm](broken.asm) | A program with a mistake: the map is empty. |
| [fixed.asm](fixed.asm) | Solution: first comes the map, then come its things. *(solution of an exercise)* |
| [magnet.asm](magnet.asm) | Solution: the player pulls all items near. *(solution of an exercise)* |
| [smoke.asm](smoke.asm) | Solution: smoke rises in front of the player. *(solution of an exercise)* |
| [things.asm](things.asm) | All things stand in their places. |
| [turn.asm](turn.asm) | Solution: an imp turns and shows its eight sides. *(solution of an exercise)* |

A program with the 3D engine is built by the script of the engine:

```powershell
PS> ..\engine\build.ps1 barrels
PS> .\barrels.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK091a.md](WEEK091a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [63-things.pdf](../textbook/steps/63-things.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. Two angles choose one of eight pictures.
2. Mirrored pictures save half of the work.
3. Solid things stop a body.
4. New things can appear while the world runs.

---

## Glossary

|                 |                                                 |
| --------------- | ----------------------------------------------- |
| **billboard**   | A flat picture that always turns to you.        |
| **data-driven** | The differences are in tables, not in the code. |
| **frame**       | One picture of a movement.                      |
| **effect**      | A thing that ends by itself, like dust.         |

---

## Additional Resources

- [Slides of this week](WEEK091-SLIDES.pdf)
- [Every step in GDB](WEEK091a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/63-things.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 90](../WEEK090/WEEK090.md) | [All weeks](../README.md#syllabus) | [Week 92](../WEEK092/WEEK092.md)
