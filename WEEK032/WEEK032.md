# Week 32: Loops: Counting Up, Counting Down and Loops Inside Loops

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

- Repeat a part of a program
- Say which four things every loop needs
- Count up, count down, and stop at something you don’t know before
- Put one loop into another and draw a room

This week belongs to **Chapter 23: Loops** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf).

## Review from Week 31

Last week was about *Comparing and Jumping: If, Else, And, Or and Jumps That Cost Nothing*. You should be able to explain these sentences in your own words:

- if in assembly jumps over the code that should not run
- else needs a second jump
- and needs two jumps that `leave`, or needs one that enters
- cmov chooses without a jump

---

A computer is not clever. It is fast, and it never gets tired. A loop is how you use that. You write a few lines once, and the processor runs them ten times, or two million times for one picture.

---

## Part 1: A jump that goes back

There is no loop instruction that you need to learn. A loop is a conditional jump to a label **above** it:

**`WEEK032/count.asm`**

```nasm
  mov       ebx, 1                                              ; begin with 1
.main_Next:
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, ebx                                            ; load the counter
  call      printf                                              ; show it
  inc       ebx                                                 ; count
  cmp       ebx, LAST                                           ; compare with the last number
  jle       .main_Next                                          ; repeat until all are shown
```

> **Not explained yet**
>
> - `call`: goes to a function (chapter 25)

**`WEEK032/count.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

LAST                          equ 5                             ; last number

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "round %d", 10, 0                                   ; line for one round

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows one line for each number.
;
; @details ebx is the counter. printf leaves it alone.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ebx, 1                                              ; begin with 1
.main_Next:
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, ebx                                            ; load the counter
  call      printf                                              ; show it
  inc       ebx                                                 ; count
  cmp       ebx, LAST                                           ; compare with the last number
  jle       .main_Next                                          ; repeat until all are shown
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

> **Not explained yet**
>
> - `push`: puts a number on the stack (chapter 24)
> - `call`: goes to a function (chapter 25)
> - `pop`: takes a number from the stack (chapter 24)

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 count.asm
PS> gcc count.obj -o count.exe
PS> .\count.exe
round 1
round 2
round 3
round 4
round 5
```

Every loop has four parts. If a loop doesn’t work, one of these four is wrong:

| **Part** | **Question**                                      | **Here**                  |
| -------- | ------------------------------------------------- | ------------------------- |
| start    | What must be ready before the first round?        | `mov ebx, 1`              |
| work     | What happens in each round?                       | show `ebx`                |
| step     | What changes, so that it comes closer to the end? | `inc ebx`                 |
| end      | When is it over?                                  | `cmp ebx, LAST` and `jle` |

The number that changes in each round is called the counter. It lies in `ebx` for a reason. `printf` is allowed to overwrite `eax`, `ecx`, `edx` and some others, but not `ebx`. Why that is so is the subject of chapter 27. Until then: **if there is a `call` in the loop, count in `ebx` or `r12d`**, and save them with `push` as in the programs of this book.

---

## Part 2: Follow it round by round

The best way to understand a loop is a table with one row for each round. This one adds the numbers from 1 to 4:

```nasm
  mov       ecx, 1                                              ; begin with 1
  mov       edx, 0                                              ; nothing is added yet
.main_Next:
  add       edx, ecx                                            ; add the counter to the sum
  inc       ecx                                                 ; count
  cmp       ecx, 4                                              ; compare with the last number
  jle       .main_Next                                          ; repeat until all are added
```

| **Round** | **add with `ecx`** | **`edx` after it** | **`ecx` after `inc`** | **Jump?**          |
| --------- | ------------------ | ------------------ | --------------------- | ------------------ |
| 1         | 1                  | 1                  | 2                     | yes, 2 ≤ 4         |
| 2         | 2                  | 3                  | 3                     | yes, 3 ≤ 4         |
| 3         | 3                  | 6                  | 4                     | yes, 4 ≤ 4         |
| 4         | 4                  | 10                 | 5                     | no, 5 is too large |

After the loop the counter is 5, one more than the last number that was used. That surprises many people.

The register `edx` collects something over all rounds. That is a pattern of its own, and you will use it every day: **begin with nothing, and add a little in each round.** The program `sum` does it with 100 numbers:

**`WEEK032/sum.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

LAST                          equ 100                           ; last number

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "sum %d", 10, 0                                     ; line for the result

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Adds in a loop.
;
; @details ecx is the counter, edx is the sum so far.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ecx, 1                                              ; begin with 1
  mov       edx, 0                                              ; nothing is added yet
.main_Next:
  add       edx, ecx                                            ; add the counter to the sum
  inc       ecx                                                 ; count
  cmp       ecx, LAST                                           ; compare with the last number
  jle       .main_Next                                          ; repeat until all are added
.main_Show:
  mov       edx, edx                                            ; load the sum
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

> **Not explained yet**
>
> - `call`: goes to a function (chapter 25)

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 sum.asm
PS> gcc sum.obj -o sum.exe
PS> .\sum.exe
sum 5050
```

> **Look deeper**
>
> There is a story about the mathematician Gauss, who got this task in school as a child. Write the numbers from 1 to 100 in a row, and below them from 100 to 1. Each pair gives 101, and there are 100 pairs. That is 10,100, and the half of it is 5,050. So a formula needs one multiplication and one division, where our loop needs about 400 instructions. A fast computer does not replace thinking. It makes thinking worth more.

---

## Part 3: Off by one

How many posts does a fence need that is 10 meters long, with a post at every meter? Not 10 but 11. In loops this happens all the time: one round too many, or one too few. Programmers call it an off-by-one error, and it is perhaps the most common mistake in the world.

| **Start** | **Jump back if** | **Rounds**    | **How many** |
| --------- | ---------------- | ------------- | ------------ |
| 1         | `jle` 10         | 1, 2, 3, … 10 | 10           |
| 1         | `jl` 10          | 1, 2, 3, … 9  | 9            |
| 0         | `jl` 10          | 0, 1, 2, … 9  | 10           |
| 0         | `jle` 10         | 0, 1, 2, … 10 | 11           |

Programmers like the third row. **Begin with 0 and stop before the count.** Then the number of rounds is exactly the number behind `cmp`. It also fits to memory: the first thing in a list lies 0 places behind its beginning.

Always test the first round and the last round with a pencil. The rounds in the middle are nearly always right.

---

## Part 4: Counting down

`dec` sets the zero flag. So a loop that counts down to 0 needs no `cmp`:

**`WEEK032/order.asm`**

```nasm
  mov       eax, 0                                              ; nothing is added yet
  mov       ecx, 5                                              ; begin with 5
.main_Next:
  add       eax, ecx                                            ; add the counter
  dec       ecx                                                 ; count down
  jnz       .main_Next                                          ; repeat until it is 0
  ret                                                           ; return to Windows
```

This program is one of your exercises, and there its lines are mixed. If the order doesn’t matter to you, counting down saves an instruction.

> **Look deeper**
>
> There really is an instruction with the name `loop`. It makes `rcx` smaller by 1 and jumps if it is not 0. It looks practical, but on most processors it is slower than `dec` and `jnz`. The makers of processors kept it only for old programs. So you will see it in old books, and not in this one.

---

## Part 5: When you don’t know how often

A counter is not always needed. Sometimes a loop runs until something happens: until the file ends, until the key is found, until the player gives up.

Here is a famous loop. Take any number. If it is even, halve it. If it is odd, multiply it by 3 and add 1. Do it again with the new number, until you reach 1:

**`WEEK032/hail.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

START                         equ 6                             ; first number

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "%d ", 0                                            ; one number
Text_End:
  db        10, 0                                               ; new line

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Halves even numbers. Odd numbers times 3, plus 1.
;
; @details It ends at 1. Nobody has proved that this always happens.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ebx, START                                          ; load the first number
.main_Next:
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, ebx                                            ; load the number
  call      printf                                              ; show it
  cmp       ebx, 1                                              ; is it 1?
  je        .main_Done                                          ; yes, that is the end
  test      ebx, 1                                              ; look at the lowest bit
  jnz       .main_Odd                                           ; branch if it is odd
.main_Even:
  shr       ebx, 1                                              ; divide by 2
  jmp       .main_Next                                          ; go on with the new number
.main_Odd:
  lea       ebx, [rbx+rbx*2+1]                                  ; times 3, plus 1
  jmp       .main_Next                                          ; go on with the new number
.main_Done:
  lea       rcx, [Text_End]                                     ; load address of the new line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

> **Not explained yet**
>
> - `push`: puts a number on the stack (chapter 24)
> - `call`: goes to a function (chapter 25)
> - `pop`: takes a number from the stack (chapter 24)

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 hail.asm
PS> gcc hail.obj -o hail.exe
PS> .\hail.exe
6 3 10 5 16 8 4 2 1 
```

Try 27 as the first number. It climbs to 9,232 and needs 111 steps. Computers have tried every number up to more than two hundred billion billion, and all of them arrived at 1. But **nobody has proved that it always happens**. It is an open question of mathematics, and it fits into ten lines of assembler.

**`WEEK032/hail.asm`**

```nasm
.main_Next:
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, ebx                                            ; load the number
  call      printf                                              ; show it
  cmp       ebx, 1                                              ; is it 1?
  je        .main_Done                                          ; yes, that is the end
  test      ebx, 1                                              ; look at the lowest bit
  jnz       .main_Odd                                           ; branch if it is odd
.main_Even:
  shr       ebx, 1                                              ; divide by 2
  jmp       .main_Next                                          ; go on with the new number
.main_Odd:
  lea       ebx, [rbx+rbx*2+1]                                  ; times 3, plus 1
  jmp       .main_Next                                          ; go on with the new number
.main_Done:
```

> **Not explained yet**
>
> - `call`: goes to a function (chapter 25)

Look at the shape. The question for the end stands in the **middle**, and two `jmp` go back to the same label. `lea` calculates 3 times the number plus 1 in one step, with the trick from chapter 20.

There is one more question about the end. Our loop with `ebx` asks at the **end** of the round. So it always runs at least once, even if there is nothing to do. If zero rounds must be possible, for example “for each enemy” when all are gone, ask **before** the first round.

> **Watch out**
>
> If the end is never reached, the program hangs. That is an endless loop. The terminal seems dead, and one core works at full speed. Press `Ctrl` and `C` to end the program. An endless loop is not always a mistake: a game runs in one until you close it.

---

## Part 6: A loop inside a loop

A picture has rows, and each row has places. So one loop goes over the rows, and inside it another one goes over the places of this row. We say the loops are nested.

**`WEEK032/room.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

WIDTH                         equ 12                            ; places in one row
HEIGHT                        equ 5                             ; number of rows
NEW_LINE                      equ 10                            ; code for a new line

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws walls at the edge and a floor inside.
;
; @details ebx is the row, r12d is the column. One loop runs inside the other.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ebx, 0                                              ; begin with the first row
.main_Row:
  mov       r12d, 0                                             ; begin with the first column
.main_Column:
  mov       ecx, '#'                                            ; expect a wall
  cmp       ebx, 0                                              ; first row?
  je        .main_Draw                                          ; yes, wall
  cmp       ebx, HEIGHT-1                                       ; last row?
  je        .main_Draw                                          ; yes, wall
  cmp       r12d, 0                                             ; first column?
  je        .main_Draw                                          ; yes, wall
  cmp       r12d, WIDTH-1                                       ; last column?
  je        .main_Draw                                          ; yes, wall
  mov       ecx, '.'                                            ; it is floor
.main_Draw:
  call      putchar                                             ; draw one place
  inc       r12d                                                ; go to the next column
  cmp       r12d, WIDTH                                         ; compare with the width
  jl        .main_Column                                        ; repeat for the whole row
.main_Row_Done:
  mov       ecx, NEW_LINE                                       ; load the code for a new line
  call      putchar                                             ; end the row
  inc       ebx                                                 ; go to the next row
  cmp       ebx, HEIGHT                                         ; compare with the height
  jl        .main_Row                                           ; repeat for all rows
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

> **Not explained yet**
>
> - `push`: puts a number on the stack (chapter 24)
> - `call`: goes to a function (chapter 25)
> - `pop`: takes a number from the stack (chapter 24)

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 room.asm
PS> gcc room.obj -o room.exe
PS> .\room.exe
############
#..........#
#..........#
#..........#
############
```

This is a room, seen from above. `#` is a wall and `.` is the floor. The map of a real Doom level is not much more than a better version of this picture.

![Figure](img/WEEK032-FIG01.svg)

*The inner loop runs completely for every single round of the outer one.*

> **Stop and predict**
>
> The room has 5 rows with 12 places. How often does `putchar` run for the places? And how often for the ends of the lines?
>
> Places: \_\_\_\_\_\_\_\_ Ends of lines: \_\_\_\_\_\_\_\_

60 places and 5 ends. **Nested loops multiply.** A picture with 1,920 times 1,080 points runs the inner part 2,073,600 times. If you save one beat there, you save two million beats for each picture. That is why the inner loop is the place where good programmers spend their time, and only there.

---

## Part 7: The code of this lesson

**`WEEK032/room.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

WIDTH                         equ 12                            ; places in one row
HEIGHT                        equ 5                             ; number of rows
NEW_LINE                      equ 10                            ; code for a new line

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws walls at the edge and a floor inside.
;
; @details ebx is the row, r12d is the column. One loop runs inside the other.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ebx, 0                                              ; begin with the first row
.main_Row:
  mov       r12d, 0                                             ; begin with the first column
.main_Column:
  mov       ecx, '#'                                            ; expect a wall
  cmp       ebx, 0                                              ; first row?
  je        .main_Draw                                          ; yes, wall
  cmp       ebx, HEIGHT-1                                       ; last row?
  je        .main_Draw                                          ; yes, wall
  cmp       r12d, 0                                             ; first column?
  je        .main_Draw                                          ; yes, wall
  cmp       r12d, WIDTH-1                                       ; last column?
  je        .main_Draw                                          ; yes, wall
  mov       ecx, '.'                                            ; it is floor
.main_Draw:
  call      putchar                                             ; draw one place
  inc       r12d                                                ; go to the next column
  cmp       r12d, WIDTH                                         ; compare with the width
  jl        .main_Column                                        ; repeat for the whole row
.main_Row_Done:
  mov       ecx, NEW_LINE                                       ; load the code for a new line
  call      putchar                                             ; end the row
  inc       ebx                                                 ; go to the next row
  cmp       ebx, HEIGHT                                         ; compare with the height
  jl        .main_Row                                           ; repeat for all rows
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

> **Not explained yet**
>
> - `push`: puts a number on the stack (chapter 24)
> - `call`: goes to a function (chapter 25)
> - `pop`: takes a number from the stack (chapter 24)

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

`putchar` is a small sister of `printf`. It writes a single letter. The letter `'#'` is really a number, here 35. NASM looks it up for us.

The program expects a wall first. Then it asks four questions, and each “yes” goes straight to the drawing. Only if all four answers are “no”, the wall is replaced by floor. Find the start, the work, the step and the end of both loops.

> **Try it**
>
> 1. Make the room 30 places wide and 10 rows high.
> 2. Put a door into the lower wall: a `.` in the last row at column 5.
> 3. Write `down.asm`, which counts from 5 to 1 and then says *Start!*

---

## Part 8: Common mistakes

- **The step is missing.** The counter never changes, and the loop is endless.
- **The start is inside the loop.** If the label stands above `mov ebx, 1`, every round begins with 1 again.
- **The counter lies in `ecx` and there is a `call` in the loop.** The function overwrites it.
- **`jne` with steps larger than 1.** The counter can jump over the end. Use `jl` or `jle`.

See every line of the programs of this chapter at work in [WEEK032a.md](WEEK032a.md).

---

## Part 9: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. How many rounds?

How often does the work run? Take care with the last row.

| **Start, step, end**                     | **Rounds** |
| ---------------------------------------- | ---------- |
| `ecx` = 0, `inc`, back if `jl` 8         |            |
| `ecx` = 1, `inc`, back if `jle` 8        |            |
| `ecx` = 8, `dec`, back if `jnz`          |            |
| `ecx` = 0, `add ecx, 3`, back if `jl` 10 |            |
| `ecx` = 20, `inc`, back if `jl` 10       |            |

### 2. Put the lines in order

The program adds 5 + 4 + 3 + 2 + 1. The label `.main_Next` belongs in front of one of the lines. In front of which one?

```nasm
[  ]  dec       ecx
[  ]  mov       eax, 0
[  ]  jnz       .main_Next
[  ]  add       eax, ecx
[  ]  mov       ecx, 5
```

### 3. Fill the gaps

6 × 7 with additions only.

```nasm
mov       eax, 0                    ; nothing is added yet
mov       ecx, 0                    ; no round is done yet
add       eax, _____                ; add 7 once more
_____       ecx                     ; count the round
cmp       ecx, 6                    ; compare with the number of rounds
_____        .main_Next             ; repeat for all rounds
ret                                 ; return to Windows
```

### 4. Trace it

Write one row for each round.

**`WEEK032/trace.asm`**

```nasm
  mov       eax, 3                                              ; load the first number
  mov       ecx, 0                                              ; no round is done yet
.main_Next:
  add       eax, eax                                            ; double the number
  inc       ecx                                                 ; count the round
  cmp       eax, 40                                             ; compare with the limit
  jl        .main_Next                                          ; repeat while it is less
```

| **Round** | **`eax` after `add`** | **`ecx` after `inc`** | **Jump?** |
| --------- | --------------------- | --------------------- | --------- |
| 1         |                       |                       |           |
| 2         |                       |                       |           |
| 3         |                       |                       |           |
| 4         |                       |                       |           |

### 5. Be the repair shop: ten numbers

The program should add the numbers 1 to 10. That is 55. It gives 45.

**`WEEK032/broken.asm`**

```nasm
  mov       eax, 0                                              ; nothing is added yet
  mov       ecx, 1                                              ; begin with 1
.main_Next:
  add       eax, ecx                                            ; add the counter
  inc       ecx                                                 ; count
  cmp       ecx, 10                                             ; compare with the last number
  jl        .main_Next                                          ; repeat while it is less
  ret                                                           ; return to Windows
```

### 6. Be the repair shop: no end

Why does this program never end? Write down the first six numbers of `eax`. Then repair it with a single other jump.

**`WEEK032/endless.asm`**

```nasm
  mov       eax, 0                                              ; begin with 0
.main_Next:
  add       eax, 2                                              ; go two steps
  cmp       eax, 9                                              ; compare with the end
  jne       .main_Next                                          ; repeat until they are equal
  ret                                                           ; return to Windows
```

### 7. Even numbers

Write `evens.asm`, which adds 2 + 4 + 6 and so on up to 20.

### 8. The seven times table

Write `table.asm`. It shows ten lines, from `1 x 7 = 7` to `10 x 7 = 70`. `printf` gets three numbers this time. The fourth place is `r9d`.

### 9. Stairs

Write `stairs.asm` with two loops. The first row has one `#`, the second one has two, and so on until five. Hint: the inner loop ends at the number of the row.

### 10. Count the digits

Write `digits.asm`. How many digits does 90,210 have? Divide by 10 until nothing is left, and count the rounds.

### 11. For the game

Things in a game don’t fall with the same speed all the time. They get faster. Begin with the place 0 and the speed 0. In each picture add 1 to the speed, and then add the speed to the place. Write `fall.asm`: after how many pictures has it fallen 100 points or more? You have just written the gravity of every jumping game. Make a table of the places on paper and look how the steps grow.

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 10: Review

1. Which four parts does every loop have?
2. A loop begins with 0 and jumps back with `jl` 25. How many rounds are that?
3. What is an off-by-one error?
4. When must the question for the end stand before the work?
5. An outer loop has 10 rounds and the inner one 20. How often does the inner work run?
6. Why do we count in `ebx` if there is a `call printf` in the loop?
7. *Chapter 22:* Which jump do you take for “less or equal” with a sign?
8. *Chapter 20:* How does `lea` multiply `ebx` by 3?
9. *Chapter 10:* Why does the processor guess the jump of a loop right most of the time?

---

## Part 11: The Programs of This Week

All programs of this chapter lie in the folder `WEEK032`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK032
```

| Program | What it does |
| --- | --- |
| [broken.asm](broken.asm) | Exercise: this program has a mistake. Find it. |
| [count.asm](count.asm) | Counts from 1 to 5. |
| [digits.asm](digits.asm) | Solution: counts the digits of a number. *(solution of an exercise)* |
| [down.asm](down.asm) | Solution: counts down for a rocket. *(solution of an exercise)* |
| [endless.asm](endless.asm) | Exercise: this program has a mistake. Find it. *(solution of an exercise)* |
| [evens.asm](evens.asm) | Solution: adds all even numbers up to 20. *(solution of an exercise)* |
| [fall.asm](fall.asm) | Solution: something falls 100 points. *(solution of an exercise)* |
| [fixed.asm](fixed.asm) | Solution: the repaired program. *(solution of an exercise)* |
| [gaps.asm](gaps.asm) | Exercise: this program has gaps in the book. *(solution of an exercise)* |
| [hail.asm](hail.asm) | A loop that nobody fully understands. |
| [order.asm](order.asm) | Exercise: the lines of this program are mixed in the book. |
| [room.asm](room.asm) | Draws a room from above. |
| [stairs.asm](stairs.asm) | Solution: draws stairs. *(solution of an exercise)* |
| [sum.asm](sum.asm) | Adds all numbers from 1 to 100. |
| [table.asm](table.asm) | Solution: shows the seven times table. *(solution of an exercise)* |
| [trace.asm](trace.asm) | Exercise: trace this program on paper. *(solution of an exercise)* |

Build a program and run it like this:

```powershell
PS> nasm -f win64 broken.asm
PS> gcc broken.obj -o broken.exe
PS> .\broken.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK032a.md](WEEK032a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [23-loops.pdf](../textbook/steps/23-loops.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. A loop is a jump that goes back.
2. A loop needs a beginning, a body, a change and an end.
3. Off by one is the most common mistake.
4. Counting down to zero saves a `cmp`.
5. In nested loops the inner one starts again in every round.

---

## Glossary

|                      |                                                |
| -------------------- | ---------------------------------------------- |
| **loop**             | A part of a program that runs again and again. |
| **counter**          | The number that changes in each round.         |
| **off-by-one error** | One round too many or too few.                 |
| **endless loop**     | A loop whose end is never reached.             |
| **nested**           | One inside the other.                          |

---

## Additional Resources

- [Slides of this week](WEEK032-SLIDES.pdf)
- [Every step in GDB](WEEK032a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/23-loops.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 31](../WEEK031/WEEK031.md) | [All weeks](../README.md#syllabus) | [Week 33](../WEEK033/WEEK033.md)
