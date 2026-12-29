# Week 49: Structs: Offsets, Padding and Data That Knows What to Do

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

- Put different data of one thing together
- Give names to distances, and let NASM count them
- Explain why a struct sometimes has empty bytes
- Let every enemy have its own behavior

This week belongs to **Chapter 36: Structs: things with several parts** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf).

## Review from Week 48

Last week was about *Text: ASCII, UTF-8, UTF-16 and Numbers as Letters*. You should be able to explain these sentences in your own words:

- A letter is a number that people have agreed on
- Large and small letters differ in one bit
- Dividing by 10 gives the digits from the back
- In UTF-8 a character has one to four bytes
- Windows uses UTF-16 inside

---

An array holds many things of the same kind. But an enemy isn’t one number. It has a column, a row, health and a speed. You could make four arrays: all columns, all rows and so on. Then one enemy would be torn into four pieces, and every function would need four addresses.

It is easier to keep together what belongs together. Such a group is called a struct, from *structure*.

---

## Part 1: Names for distances

A struct is nothing new in memory. You used one in the adventure of chapter 33. It is only an agreement: *the column is at distance 0, the row at distance 4, the health at distance 8.* NASM can count these distances for you:

**`WEEK049/offsets.asm`**

```nasm
struc Enemy                                                     ; one enemy
.x:
  resd      1                                                   ; column
.y:
  resd      1                                                   ; row
.health:
  resd      1                                                   ; points until it is defeated
.speed:
  resd      1                                                   ; places that it moves in one step
endstruc
```

This part makes **no byte** in your program. It only makes numbers with names: `Enemy.x` is 0, `Enemy.y` is 4, `Enemy.health` is 8, `Enemy.speed` is 12, and `Enemy_size` is 16. A part of a struct is called a field, and its distance is the offset.

![Figure](img/WEEK049-FIG01.svg)

*One enemy: 16 bytes, four fields.*

**`WEEK049/offsets.asm`**

```nasm
  lea       rbx, [Robot]                                        ; load address of the enemy
  mov       edx, [rbx+Enemy.x]                                  ; load the column
  mov       r8d, [rbx+Enemy.y]                                  ; load the row
  mov       r9d, [rbx+Enemy.health]                             ; load the health
```

**`WEEK049/offsets.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

struc Enemy                                                     ; one enemy
.x:
  resd      1                                                   ; column
.y:
  resd      1                                                   ; row
.health:
  resd      1                                                   ; points until it is defeated
.speed:
  resd      1                                                   ; places that it moves in one step
endstruc

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Robot:
  dd        4, 7, 50, 2                                         ; column, row, health, speed
Text:
  db        "x %d  y %d  health %d", 10, 0                      ; line for the robot
Text_Size:
  db        "size %d", 10, 0                                    ; line for the size

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Reads three parts of one enemy.
;
; @details rbx is the address of the enemy.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rbx, [Robot]                                        ; load address of the enemy
  mov       edx, [rbx+Enemy.x]                                  ; load the column
  mov       r8d, [rbx+Enemy.y]                                  ; load the row
  mov       r9d, [rbx+Enemy.health]                             ; load the health
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
  lea       rcx, [Text_Size]                                    ; load address of the line
  mov       edx, Enemy_size                                     ; load the size of one enemy
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 offsets.asm
PS> gcc offsets.obj -o offsets.exe
PS> .\offsets.exe
x 4  y 7  health 50
size 16
```

`[rbx+Enemy.health]` reads almost like English. The processor only sees `[rbx+8]`. If you put a new field into the middle later, all offsets behind it change, and you only build again. With numbers written by hand you would have to search through the whole program.

---

## Part 2: An array of structs

Now put both ideas together. Three enemies, one directly after the other:

**`WEEK049/enemies.asm`**

```nasm
Enemies:
  dd        4, 7, 50, 2                                         ; enemy 0: x, y, health, speed
  dd        9, 3, 20, 1                                         ; enemy 1
  dd        1, 5, 80, 3                                         ; enemy 2
Enemies_End:
```

Where does enemy 2 begin? At the start plus 2 × 16. And if we visit all of them, no multiplication is necessary. We move the address on by the size:

**`WEEK049/enemies.asm`**

```nasm
.Show_Enemies_Next:
  mov       edx, [rbx+Enemy.x]                                  ; load the column
  mov       r8d, [rbx+Enemy.y]                                  ; load the row
  mov       r9d, [rbx+Enemy.health]                             ; load the health
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show one enemy
  add       rbx, Enemy_size                                     ; go to the next enemy
  lea       rax, [Enemies_End]                                  ; load address behind the last one
  cmp       rbx, rax                                            ; compare both addresses
  jb        .Show_Enemies_Next                                  ; repeat for all
```

An address that walks through memory like this is often called a pointer, because it points at something. All the time you have worked with pointers. People who learn C or C++ are often afraid of this word. You know what it is: **a number that says where something lies.**

A function that works with an enemy gets exactly one pointer, and it can read and change everything:

**`WEEK049/enemies.asm`**

```nasm
Hurt:
.Hurt_Calculate:
  mov       eax, [rcx+Enemy.health]                             ; load the health
  sub       eax, edx                                            ; subtract the damage
  jns       .Hurt_Store                                         ; branch if it is not below 0
  xor       eax, eax                                            ; stop at 0
.Hurt_Store:
  mov       [rcx+Enemy.health], eax                             ; store the new health
  ret                                                           ; return to caller
```

**`WEEK049/enemies.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

struc Enemy                                                     ; one enemy
.x:
  resd      1                                                   ; column
.y:
  resd      1                                                   ; row
.health:
  resd      1                                                   ; points until it is defeated
.speed:
  resd      1                                                   ; places that it moves in one step
endstruc

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Enemies:
  dd        4, 7, 50, 2                                         ; enemy 0: x, y, health, speed
  dd        9, 3, 20, 1                                         ; enemy 1
  dd        1, 5, 80, 3                                         ; enemy 2
Enemies_End:
Text:
  db        "x %d  y %d  health %d", 10, 0                      ; line for one enemy

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Subtracts damage from one enemy.
;
; @details It gets an address, so it works for every enemy.
;
; @param   rcx  address of the enemy
; @param   edx  the damage
; @retval  eax  the health that is left
;
Hurt:
.Hurt_Calculate:
  mov       eax, [rcx+Enemy.health]                             ; load the health
  sub       eax, edx                                            ; subtract the damage
  jns       .Hurt_Store                                         ; branch if it is not below 0
  xor       eax, eax                                            ; stop at 0
.Hurt_Store:
  mov       [rcx+Enemy.health], eax                             ; store the new health
  ret                                                           ; return to caller

;
; @brief   Shows all enemies.
;
; @details rbx goes from one enemy to the next. Its size is the step.
;
; @param   None
; @retval  None
;
Show_Enemies:
.Show_Enemies_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rbx, [Enemies]                                      ; load address of the first enemy
.Show_Enemies_Next:
  mov       edx, [rbx+Enemy.x]                                  ; load the column
  mov       r8d, [rbx+Enemy.y]                                  ; load the row
  mov       r9d, [rbx+Enemy.health]                             ; load the health
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show one enemy
  add       rbx, Enemy_size                                     ; go to the next enemy
  lea       rax, [Enemies_End]                                  ; load address behind the last one
  cmp       rbx, rax                                            ; compare both addresses
  jb        .Show_Enemies_Next                                  ; repeat for all
.Show_Enemies_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Hurts enemy 1 and shows all.
;
; @details The address is the start plus the number times the size.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [Enemies+1*Enemy_size]                         ; load address of enemy 1
  mov       edx, 35                                             ; load the damage
  call      Hurt                                                ; hurt it
  call      Show_Enemies                                        ; show all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 enemies.asm
PS> gcc enemies.obj -o enemies.exe
PS> .\enemies.exe
x 4  y 7  health 50
x 9  y 3  health 0
x 1  y 5  health 80
```

One function for one enemy, or for ten thousand.

---

## Part 3: Empty bytes

In chapter 19 you learned that a dword likes to lie at a multiple of 4, and a qword at a multiple of 8. This is called alignment. In structs it has a surprising effect. Look at two structs with the same three fields:

**`WEEK049/padding.asm`**

```nasm
struc Loose                                                     ; parts in a bad order
.kind:
  resb      1                                                   ; a small number
  alignb    8                                                   ; 7 empty bytes
.name:
  resq      1                                                   ; address of its name
.open:
  resb      1                                                   ; 1 or 0
  alignb    8                                                   ; 7 empty bytes
endstruc
```

```nasm
struc Tight                                                     ; the same parts in a good order
.name:
  resq      1                                                   ; address of its name
.kind:
  resb      1                                                   ; a small number
.open:
  resb      1                                                   ; 1 or 0
  alignb    8                                                   ; 6 empty bytes
endstruc
```

**`WEEK049/padding.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

struc Loose                                                     ; parts in a bad order
.kind:
  resb      1                                                   ; a small number
  alignb    8                                                   ; 7 empty bytes
.name:
  resq      1                                                   ; address of its name
.open:
  resb      1                                                   ; 1 or 0
  alignb    8                                                   ; 7 empty bytes
endstruc

struc Tight                                                     ; the same parts in a good order
.name:
  resq      1                                                   ; address of its name
.kind:
  resb      1                                                   ; a small number
.open:
  resb      1                                                   ; 1 or 0
  alignb    8                                                   ; 6 empty bytes
endstruc

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "loose %d, tight %d", 10, 0                         ; line for both sizes

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows the size of two structs.
;
; @details Only the order of the parts is different.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       edx, Loose_size                                     ; load the first size
  mov       r8d, Tight_size                                     ; load the second size
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 padding.asm
PS> gcc padding.obj -o padding.exe
PS> .\padding.exe
loose 24, tight 16
```

![Figure](img/WEEK049-FIG02.svg)

*The same fields in two orders.*

The empty bytes are called padding. `alignb 8` makes them: go on to the next multiple of 8. At the end there is padding, too. Without it the *second* element of an array would lie at a bad address.

The rule is simple: **put the largest fields first.** With a million things the good order saves 8 megabytes here. And more important: more things fit into one cache line, so your program gets faster.

> **Watch out**
>
> When you call functions of the system or a library with a struct, the order and the padding are theirs, not yours. One wrong empty byte, and all fields behind it are nonsense. Read the documentation, and count.

---

## Part 4: Data that knows what to do

Every enemy should behave in its own way. One walks, one sleeps, one guards a door. You could write a long list of questions: *is it a walker? Is it a sleeper?* There is a better way. A function lies in memory, so it has an address. And an address is a number, so you can store it **in a field**:

**`WEEK049/think.asm`**

```nasm
struc Thing                                                     ; something that lives
.think:
  resq      1                                                   ; address of its function
.x:
  resd      1                                                   ; column
.speed:
  resd      1                                                   ; places that it moves
endstruc
```

```nasm
Things:
  dq        Walk                                                ; thing 0 walks
  dd        10, 3                                               ; column and speed
  dq        Sleep_On                                            ; thing 1 sleeps
  dd        20, 5                                               ; column and speed
  dq        Walk                                                ; thing 2 walks back
  dd        30, -4                                              ; column and speed
Things_End:
```

`call` can take its target from memory:

**`WEEK049/think.asm`**

```nasm
.main_Next:
  mov       rcx, rbx                                            ; load address of the thing
  call      [rbx+Thing.think]                                   ; let it think
```

**`WEEK049/think.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

struc Thing                                                     ; something that lives
.think:
  resq      1                                                   ; address of its function
.x:
  resd      1                                                   ; column
.speed:
  resd      1                                                   ; places that it moves
endstruc

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Things:
  dq        Walk                                                ; thing 0 walks
  dd        10, 3                                               ; column and speed
  dq        Sleep_On                                            ; thing 1 sleeps
  dd        20, 5                                               ; column and speed
  dq        Walk                                                ; thing 2 walks back
  dd        30, -4                                              ; column and speed
Things_End:
Text:
  db        "x %d", 10, 0                                       ; line for one thing

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Moves a thing by its speed.
;
; @details A speed below zero goes to the left.
;
; @param   rcx  address of the thing
; @retval  None
;
Walk:
.Walk_Move:
  mov       eax, [rcx+Thing.speed]                              ; load the speed
  add       [rcx+Thing.x], eax                                  ; move it
  ret                                                           ; return to caller

;
; @brief   Does nothing at all.
;
; @details A thing that sleeps needs a function, too.
;
; @param   rcx  address of the thing
; @retval  None
;
Sleep_On:
.Sleep_On_Done:
  ret                                                           ; return to caller

;
; @brief   Lets all things think once.
;
; @details It does not know what they do.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rbx, [Things]                                       ; load address of the first thing
.main_Next:
  mov       rcx, rbx                                            ; load address of the thing
  call      [rbx+Thing.think]                                   ; let it think
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, [rbx+Thing.x]                                  ; load its column
  call      printf                                              ; show it
  add       rbx, Thing_size                                     ; go to the next thing
  lea       rax, [Things_End]                                   ; load address behind the last one
  cmp       rbx, rax                                            ; compare both addresses
  jb        .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 think.asm
PS> gcc think.obj -o think.exe
PS> .\think.exe
x 13
x 20
x 26
```

The loop doesn’t know what a walker is. It says to each thing: *do what you do.* If you invent a new kind of enemy next year, this loop stays the same. A field with the address of a function is called a function pointer. Doom’s monsters were made with them, and so are the enemies of the real FighterVex.

> **Look deeper**
>
> In languages like Python, Java or C++ people speak of *objects* with *methods*. It sounds mysterious. But inside the machine it is what you see here: a struct with data, and an address that leads to its functions.

---

## Part 5: The code of this lesson

**`WEEK049/enemies.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

struc Enemy                                                     ; one enemy
.x:
  resd      1                                                   ; column
.y:
  resd      1                                                   ; row
.health:
  resd      1                                                   ; points until it is defeated
.speed:
  resd      1                                                   ; places that it moves in one step
endstruc

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Enemies:
  dd        4, 7, 50, 2                                         ; enemy 0: x, y, health, speed
  dd        9, 3, 20, 1                                         ; enemy 1
  dd        1, 5, 80, 3                                         ; enemy 2
Enemies_End:
Text:
  db        "x %d  y %d  health %d", 10, 0                      ; line for one enemy

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Subtracts damage from one enemy.
;
; @details It gets an address, so it works for every enemy.
;
; @param   rcx  address of the enemy
; @param   edx  the damage
; @retval  eax  the health that is left
;
Hurt:
.Hurt_Calculate:
  mov       eax, [rcx+Enemy.health]                             ; load the health
  sub       eax, edx                                            ; subtract the damage
  jns       .Hurt_Store                                         ; branch if it is not below 0
  xor       eax, eax                                            ; stop at 0
.Hurt_Store:
  mov       [rcx+Enemy.health], eax                             ; store the new health
  ret                                                           ; return to caller

;
; @brief   Shows all enemies.
;
; @details rbx goes from one enemy to the next. Its size is the step.
;
; @param   None
; @retval  None
;
Show_Enemies:
.Show_Enemies_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rbx, [Enemies]                                      ; load address of the first enemy
.Show_Enemies_Next:
  mov       edx, [rbx+Enemy.x]                                  ; load the column
  mov       r8d, [rbx+Enemy.y]                                  ; load the row
  mov       r9d, [rbx+Enemy.health]                             ; load the health
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show one enemy
  add       rbx, Enemy_size                                     ; go to the next enemy
  lea       rax, [Enemies_End]                                  ; load address behind the last one
  cmp       rbx, rax                                            ; compare both addresses
  jb        .Show_Enemies_Next                                  ; repeat for all
.Show_Enemies_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Hurts enemy 1 and shows all.
;
; @details The address is the start plus the number times the size.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [Enemies+1*Enemy_size]                         ; load address of enemy 1
  mov       edx, 35                                             ; load the damage
  call      Hurt                                                ; hurt it
  call      Show_Enemies                                        ; show all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

> **Try it**
>
> 1. Give `Enemy` a new field `.color` between `.y` and `.health`. What do you have to change besides the struct?
> 2. In `think`, write a function `Run` that moves two times as far. Let thing 1 use it. How many lines of `main` change?
> 3. Look at the three enemies in `gdb` with `x/12dw` and the address of the list. Find the health of enemy 2.

---

## Part 6: Common mistakes

- **The step is not the size of the struct.** Then you read the fields of one thing as another thing.
- **A new field in the struct, but not in the data.** All elements behind it are moved.
- **`call [rbx+Thing.think]` with an empty field.** The program jumps to address 0.
- **`call rbx` in place of `call [rbx]`.** The first one jumps **into** the struct and runs its data.

See every line of the programs of this chapter at work in [WEEK049a.md](WEEK049a.md).

---

## Part 7: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Count the offsets

Write the offset of each field, and the size of the struct: `.health` dword, `.x` dword, `.y` dword, `.kind` byte, `.awake` byte, and then `alignb 4`.

### 2. Pack it better

A player has these fields in this order, all aligned: `.alive` byte, `.name` qword, `.lives` byte, `.score` dword, `.level` byte. How many bytes does the struct need? Find an order that needs the fewest bytes.

### 3. Put the lines in order

The program opens a door and shows its last field.

```nasm
[  ]  lea       rcx, [Text]
[  ]  mov       dword [rbx+8], 1
[  ]  call      printf
[  ]  lea       rbx, [Door]
[  ]  mov       edx, [rbx+8]
```

### 4. Fill the gaps

The program adds the health of all three enemies. The sum is 150.

```nasm
lea       rbx, [Enemies]            ; load address of the first enemy
xor       eax, eax                  ; nothing is added yet
mov       ecx, 3                    ; three enemies
add       eax, [rbx+_____]          ; add the health
add       rbx, _____                ; go to the next enemy
dec       ecx                       ; one enemy less
_____       .main_Next              ; repeat for all
```

### 5. Be the repair shop

The program should show the column of enemy 1, which is 9. It shows 7. Which field of which enemy is that? Repair it.

**`WEEK049/broken.asm`**

```nasm
  lea       rbx, [Enemies]                                      ; load address of the first enemy
  add       rbx, 4                                              ; go to the next enemy
  mov       edx, [rbx+Enemy.x]                                  ; load its column
```

### 6. Everybody moves

Write `move.asm` with a function `Move_Enemies`, which adds the speed of each enemy to its column. A speed below zero should work, too. Do you have to do something special for it?

### 7. The weakest one

A team has three members. Write `team.asm`: find the member with the least health and give it 25 points. Keep the **address** of the weakest member, and not its health.

### 8. For the game

An enemy attacks the nearest player, and a player shoots at the nearest enemy. Write a function `Find_Nearest` that gets a column and a row and returns the number of the nearest enemy, and how many steps away it is. Count the steps to the side and the steps up or down, as in chapter 26. The finished program is `nearest.asm`. In chapter 52 you will learn to measure the straight way through the air.

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 8: Review

1. How many bytes does `struc` … `endstruc` make in your program?
2. What is an offset?
3. How do you get from one element to the next one in an array of structs?
4. What is padding good for?
5. In which order do you put the fields?
6. What does `call [rbx+Thing.think]` do?
7. *Chapter 34:* Why can you not write `[rbx+rcx*16]`?
8. *Chapter 25:* What does `call` put on the stack?
9. *Chapter 33:* Which two parts of a room were addresses?

---

## Part 9: The Programs of This Week

All programs of this chapter lie in the folder `WEEK049`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK049
```

| Program | What it does |
| --- | --- |
| [broken.asm](broken.asm) | Exercise: this program has a mistake. Find it. |
| [enemies.asm](enemies.asm) | Three enemies in one list. |
| [fixed.asm](fixed.asm) | Solution: the repaired program. *(solution of an exercise)* |
| [gaps.asm](gaps.asm) | Exercise: this program has gaps in the book. *(solution of an exercise)* |
| [move.asm](move.asm) | Solution: all enemies take a step. *(solution of an exercise)* |
| [nearest.asm](nearest.asm) | Solution: which enemy is the nearest one? *(solution of an exercise)* |
| [offsets.asm](offsets.asm) | Names for the parts of a struct. |
| [order.asm](order.asm) | Exercise: the lines of this program are mixed in the book. *(solution of an exercise)* |
| [padding.asm](padding.asm) | The same parts in two orders. |
| [team.asm](team.asm) | Solution: a team of three, and one gets medicine. *(solution of an exercise)* |
| [think.asm](think.asm) | Every thing has a function of its own. |

Build a program and run it like this:

```powershell
PS> nasm -f win64 broken.asm
PS> gcc broken.obj -o broken.exe
PS> .\broken.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK049a.md](WEEK049a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [36-structs.pdf](../textbook/steps/36-structs.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. A field is a distance from the beginning.
2. Let NASM count the distances.
3. Empty bytes keep every field at an even address.
4. Order the fields from large to small.
5. An address of a function can stand in a struct.

---

## Glossary

|                      |                                                      |
| -------------------- | ---------------------------------------------------- |
| **struct**           | A group of different data that belongs to one thing. |
| **field**            | One part of a struct.                                |
| **offset**           | The distance of a field from the beginning.          |
| **pointer**          | A number that says where something lies: an address. |
| **alignment**        | Data lies at a multiple of its size.                 |
| **padding**          | Empty bytes that make the alignment right.           |
| **function pointer** | The address of a function, stored as data.           |

---

## Additional Resources

- [Slides of this week](WEEK049-SLIDES.pdf)
- [Every step in GDB](WEEK049a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/36-structs.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 48](../WEEK048/WEEK048.md) | [All weeks](../README.md#syllabus) | [Week 50](../WEEK050/WEEK050.md)
