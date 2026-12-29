# Week 95: Health, Damage and the End of a Level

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

- Let the player take items
- Write numbers and text with pictures
- Begin, win, lose and repeat a level
- Put the whole game into two calls

This week belongs to **Chapter 66: Health, damage and the end of a level** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf).

## Review from Week 94

Last week was about *An Enemy That Thinks: Hunting, Aiming and Pain*. You should be able to explain these sentences in your own words:

- A hunter goes straight and tries another way at a wall
- A pause before the shot is your chance
- Pain interrupts everything
- Simple rules look clever when they meet

---

You can walk, shoot and be shot. But there is no way to win, and no way to lose. This chapter adds the rules. At the end stands a complete game that can play any simple Doom map.

---

## Part 1: Taking things

An item lies on the floor. You come near enough, and it is yours. `Take_Items` measures the way to every item. `Give_Gift` looks at the kind and changes one number: health, armor, bullets or shells.

But look at health closely:

**`engine/health.asm`**

```nasm
.Give_Gift_Health:
  cmp       dword [Health], 100                                 ; is the player healthy?
  jge       .Give_Gift_No                                       ; branch if so
  add       r10d, [Health]                                      ; more health
  mov       r11d, 100                                           ; load the most
  cmp       r10d, r11d                                          ; compare both
  cmovg     r10d, r11d                                          ; never more than that
  mov       [Health], r10d                                      ; store it
  ret                                                           ; return to caller
```

If you are healthy, you **can’t** take a medikit. It stays where it is, and you can come back later when you need it. Without this rule you would waste half of them. And `cmovg` makes sure that nobody gets more than 100.

An item that was taken must disappear. The kind becomes 0, so the entry is free for something new.

---

## Part 2: Writing with pictures

Where do the big red numbers come from? Not from a font. The WAD holds a picture for each digit, `STTNUM0` to `STTNUM9`, and one for each letter.

A number must be cut into digits first. You know how from chapter 28: divide by 10, and the rest is the last digit. This gives the digits from right to left. When we printed text, that was a problem, and we needed a buffer. **Here it is an advantage**: we just begin at the right edge and paint to the left.

**`engine/health.asm`**

```nasm
.Draw_Number_Next:
  mov       eax, ebx                                            ; copy the number
  xor       edx, edx                                            ; div needs edx
  mov       r10d, 10                                            ; load ten
  div       r10d                                                ; the rest is the last digit
  mov       ebx, eax                                            ; keep what is before it
  sub       r12d, DIGIT_WIDTH                                   ; one digit to the left
  lea       r10, [Digits]                                       ; load address of the table
  mov       eax, [r10+rdx*4]                                    ; load the picture
  mov       r8d, r13d                                           ; load Y
  mov       edx, r12d                                           ; load X
  mov       ecx, eax                                            ; load the picture
  call      Draw_Paper                                          ; draw it
  test      ebx, ebx                                            ; is anything left?
  jnz       .Draw_Number_Next                                   ; repeat if there is
```

For the names of the pictures there is a nice trick. The name is a number with 8 bytes, and the digit is its seventh letter. So adding 1 at the right place turns `STTNUM0` into `STTNUM1`:

**`engine/health.asm`**

```nasm
.Load_Screen_Digit:
  mov       rcx, rbx                                            ; load the name
  call      Get_Sprite                                          ; get the picture
  lea       r10, [Digits]                                       ; load address of the table
  mov       [r10+r12*4], eax                                    ; store the number
  mov       rax, 0x1000000000000                                ; one in the seventh letter
  add       rbx, rax                                            ; go to the next digit
  inc       r12d                                                ; count it
  cmp       r12d, 10                                            ; compare with ten
  jb        .Load_Screen_Digit                                  ; repeat for all
```

> **Stop and predict**
>
> Why is the seventh letter changed by adding 0x1000000000000? How many zeros must there be for the first letter, and for the eighth?

One letter is one byte, and one byte is two hex digits. The seventh letter has six letters before it (below it, in memory order), so twelve zeros. For the first letter no zeros, for the eighth fourteen.

Letters have different widths: an I is thin, an M is wide. To put a text into the middle, `Draw_Letters` goes through it twice: first it only measures, then it paints.

---

## Part 3: Red glass

When you are hit, the window turns red for 0.4 seconds. It is a box over the whole window, but not a solid one. The fourth byte of its color is 0x40, a quarter. The card mixes: one quarter red, three quarters of what was there before. You remember this byte from chapter 56.

---

## Part 4: To win, to lose, to begin again

- **To win:** somebody uses a line with the action 11. `Level_Done` becomes 1, and the world stands still.
- **To lose:** the health is 0. The eye sinks to the floor, you can’t move any more, but the enemies still can.
- **To begin again:** the Enter key calls `Start_Level`.

`Start_Level` does everything in the right order: stop all doors, forget the old map, load the new one, cut the floors, load the pictures, put all things in their places, full health, one pistol, go to the start, stand on the floor. Each of these is a function that you wrote. **The order is the only new thing, and it is where most mistakes happen.**

---

## Part 5: One step, one picture

There are two functions at the very top. The first one changes the world, the second one only shows it:

**`engine/health.asm`**

```nasm
.Step_Living_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  call      Turn_Player                                         ; where does the player look?
  call      Walk_Player                                         ; where does the player want to go?
  lea       rcx, [Player]                                       ; load the player
  movss     xmm0, [Move_X]                                      ; load the way, X
  movss     xmm1, [Move_Y]                                      ; load the way, Y
  call      Move_Body                                           ; go there
  lea       rcx, [Player]                                       ; load the player
  call      Fall_Body                                           ; stand on the floor
  mov       ecx, 'E'                                            ; load the key
  call      IsKeyPressed                                        ; was it just pressed?
  test      al, al                                              ; is the answer no?
  jz        .Step_Living_Weapon                                 ; branch if it is
  call      Use_Hand                                            ; use what is in front
.Step_Living_Weapon:
  call      Step_Weapon                                         ; choose and shoot
  call      Take_Items                                          ; take what lies here
  call      Set_Eye                                             ; the eye follows
.Step_Living_Pop_Registers:
```

`Step_Level` moves doors, the player, things and enemies. `Draw_Level_Now` draws all of it. **Never mix both.** If drawing changed the world, the game would be different on a slow computer. And one day you may want to draw without a step, for a pause. Or make steps without drawing, for a server in a network game.

---

## Part 6: The code of this lesson

**`engine/health.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Armor                                                    ; armor of the player
extern Bullets                                                  ; bullets that the player has
extern Clear_Doors                                              ; forgets all doors and lifts
extern Draw_Floors                                              ; draws all floors and ceilings
extern Draw_Paper                                               ; draws a flat picture
extern Draw_Things                                              ; draws all things
extern Draw_Walls                                               ; draws all walls of the map
extern Draw_Weapon                                              ; draws the weapon in the hand
extern DrawRectangle                                            ; draws a filled box
extern Drop_Body                                                ; puts a body on the floor at once
extern Eye                                                      ; where the player looks from
extern Fall_Body                                                ; lets a body stand or fall
extern Free_Map                                                 ; gives the room of the map back
extern Get_Sprite                                               ; gets a picture of a thing
extern Has_Shotgun                                              ; says if the player has a shotgun
extern Health                                                   ; health of the player
extern IsKeyPressed                                             ; asks if a key was just pressed
extern Length                                                   ; measures the length of an arrow
extern Level_Done                                               ; says if the level is finished
extern Load_Map                                                 ; loads all lists of a map
extern Load_Pictures                                            ; loads all pictures of the map
extern Load_Things                                              ; puts all things in their places
extern Make_Floors                                              ; cuts the whole map into pieces
extern Move_Body                                                ; moves a body along the walls
extern Move_Doors                                               ; moves all doors and lifts
extern Move_X                                                   ; way to go in this picture, X
extern Move_Y                                                   ; way to go in this picture, Y
extern Pictures                                                 ; table with all pictures
extern Place_Player                                             ; puts the player on the start
extern Player                                                   ; the player as a body
extern Red_Clock                                                ; seconds that the window stays red
extern Reset_Health                                             ; makes the player healthy
extern Reset_Weapon                                             ; gives the player a new start
extern Set_Eye                                                  ; puts the eye above the player
extern Shells                                                   ; shells that the player has
extern Sounds_Wanted                                            ; sounds that somebody asked for
extern Start_Light                                              ; lets our shader draw
extern Start_View                                               ; lets the card draw the view
extern Step                                                     ; seconds since the last picture
extern Step_Enemies                                             ; runs all enemies for one picture
extern Step_Things                                              ; runs all items and effects
extern Step_Weapon                                              ; reads the keys of the weapon
extern Stop_Light                                               ; lets the usual shader draw
extern Stop_View                                                ; goes back to flat drawing
extern Things                                                   ; all things of the running game
extern Turn_Player                                              ; turns the player
extern Use_Hand                                                 ; uses what is in front of us
extern Walk_Player                                              ; finds the way of the player
extern Weapon_Now                                               ; weapon in the hand

global Load_Screen                                              ; loads numbers and letters
global Draw_Number                                              ; draws a number, digit by digit
global Draw_Letters                                             ; draws text in the middle
global Take_Items                                               ; lets the player take items
global Count_Enemies                                            ; counts the living enemies
global Draw_Status                                              ; draws all numbers
global Draw_Ending                                              ; shows how the level ended
global Step_Level                                               ; runs the whole level
global Draw_Level_Now                                           ; draws the whole level
global Start_Level                                              ; loads a map and begins it

DIGIT_WIDTH                   equ 14                            ; points for one digit
STATUS_TOP                    equ 176                           ; upper edge of the numbers
STATUS_FEET                   equ 193                           ; lower edge of the pictures

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Name_Digits:
  dq        "STTNUM0"                                           ; picture of the number 0
Name_Percent:
  dq        "STTPRCNT"                                          ; picture of the percent sign
Name_Letter:
  dq        "STCFN033"                                          ; picture of the letter 33
Name_Heart:
  dq        "MEDIA0"                                            ; picture for health
Name_Vest:
  dq        "ARM1A0"                                            ; picture for armor
Name_Bullets:
  dq        "CLIPA0"                                            ; picture for bullets
Name_Shells:
  dq        "SHELA0"                                            ; picture for shells
Any_Height:
  dd        100000.0                                            ; the eye may be anywhere at first
Take_Extra:
  dd        8.0                                                 ; items may be a little farther
Fall_Eye:
  dd        60.0                                                ; so fast the eye of the dead sinks
Low_Eye:
  dd        8.0                                                 ; so high is the eye of the dead
Red_Glass:
  dd        0x40001EDC                                          ; red that lets a lot through
Dark_Glass:
  dd        0xA0000000                                          ; black that lets a little through
Text_Dead:
  db        "YOU ARE DEAD", 0                                   ; text after the last hit
Text_Again:
  db        "PRESS ENTER TO TRY AGAIN", 0                       ; what to do then
Text_Done:
  db        "LEVEL COMPLETE", 0                                 ; text at the exit
Text_Enemies:
  db        "ENEMIES LEFT", 0                                   ; text in front of the number

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Digits:
  resd      10                                                  ; pictures of the ten digits
Percent:
  resd      1                                                   ; picture of the percent sign
Heart:
  resd      1                                                   ; picture for health
Vest:
  resd      1                                                   ; picture for armor
Ammo_Looks:
  resd      2                                                   ; pictures for bullets and shells
Alphabet:
  resd      64                                                  ; pictures of all letters

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Loads numbers and letters.
;
; @details Only the last letters of the names change.
;
; @param   None
; @retval  None
;
Load_Screen:
.Load_Screen_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, [Name_Digits]                                  ; begin with the number 0
  xor       r12d, r12d                                          ; it is place 0
.Load_Screen_Digit:
  mov       rcx, rbx                                            ; load the name
  call      Get_Sprite                                          ; get the picture
  lea       r10, [Digits]                                       ; load address of the table
  mov       [r10+r12*4], eax                                    ; store the number
  mov       rax, 0x1000000000000                                ; one in the seventh letter
  add       rbx, rax                                            ; go to the next digit
  inc       r12d                                                ; count it
  cmp       r12d, 10                                            ; compare with ten
  jb        .Load_Screen_Digit                                  ; repeat for all
  mov       rcx, [Name_Percent]                                 ; load the name
  call      Get_Sprite                                          ; get the picture
  mov       [Percent], eax                                      ; store the number
  mov       rcx, [Name_Heart]                                   ; load the name
  call      Get_Sprite                                          ; get the picture
  mov       [Heart], eax                                        ; store the number
  mov       rcx, [Name_Vest]                                    ; load the name
  call      Get_Sprite                                          ; get the picture
  mov       [Vest], eax                                         ; store the number
  mov       rcx, [Name_Bullets]                                 ; load the name
  call      Get_Sprite                                          ; get the picture
  mov       [Ammo_Looks], eax                                   ; store the number
  mov       rcx, [Name_Shells]                                  ; load the name
  call      Get_Sprite                                          ; get the picture
  mov       [Ammo_Looks+4], eax                                 ; store the number
  xor       r12d, r12d                                          ; begin with code 33
.Load_Screen_Letter:
  mov       ecx, r12d                                           ; load the place
  call      Letter_Name                                         ; what is its name?
  mov       rcx, rax                                            ; load the name
  call      Get_Sprite                                          ; get the picture
  lea       r10, [Alphabet]                                     ; load address of the table
  mov       [r10+r12*4], eax                                    ; store the number
  inc       r12d                                                ; go to the next letter
  cmp       r12d, 58                                            ; codes 33 to 90 are there
  jb        .Load_Screen_Letter                                 ; repeat for all
.Load_Screen_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Makes the name of the picture of a letter.
;
; @details STCFN065 is the letter with the code 65.
;
; @param   ecx  code minus 33
; @retval  rax  name, packed
;
Letter_Name:
.Letter_Name_Start:
  mov       eax, ecx                                            ; copy the number
  add       eax, 33                                             ; it is the code now
  xor       edx, edx                                            ; div needs edx
  mov       r10d, 10                                            ; load ten
  div       r10d                                                ; the last digit is the rest
  add       edx, '0'                                            ; make it a letter
  shl       edx, 8                                              ; it is the last letter of the name
  add       eax, '0'                                            ; the digit before, as a letter
  or        eax, edx                                            ; both together
  shl       rax, 48                                             ; they are letters 7 and 8
  mov       r10, 0x0000FFFFFFFFFFFF                             ; the first six letters
  and       r10, [Name_Letter]                                  ; from the name of the first one
  or        rax, r10                                            ; the whole name
  ret                                                           ; return to caller

;
; @brief   Gives the width of a picture.
;
; @details A picture that isn't there is 4 points wide, like a space.
;
; @param   ecx  number of the picture
; @retval  eax  width
;
Picture_Width:
.Picture_Width_Start:
  mov       eax, 4                                              ; expect a space
  test      ecx, ecx                                            ; is there a picture?
  jz        .Picture_Width_Done                                 ; branch if not
  shl       ecx, 5                                              ; 32 bytes for each picture
  lea       r10, [Pictures]                                     ; load address of the table
  mov       eax, [r10+rcx+Picture.width]                        ; load the width
.Picture_Width_Done:
  ret                                                           ; return to caller

;
; @brief   Draws a number, digit by digit.
;
; @details It begins with the last digit and goes to the left.
;
; @param   ecx  number
; @param   edx  X of the right edge
; @param   r8d  Y
; @retval  None
;
Draw_Number:
.Draw_Number_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ebx, ecx                                            ; keep the number
  mov       r12d, edx                                           ; keep X
  mov       r13d, r8d                                           ; keep Y
.Draw_Number_Next:
  mov       eax, ebx                                            ; copy the number
  xor       edx, edx                                            ; div needs edx
  mov       r10d, 10                                            ; load ten
  div       r10d                                                ; the rest is the last digit
  mov       ebx, eax                                            ; keep what is before it
  sub       r12d, DIGIT_WIDTH                                   ; one digit to the left
  lea       r10, [Digits]                                       ; load address of the table
  mov       eax, [r10+rdx*4]                                    ; load the picture
  mov       r8d, r13d                                           ; load Y
  mov       edx, r12d                                           ; load X
  mov       ecx, eax                                            ; load the picture
  call      Draw_Paper                                          ; draw it
  test      ebx, ebx                                            ; is anything left?
  jnz       .Draw_Number_Next                                   ; repeat if there is
.Draw_Number_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Draws text in the middle.
;
; @details It is measured first, then drawn. Only large letters are there.
;
; @param   rcx  address of the text
; @param   edx  Y
; @retval  None
;
Draw_Letters:
.Draw_Letters_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  push      r14                                                 ; push r14 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the text
  mov       r13d, edx                                           ; keep Y
  mov       r14, rcx                                            ; begin with the first letter
  xor       r12d, r12d                                          ; the text is 0 wide so far
.Draw_Letters_Measure:
  movzx     ecx, byte [r14]                                     ; load a letter
  test      ecx, ecx                                            ; is it the end?
  jz        .Draw_Letters_Middle                                ; branch if it is
  call      Letter_Picture                                      ; which picture is it?
  mov       ecx, eax                                            ; load the number
  call      Picture_Width                                       ; how wide is it?
  add       r12d, eax                                           ; the text grows
  inc       r14                                                 ; go to the next letter
  jmp       .Draw_Letters_Measure                               ; repeat
.Draw_Letters_Middle:
  neg       r12d                                                ; what is left of 320 points
  add       r12d, 320                                           ; is free on both sides
  sar       r12d, 1                                             ; so half of it is on the left
.Draw_Letters_Next:
  movzx     ecx, byte [rbx]                                     ; load a letter
  test      ecx, ecx                                            ; is it the end?
  jz        .Draw_Letters_Pop_Registers                         ; branch if it is
  call      Letter_Picture                                      ; which picture is it?
  mov       r14d, eax                                           ; keep the number
  mov       ecx, eax                                            ; load it
  mov       edx, r12d                                           ; load X
  mov       r8d, r13d                                           ; load Y
  call      Draw_Paper                                          ; draw it
  mov       ecx, r14d                                           ; load the number
  call      Picture_Width                                       ; how wide is it?
  add       r12d, eax                                           ; go to the right
  inc       rbx                                                 ; go to the next letter
  jmp       .Draw_Letters_Next                                  ; repeat
.Draw_Letters_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r14                                                 ; pop r14 from the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Finds the picture of a letter.
;
; @details A code without a picture gives 0, and that is a space.
;
; @param   ecx  code of the letter
; @retval  eax  number of the picture, or 0
;
Letter_Picture:
.Letter_Picture_Start:
  xor       eax, eax                                            ; expect a space
  sub       ecx, 33                                             ; the first picture has the code 33
  cmp       ecx, 58                                             ; compare with their number
  jae       .Letter_Picture_Done                                ; branch if there is none
  lea       r10, [Alphabet]                                     ; load address of the table
  mov       eax, [r10+rcx*4]                                    ; load the picture
.Letter_Picture_Done:
  ret                                                           ; return to caller

;
; @brief   Gives the player what an item holds.
;
; @details Nobody can take health that they don't need.
;
; @param   rcx  address of the kind
; @retval  eax  1 if the player took it, else 0
;
Give_Gift:
.Give_Gift_Start:
  mov       eax, 1                                              ; expect that it is taken
  mov       r10d, [rcx+Kind.amount]                             ; load how much it is
  mov       r11d, [rcx+Kind.gift]                               ; load what it is
  cmp       r11d, GIVES_HEALTH                                  ; is it health?
  je        .Give_Gift_Health                                   ; branch if it is
  cmp       r11d, GIVES_ARMOR                                   ; is it armor?
  je        .Give_Gift_Armor                                    ; branch if it is
  cmp       r11d, GIVES_BULLETS                                 ; are these bullets?
  je        .Give_Gift_Bullets                                  ; branch if they are
  cmp       r11d, GIVES_SHOTGUN                                 ; is it a shotgun?
  jne       .Give_Gift_Shells                                   ; branch if not
  mov       dword [Has_Shotgun], 1                              ; the player has one now
  mov       dword [Weapon_Now], 1                               ; and holds it
.Give_Gift_Shells:
  add       [Shells], r10d                                      ; more shells
  ret                                                           ; return to caller
.Give_Gift_Bullets:
  add       [Bullets], r10d                                     ; more bullets
  ret                                                           ; return to caller
.Give_Gift_Armor:
  cmp       [Armor], r10d                                       ; is there as much already?
  jge       .Give_Gift_No                                       ; branch if there is
  mov       [Armor], r10d                                       ; new armor
  ret                                                           ; return to caller
.Give_Gift_Health:
  cmp       dword [Health], 100                                 ; is the player healthy?
  jge       .Give_Gift_No                                       ; branch if so
  add       r10d, [Health]                                      ; more health
  mov       r11d, 100                                           ; load the most
  cmp       r10d, r11d                                          ; compare both
  cmovg     r10d, r11d                                          ; never more than that
  mov       [Health], r10d                                      ; store it
  ret                                                           ; return to caller
.Give_Gift_No:
  xor       eax, eax                                            ; it stays where it is
  ret                                                           ; return to caller

;
; @brief   Lets the player take items.
;
; @details Whoever stands on an item takes it.
;
; @param   None
; @retval  None
;
Take_Items:
.Take_Items_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rbx, [Things]                                       ; begin with the first entry
  mov       r12d, MOST_THINGS                                   ; load the number of entries
.Take_Items_Next:
  test      dword [rbx+Thing.flags], ITEM                       ; is it an item?
  jz        .Take_Items_Skip                                    ; branch if not
  movss     xmm0, [rbx+Body.x]                                  ; load X
  subss     xmm0, [Player+Body.x]                               ; way to the player, X
  movss     xmm1, [rbx+Body.y]                                  ; load Y
  subss     xmm1, [Player+Body.y]                               ; way to the player, Y
  call      Length                                              ; how far is it?
  movss     xmm1, [rbx+Body.radius]                             ; load its radius
  addss     xmm1, [Player+Body.radius]                          ; and that of the player
  addss     xmm1, [Take_Extra]                                  ; and a little more
  comiss    xmm0, xmm1                                          ; is it near enough?
  ja        .Take_Items_Skip                                    ; branch if not
  mov       rcx, [rbx+Thing.kind]                               ; load the kind
  call      Give_Gift                                           ; does the player want it?
  test      eax, eax                                            ; is the answer no?
  jz        .Take_Items_Skip                                    ; branch if it is
  mov       dword [rbx+Thing.flags], 0                          ; nobody takes it twice
  mov       qword [rbx+Thing.kind], 0                           ; the entry is free again
  or        dword [Sounds_Wanted], 1 << SOUND_ITEM              ; ask for a sound
.Take_Items_Skip:
  add       rbx, Thing_size                                     ; go to the next one
  dec       r12d                                                ; one less to do
  jnz       .Take_Items_Next                                    ; repeat for all
.Take_Items_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Counts the living enemies.
;
; @details Their flags say so.
;
; @param   None
; @retval  eax  number of enemies
;
Count_Enemies:
.Count_Enemies_Start:
  xor       eax, eax                                            ; none so far
  lea       r10, [Things]                                       ; begin with the first entry
  mov       r11d, MOST_THINGS                                   ; load the number of entries
.Count_Enemies_Next:
  mov       edx, [r10+Thing.flags]                              ; load the flags
  and       edx, ENEMY                                          ; 4 for a living enemy, else 0
  shr       edx, 2                                              ; 1 for a living enemy
  add       eax, edx                                            ; count it
  add       r10, Thing_size                                     ; go to the next one
  dec       r11d                                                ; one less to do
  jnz       .Count_Enemies_Next                                 ; repeat for all
  ret                                                           ; return to caller

;
; @brief   Covers the window with colored glass.
;
; @details The first byte of a color says how much one sees through it.
;
; @param   ecx  color
; @retval  None
;
Cover_Window:
.Cover_Window_Push_Registers:
  sub       rsp, 56                                             ; reserve space on the stack
  mov       [rsp+32], ecx                                       ; the color is place 5
  xor       ecx, ecx                                            ; left edge
  xor       edx, edx                                            ; top edge
  mov       r8d, WIDTH                                          ; the whole width
  mov       r9d, HEIGHT                                         ; the whole height
  call      DrawRectangle                                       ; draw it
.Cover_Window_Pop_Registers:
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Draws all numbers.
;
; @details After a hit, the window turns red for a moment.
;
; @param   None
; @retval  None
;
Draw_Status:
.Draw_Status_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  xorps     xmm0, xmm0                                          ; load 0
  comiss    xmm0, [Red_Clock]                                   ; is there time left?
  jae       .Draw_Status_Health                                 ; branch if not
  mov       ecx, [Red_Glass]                                    ; load the color
  call      Cover_Window                                        ; cover the window
.Draw_Status_Health:
  mov       ecx, [Heart]                                        ; load the picture
  mov       edx, 22                                             ; load X of its middle
  mov       r8d, STATUS_FEET                                    ; load Y of its feet
  call      Draw_Paper                                          ; draw it
  mov       ecx, [Health]                                       ; load the number
  mov       edx, 82                                             ; load X of its right edge
  mov       r8d, STATUS_TOP                                     ; load Y
  call      Draw_Number                                         ; draw it
  mov       ecx, [Percent]                                      ; load the picture
  mov       edx, 82                                             ; load X
  mov       r8d, STATUS_TOP                                     ; load Y
  call      Draw_Paper                                          ; draw it
  mov       ecx, [Armor]                                        ; load the number
  test      ecx, ecx                                            ; is there armor?
  jz        .Draw_Status_Ammo                                   ; branch if not
  mov       edx, 82                                             ; load X of its right edge
  mov       r8d, STATUS_TOP-22                                  ; load Y
  call      Draw_Number                                         ; draw it
  mov       ecx, [Vest]                                         ; load the picture
  mov       edx, 22                                             ; load X of its middle
  mov       r8d, STATUS_FEET-22                                 ; load Y of its feet
  call      Draw_Paper                                          ; draw it
.Draw_Status_Ammo:
  mov       eax, [Weapon_Now]                                   ; load the weapon
  lea       r10, [Ammo_Looks]                                   ; load address of the table
  mov       ecx, [r10+rax*4]                                    ; load the picture
  mov       edx, 300                                            ; load X of its middle
  mov       r8d, STATUS_FEET                                    ; load Y of its feet
  call      Draw_Paper                                          ; draw it
  mov       ecx, [Bullets]                                      ; load the number of bullets
  cmp       dword [Weapon_Now], 0                               ; is it the pistol?
  cmovne    ecx, [Shells]                                       ; if not, load the shells
  mov       edx, 286                                            ; load X of its right edge
  mov       r8d, STATUS_TOP                                     ; load Y
  call      Draw_Number                                         ; draw it
.Draw_Status_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Shows how the level ended.
;
; @details Nothing is drawn while the game goes on.
;
; @param   None
; @retval  None
;
Draw_Ending:
.Draw_Ending_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  cmp       dword [Level_Done], 0                               ; did the player find the exit?
  jne       .Draw_Ending_Done                                   ; branch if so
  cmp       dword [Health], 0                                   ; is the player dead?
  jne       .Draw_Ending_Pop_Registers                          ; branch if not
  mov       ecx, [Dark_Glass]                                   ; load the color
  call      Cover_Window                                        ; cover the window
  lea       rcx, [Text_Dead]                                    ; load the text
  mov       edx, 80                                             ; load Y
  call      Draw_Letters                                        ; write it
  jmp       .Draw_Ending_Again                                  ; and what to do
.Draw_Ending_Done:
  mov       ecx, [Dark_Glass]                                   ; load the color
  call      Cover_Window                                        ; cover the window
  lea       rcx, [Text_Done]                                    ; load the text
  mov       edx, 60                                             ; load Y
  call      Draw_Letters                                        ; write it
  lea       rcx, [Text_Enemies]                                 ; load the text
  mov       edx, 80                                             ; load Y
  call      Draw_Letters                                        ; write it
  call      Count_Enemies                                       ; how many are left?
  mov       ecx, eax                                            ; load the number
  mov       edx, 176                                            ; load X of its right edge
  mov       r8d, 92                                             ; load Y
  call      Draw_Number                                         ; draw it
.Draw_Ending_Again:
  lea       rcx, [Text_Again]                                   ; load the text
  mov       edx, 120                                            ; load Y
  call      Draw_Letters                                        ; write it
.Draw_Ending_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Lets the eye of a dead player sink.
;
; @details The world goes on, only the player doesn't.
;
; @param   None
; @retval  None
;
Step_Dead:
.Step_Dead_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  movss     xmm0, [Fall_Eye]                                    ; units in one second
  mulss     xmm0, [Step]                                        ; units in this picture
  movss     xmm1, [Eye+8]                                       ; load the height of the eye
  subss     xmm1, xmm0                                          ; a little lower
  movss     xmm0, [Player+Body.z]                               ; load the feet
  addss     xmm0, [Low_Eye]                                     ; so low at the end
  maxss     xmm1, xmm0                                          ; no lower than that
  movss     [Eye+8], xmm1                                       ; store it
.Step_Dead_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Runs a living player for one picture.
;
; @details Turn, walk, fall, use, shoot and take, in this order.
;
; @param   None
; @retval  None
;
Step_Living:
.Step_Living_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  call      Turn_Player                                         ; where does the player look?
  call      Walk_Player                                         ; where does the player want to go?
  lea       rcx, [Player]                                       ; load the player
  movss     xmm0, [Move_X]                                      ; load the way, X
  movss     xmm1, [Move_Y]                                      ; load the way, Y
  call      Move_Body                                           ; go there
  lea       rcx, [Player]                                       ; load the player
  call      Fall_Body                                           ; stand on the floor
  mov       ecx, 'E'                                            ; load the key
  call      IsKeyPressed                                        ; was it just pressed?
  test      al, al                                              ; is the answer no?
  jz        .Step_Living_Weapon                                 ; branch if it is
  call      Use_Hand                                            ; use what is in front
.Step_Living_Weapon:
  call      Step_Weapon                                         ; choose and shoot
  call      Take_Items                                          ; take what lies here
  call      Set_Eye                                             ; the eye follows
.Step_Living_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Runs the whole level.
;
; @details It stops when the player finds the exit.
;
; @param   None
; @retval  None
;
Step_Level:
.Step_Level_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  cmp       dword [Level_Done], 0                               ; is the level finished?
  jne       .Step_Level_Pop_Registers                           ; branch if it is
  movss     xmm0, [Red_Clock]                                   ; load the time of the red window
  subss     xmm0, [Step]                                        ; a little less now
  movss     [Red_Clock], xmm0                                   ; store it
  call      Move_Doors                                          ; doors and lifts
  cmp       dword [Health], 0                                   ; is the player dead?
  je        .Step_Level_Dead                                    ; branch if so
  call      Step_Living                                         ; run the player
  jmp       .Step_Level_Things                                  ; go on
.Step_Level_Dead:
  call      Step_Dead                                           ; the eye sinks
.Step_Level_Things:
  call      Step_Things                                         ; items and effects
  call      Step_Enemies                                        ; and the enemies
.Step_Level_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Draws the whole level.
;
; @details First the world, then what lies flat on the screen.
;
; @param   None
; @retval  None
;
Draw_Level_Now:
.Draw_Level_Now_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  call      Start_View                                          ; now corners are places on the map
  call      Start_Light                                         ; our shader draws
  call      Draw_Walls                                          ; the walls
  call      Draw_Floors                                         ; floors and ceilings
  call      Draw_Things                                         ; and everything in the rooms
  call      Stop_Light                                          ; the usual shader draws
  call      Stop_View                                           ; now corners are pixels again
  cmp       dword [Health], 0                                   ; is the player dead?
  je        .Draw_Level_Now_Status                              ; branch if so, no weapon then
  call      Draw_Weapon                                         ; the weapon
.Draw_Level_Now_Status:
  call      Draw_Status                                         ; the numbers
  call      Draw_Ending                                         ; and how it ended
.Draw_Level_Now_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Loads a map and begins it.
;
; @details It also begins the same map again.
;
; @param   rcx  name of the map
; @retval  eax  1 if it worked, else 0
;
Start_Level:
.Start_Level_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the name
  call      Clear_Doors                                         ; no door moves
  call      Free_Map                                            ; forget the map before
  mov       rcx, rbx                                            ; load the name
  call      Load_Map                                            ; load the map
  test      eax, eax                                            ; did it work?
  jz        .Start_Level_Pop_Registers                          ; branch if not
  call      Make_Floors                                         ; cut the floors
  test      eax, eax                                            ; did it work?
  jz        .Start_Level_Pop_Registers                          ; branch if not
  call      Load_Pictures                                       ; load the pictures
  call      Load_Things                                         ; put things in place
  call      Reset_Health                                        ; full health
  call      Reset_Weapon                                        ; one pistol
  call      Place_Player                                        ; go to the start
  test      eax, eax                                            ; is there one?
  jz        .Start_Level_Pop_Registers                          ; branch if not
  lea       rcx, [Player]                                       ; load the player
  call      Drop_Body                                           ; stand on the floor
  mov       eax, [Any_Height]                                   ; load a great height
  mov       [Eye+8], eax                                        ; the eye may go anywhere at first
  call      Set_Eye                                             ; the eye is above the feet
  mov       eax, 1                                              ; it worked
.Start_Level_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller
```

The program for one level is now very short:

**`WEEK095/level.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Close_Screen                                             ; closes the window
extern Draw_Level_Now                                           ; draws the whole level
extern Load_Colors                                              ; loads the 256 colors of the game
extern Load_Light                                               ; builds our shader
extern Load_Screen                                              ; loads numbers and letters
extern Load_Weapons                                             ; loads the pictures of all weapons
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Show_Picture                                             ; shows the finished picture
extern Start_Level                                              ; loads a map and begins it
extern Step_Level                                               ; runs the whole level

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Level", 0                                          ; title of the window
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; colors, things and sounds
File_Pictures:
  db        "../wads/otex.wad", 0                               ; pictures for walls and floors
File_Map:
  db        "../wads/book.wad", 0                               ; our map
Name_Of_Map:
  db        "MAP01", 0                                          ; name of the map

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Plays our map.
;
; @details All rules are in the engine, all places in the map.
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
  call      Load_Light                                          ; build the shader
  call      Load_Weapons                                        ; load the weapons
  call      Load_Screen                                         ; load numbers and letters
  lea       rcx, [Name_Of_Map]                                  ; load the name
  call      Start_Level                                         ; load the map
  test      eax, eax                                            ; did it work?
  jz        .main_Close                                         ; branch if not
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  call      Step_Level                                          ; first one step of the world
  call      Draw_Level_Now                                      ; then one picture of it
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

And here is the whole game. Enter begins again, and it takes the name of a WAD as a word behind its own name:

**`WEEK095/game.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Close_Screen                                             ; closes the window
extern DisableCursor                                            ; hides the mouse pointer
extern Draw_Level_Now                                           ; draws the whole level
extern Health                                                   ; health of the player
extern IsKeyPressed                                             ; asks if a key was just pressed
extern Level_Done                                               ; says if the level is finished
extern Load_Colors                                              ; loads the 256 colors of the game
extern Load_Light                                               ; builds our shader
extern Load_Screen                                              ; loads numbers and letters
extern Load_Weapons                                             ; loads the pictures of all weapons
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern printf                                                   ; writes text on the screen
extern Show_Picture                                             ; shows the finished picture
extern Start_Level                                              ; loads a map and begins it
extern Step_Level                                               ; runs the whole level

global main                                                     ; let the linker see main

KEY_ENTER                     equ 257                           ; number of the key

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "My engine", 0                                      ; title of the window
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; colors, things and sounds
File_Pictures:
  db        "../wads/otex.wad", 0                               ; pictures for walls and floors
File_Map:
  db        "../wads/book.wad", 0                               ; our map, if no other one is named
Name_Of_Map:
  db        "MAP01", 0                                          ; name of the map
Text_Fault:
  db        "A WAD file or the map is missing.", 10, 0          ; what is wrong

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Plays a map from Ultimate Doom Builder.
;
; @details There is no word about any level in the whole engine.
;
; @param   ecx  number of words in the command
; @param   rdx  address of their addresses
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  lea       r12, [File_Map]                                     ; expect our own map
  cmp       ecx, 2                                              ; was a file named?
  jb        .main_Open                                          ; branch if not
  mov       r12, [rdx+8]                                        ; load its name
.main_Open:
  lea       rcx, [Title]                                        ; load the title
  call      Open_Screen                                         ; open the window
  call      DisableCursor                                       ; the mouse turns the player
  lea       rcx, [File_Base]                                    ; load the name of the file
  call      Add_Wad                                             ; colors, things and sounds
  mov       ebx, eax                                            ; keep if it worked
  lea       rcx, [File_Pictures]                                ; load the name of the file
  call      Add_Wad                                             ; pictures for walls and floors
  and       ebx, eax                                            ; both must work
  mov       rcx, r12                                            ; load the name of the file
  call      Add_Wad                                             ; the map
  and       ebx, eax                                            ; all three must work
  jz        .main_Fault                                         ; branch if one didn't
  call      Load_Colors                                         ; load the colors
  call      Load_Light                                          ; build the shader
  call      Load_Weapons                                        ; load the weapons
  call      Load_Screen                                         ; load numbers and letters
  lea       rcx, [Name_Of_Map]                                  ; load the name
  call      Start_Level                                         ; load the map
  test      eax, eax                                            ; did it work?
  jz        .main_Fault                                         ; branch if not
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  call      Step_Level                                          ; first one step of the world
  call      Draw_Level_Now                                      ; then one picture of it
  call      Show_Picture                                        ; show it
  mov       ecx, KEY_ENTER                                      ; load the key
  call      IsKeyPressed                                        ; was it just pressed?
  test      al, al                                              ; is the answer no?
  jz        .main_Next                                          ; next picture
  mov       eax, [Health]                                       ; load the health
  test      eax, eax                                            ; is the player dead?
  jz        .main_Again                                         ; branch if so
  cmp       dword [Level_Done], 0                               ; or is the level finished?
  je        .main_Next                                          ; if not, just go on
.main_Again:
  lea       rcx, [Name_Of_Map]                                  ; load the name
  call      Start_Level                                         ; begin it again
  jmp       .main_Next                                          ; next picture
.main_Fault:
  lea       rcx, [Text_Fault]                                   ; load the text
  call      printf                                              ; say what is wrong
.main_Close:
  call      Close_Screen                                        ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

![game](game.png)

*A complete game in assembler.*

```powershell
PS> ..\engine\build.ps1 game
PS> .\game.exe
PS> .\game.exe C:\maps\my_map.wad
```

> **Try it**
>
> 1. Play the level to its end. Did you find the lift, the shotgun and the exit?
> 2. Let yourself be hit. How long does the medikit wait for you?
> 3. Read `main` of `game.asm` from top to bottom. For each call say in one sentence what it does.

---

## Part 7: Common mistakes

- **The level begins again, but the door is still open.** Something from the old game was not reset. Make a list of all things that change, and check it against `Start_Level`.
- **Health below 0.** 5 health minus 9 damage is −4, and as a picture there is no minus.
- **An item is taken 60 times per second.** Its flags weren’t deleted.
- **Things from the last map.** An address in a register or in memory may still point to something that was given back.

See every line of the programs of this chapter at work in [WEEK095a.md](WEEK095a.md).

---

## Part 8: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Calculate a hit

You have 60 health and 10 armor. Four hits follow: 9, 15, 12 and 30 points. Armor takes a third of each (cut off what is behind the point), but never more than is left. Fill in the table.

| **Hit** | **Armor takes** | **Armor after** | **Health after** |
| ------- | --------------- | --------------- | ---------------- |
| 9       |                 |                 |                  |
| 15      |                 |                 |                  |
| 12      |                 |                 |                  |
| 30      |                 |                 |                  |

### 2. What did you forget?

A friend writes `Start_Level` and forgets one call. What do you notice when you begin again? **a)** `Clear_Doors` **b)** `Reset_Health` **c)** `Reset_Weapon` **d)** `Load_Things` **e)** `Drop_Body`

### 3. Digits

Follow `Draw_Number` for 407 with the right edge at X = 82. Each digit is 14 wide. Which digit is painted at which X? What happens with the number 0?

### 4. Be the repair shop

In `broken.asm` you see no health and no bullets, although `Draw_Status` runs. Everything else works. Where should the pictures have come from?

### 5. Healing

Write `heal.asm`. The health grows by one point every half second, but only up to 50, and never for the dead. With a small trick one single comparison is enough for “above 0 and below 50”. Which one?

### 6. Time

Write `time.asm`. In the upper right corner stands how many seconds you have needed. The clock stops at the exit. Then ask somebody to beat your time.

![time](time.png)

*Be quick.*

### 7. The next map

Write `next.asm`. After the exit of MAP01 comes MAP02, then MAP03. If there is no next one, MAP01 begins again. Tip: the last digit of the name is one byte in memory. And here is a surprise: after our map you stand in a map of **Freedoom**! Why? What does that say about your engine?

### 8. For the game

Write `waves.asm`. When all enemies are dead, three new imps appear at random places in the hall. Then four, then five. How long can you survive? Then add what is missing: more bullets with every wave, and the number of the wave in the corner.

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 9: Review

1. Why can’t you always take a medikit?
2. Why does `Draw_Number` paint from right to left?
3. Why does `Draw_Letters` go through the text twice?
4. What are the two ways in which a level ends?
5. Why are step and picture two different functions?
6. How does the red window work?
7. *Chapter 65:* In which states can an enemy still be hit?
8. *Chapter 54:* Why does a lump in a later WAD win?
9. *Chapter 28:* How do you get the digits of a number?

---

## Part 10: The Programs of This Week

All programs of this chapter lie in the folder `WEEK095`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK095
```

| Program | What it does |
| --- | --- |
| [broken.asm](broken.asm) | A program with a mistake: all numbers are missing. |
| [fixed.asm](fixed.asm) | Solution: Load_Screen gets the numbers and letters. *(solution of an exercise)* |
| [game.asm](game.asm) | The whole game, but still without sound. |
| [heal.asm](heal.asm) | Solution: the health grows slowly by itself. *(solution of an exercise)* |
| [level.asm](level.asm) | The rules of the game in two calls. |
| [next.asm](next.asm) | Solution: after MAP01 comes MAP02, and so on. *(solution of an exercise)* |
| [time.asm](time.asm) | Solution: shows how long the level takes. *(solution of an exercise)* |
| [waves.asm](waves.asm) | Solution: when all enemies are dead, new ones come. *(solution of an exercise)* |

A program with the 3D engine is built by the script of the engine:

```powershell
PS> ..\engine\build.ps1 broken
PS> .\broken.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK095a.md](WEEK095a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [66-health.pdf](../textbook/steps/66-health.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. Taking is a question of distance.
2. Do not take what you cannot use.
3. Letters are pictures too.
4. Red glass over the picture shows pain.
5. Two calls are enough for the whole game: one step, one picture.

---

## Glossary

|              |                                                              |
| ------------ | ------------------------------------------------------------ |
| **item**     | A thing that you can take.                                   |
| **HUD**      | Head-up display: everything that is written over the picture. |
| **to reset** | To put everything back to the start.                         |
| **level**    | One map with a start and an exit.                            |

---

## Additional Resources

- [Slides of this week](WEEK095-SLIDES.pdf)
- [Every step in GDB](WEEK095a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/66-health.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 94](../WEEK094/WEEK094.md) | [All weeks](../README.md#syllabus) | [Week 96](../WEEK096/WEEK096.md)
