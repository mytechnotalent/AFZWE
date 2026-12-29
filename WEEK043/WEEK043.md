# Week 43: Project: Guess the Number, Your First Complete Game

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

- Plan a program before you write it
- Make numbers that look like chance
- Build a game in small steps that always run
- Find a number between 1 and 100 with seven questions

This week belongs to **Chapter 31: Project: guess the number** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf).

## Review from Week 42

Last week was about *Recursion: Functions That Call Themselves*. You should be able to explain these sentences in your own words:

- Every recursion needs a smallest case
- Each `call` has a frame of its own
- The task must get smaller in each `call`
- Save what you need before the `call`
- A loop is better when it is just as simple

---

You know enough now. Jumps, loops, functions, text and input: that is a game. In this chapter you don’t learn many new instructions. You learn how to put things together.

---

## Part 1: The plan

The computer thinks of a number from 1 to 100. You guess. It says *too low*, *too high* or *right*. You have seven tries.

Don’t begin with typing. Begin with a plan in normal words. It is easier to repair a plan than a program:

![Figure](img/WEEK043-FIG01.svg)

*The plan of the game.*

Such a picture is called a flowchart. Each box with a question mark will become a `cmp` and a jump. The arrow that goes back will become a loop.

Now the second trick of professionals: **build in small steps, and run every step.** We make three programs. Each one works, and each one can do a little more.

---

## Part 2: Step 1: one guess

No chance yet and no loop. The secret number is 70, always. Only one question, and the right answer to it:

**`WEEK043/compare.asm`**

```nasm
.main_Compare:
  lea       rcx, [Text_Low]                                     ; expect that it is too low
  cmp       dword [Guess], SECRET                               ; compare both numbers
  jl        .main_Show                                          ; branch if it is less
  lea       rcx, [Text_High]                                    ; expect that it is too high
  jg        .main_Show                                          ; branch if it is greater
  lea       rcx, [Text_Right]                                   ; it must be right
.main_Show:
  call      printf                                              ; show the chosen line
```

**`WEEK043/compare.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen
extern scanf                                                    ; reads and understands input

global main                                                     ; let the linker see main

SECRET                        equ 70                            ; the number to find

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Ask:
  db        "Your guess: ", 0                                   ; question
Format:
  db        "%d", 0                                             ; what scanf should look for
Text_Low:
  db        "Too low.", 10, 0                                   ; line for a small number
Text_High:
  db        "Too high.", 10, 0                                  ; line for a large number
Text_Right:
  db        "Right!", 10, 0                                     ; line for the secret number

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Guess:
  resd      1                                                   ; the number that was typed

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Compares one guess with the secret number.
;
; @details There are three answers.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
.main_Ask:
  lea       rcx, [Text_Ask]                                     ; load address of the line
  call      printf                                              ; show it
  lea       rcx, [Format]                                       ; load address of the format
  lea       rdx, [Guess]                                        ; load address of the guess
  call      scanf                                               ; wait for the guess
.main_Compare:
  lea       rcx, [Text_Low]                                     ; expect that it is too low
  cmp       dword [Guess], SECRET                               ; compare both numbers
  jl        .main_Show                                          ; branch if it is less
  lea       rcx, [Text_High]                                    ; expect that it is too high
  jg        .main_Show                                          ; branch if it is greater
  lea       rcx, [Text_Right]                                   ; it must be right
.main_Show:
  call      printf                                              ; show the chosen line
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 compare.asm
PS> gcc compare.obj -o compare.exe
PS> .\compare.exe
Your guess: 50
Too low.
```

Look closely at the order. One `cmp` is enough for three answers. `lea` and `mov` don’t change the flags. So we can expect the first answer, jump if it was right, load the next answer and jump again **with the same flags**.

Test all three cases now: 50, 90 and 70. If something is wrong, it must be in these few lines. That is the advantage of small steps.

---

## Part 3: Step 2: a number that looks like chance

A processor can’t throw a die. It does exactly what the instructions say, and the same start always gives the same result. So how can it choose a number that nobody knows?

It cheats. It calculates a row of numbers that **looks** wild. Each number is made from the one before:

new number = old number × 1,103,515,245 + 12,345

Only the lower 32 bits are kept. The multiplication mixes all bits, the addition moves them, and the front is lost. Such numbers are called pseudo-random, which means “not really random”.

**`WEEK043/guess.asm`**

```nasm
Random:
.Random_Next:
  mov       ecx, ecx                                            ; keep the count
  imul      eax, [Seed], 1103515245                             ; mix the bits
  add       eax, 12345                                          ; and move them
  mov       [Seed], eax                                         ; keep it for the next time
.Random_Cut:
  shr       eax, 16                                             ; the upper bits are better mixed
  xor       edx, edx                                            ; clear the upper half
  div       ecx                                                 ; edx is the remainder
  mov       eax, edx                                            ; give it back
  ret                                                           ; return to caller
```

After that the number is cut to the size that we need. You know the instruction for it: the remainder of a division by 100 is always between 0 and 99. We take the upper bits with `shr`, because the lowest bits of this row are not mixed well: the very lowest one only changes between 0 and 1, again and again.

The first number of the row is called the seed. In the program `dice` the seed is always 1:

**`WEEK043/dice.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

SIDES                         equ 6                             ; sides of the die

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Seed:
  dd        1                                                   ; where the row of numbers begins
Text:
  db        "%d ", 0                                            ; one throw
Text_End:
  db        10, 0                                               ; new line

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Gives a number that looks like chance.
;
; @details The next number is calculated from the last one.
;
; @param   ecx  how many different numbers
; @retval  eax  a number from 0 to that count minus 1
;
Random:
.Random_Next:
  mov       ecx, ecx                                            ; keep the count
  imul      eax, [Seed], 1103515245                             ; mix the bits
  add       eax, 12345                                          ; and move them
  mov       [Seed], eax                                         ; keep it for the next time
.Random_Cut:
  shr       eax, 16                                             ; the upper bits are better mixed
  xor       edx, edx                                            ; clear the upper half
  div       ecx                                                 ; edx is the remainder
  mov       eax, edx                                            ; give it back
  ret                                                           ; return to caller

;
; @brief   Shows ten throws.
;
; @details The row is the same each time, because the seed is the same.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ebx, 10                                             ; ten throws
.main_Next:
  mov       ecx, SIDES                                          ; load the number of sides
  call      Random                                              ; throw the die
  inc       eax                                                 ; from 1 to 6, not from 0 to 5
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, eax                                            ; load the throw
  call      printf                                              ; show it
  dec       ebx                                                 ; one throw less
  jnz       .main_Next                                          ; repeat for all throws
  lea       rcx, [Text_End]                                     ; load address of the line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 dice.asm
PS> gcc dice.obj -o dice.exe
PS> .\dice.exe
3 1 4 4 4 2 3 6 3 1 
```

Run it again. You get **the same throws**. That is sometimes a nuisance and sometimes a gift. If your game has a mistake, you can play exactly the same game again until you find it. Some games even sell it as a feature: with the same seed two friends get the same world.

> **Look deeper**
>
> Good for games does not mean good for secrets. If somebody sees a few numbers of this row, they can calculate all others. For passwords and keys the processor and the system have other sources: tiny disturbances in the electricity, the exact time of your keys, the noise of a sensor. If you ever need a secret number, ask the system for it, and never use a function like this one.

---

## Part 4: Step 3: a different number every time

For the game we need another seed at every start. What is different at every start? The time! The function `time` gives the number of seconds since the first of January 1970. Every second begins another row:

**`WEEK043/guess.asm`**

```nasm
.main_Prepare:
  xor       ecx, ecx                                            ; time should only give it back
  call      time                                                ; seconds since 1970
  mov       [Seed], eax                                         ; begin the row at another place
  mov       ecx, HIGHEST                                        ; load the count of numbers
  call      Random                                              ; choose one
  lea       ebx, [rax+1]                                        ; from 1 to 100
  mov       r12d, 1                                             ; the first try
```

`Random` gives 0 to 99, so we add 1. We put the secret number into `ebx`, the number of the try into `r12d`, and both survive all calls.

**`WEEK043/guess.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern getchar                                                  ; reads one letter
extern printf                                                   ; writes text on the screen
extern scanf                                                    ; reads and understands input
extern time                                                     ; seconds since the year 1970

global main                                                     ; let the linker see main

HIGHEST                       equ 100                           ; largest secret number
TRIES                         equ 7                             ; how many guesses the player has

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Seed:
  dd        1                                                   ; where the row of numbers begins
Text_Start:
  db        "I think of a number from 1 to %d.", 10             ; first line
  db        "You have %d tries.", 10, 0                         ; second line
Text_Ask:
  db        "Guess %d: ", 0                                     ; question
Format:
  db        "%d", 0                                             ; what scanf should look for
Text_Low:
  db        "Too low.", 10, 0                                   ; line for a small number
Text_High:
  db        "Too high.", 10, 0                                  ; line for a large number
Text_Won:
  db        "Right! Tries: %d", 10, 0                           ; line for the winner
Text_Lost:
  db        "It was %d. Next time!", 10, 0                      ; line for the loser

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Guess:
  resd      1                                                   ; the number that was typed

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Gives a number that looks like chance.
;
; @details The next number is calculated from the last one.
;
; @param   ecx  how many different numbers
; @retval  eax  a number from 0 to that count minus 1
;
Random:
.Random_Next:
  mov       ecx, ecx                                            ; keep the count
  imul      eax, [Seed], 1103515245                             ; mix the bits
  add       eax, 12345                                          ; and move them
  mov       [Seed], eax                                         ; keep it for the next time
.Random_Cut:
  shr       eax, 16                                             ; the upper bits are better mixed
  xor       edx, edx                                            ; clear the upper half
  div       ecx                                                 ; edx is the remainder
  mov       eax, edx                                            ; give it back
  ret                                                           ; return to caller

;
; @brief   Asks until the player types a number.
;
; @details What scanf did not understand is thrown away, up to the Enter key.
;
; @param   ecx  number of the try
; @retval  eax  1 for a guess, 0 if there is no more input
;
Read_Guess:
.Read_Guess_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ebx, ecx                                            ; keep the number of the try
.Read_Guess_Ask:
  lea       rcx, [Text_Ask]                                     ; load address of the line
  mov       edx, ebx                                            ; load the number of the try
  call      printf                                              ; show it
  lea       rcx, [Format]                                       ; load address of the format
  lea       rdx, [Guess]                                        ; load address of the guess
  call      scanf                                               ; wait for the guess
  cmp       eax, 1                                              ; was one number understood?
  je        .Read_Guess_Pop_Registers                           ; yes, return 1
.Read_Guess_Clean:
  call      getchar                                             ; take one letter away
  cmp       eax, 10                                             ; was it the Enter key?
  je        .Read_Guess_Ask                                     ; yes, ask again
  cmp       eax, -1                                             ; is there no more input?
  jne       .Read_Guess_Clean                                   ; there is, take the next one away
  mov       eax, 0                                              ; nobody will answer any more
.Read_Guess_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Plays one game.
;
; @details ebx is the secret number, r12d is the number of the try.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
.main_Prepare:
  xor       ecx, ecx                                            ; time should only give it back
  call      time                                                ; seconds since 1970
  mov       [Seed], eax                                         ; begin the row at another place
  mov       ecx, HIGHEST                                        ; load the count of numbers
  call      Random                                              ; choose one
  lea       ebx, [rax+1]                                        ; from 1 to 100
  mov       r12d, 1                                             ; the first try
  lea       rcx, [Text_Start]                                   ; load address of the line
  mov       edx, HIGHEST                                        ; load the largest number
  mov       r8d, TRIES                                          ; load the number of tries
  call      printf                                              ; show it
.main_Next:
  mov       ecx, r12d                                           ; load the number of the try
  call      Read_Guess                                          ; ask the player
  cmp       eax, 0                                              ; is there no more input?
  je        .main_Lost                                          ; then the game is over
.main_Compare:
  lea       rcx, [Text_Low]                                     ; expect that it is too low
  cmp       [Guess], ebx                                        ; compare with the secret number
  je        .main_Won                                           ; branch if both are equal
  jl        .main_Hint                                          ; branch if it is less
  lea       rcx, [Text_High]                                    ; it is too high
.main_Hint:
  call      printf                                              ; show the hint
  inc       r12d                                                ; go to the next try
  cmp       r12d, TRIES                                         ; compare with the last one
  jle       .main_Next                                          ; repeat until all are used
.main_Lost:
  lea       rcx, [Text_Lost]                                    ; load address of the sad line
  mov       edx, ebx                                            ; load the secret number
  jmp       .main_Show                                          ; skip the other part
.main_Won:
  lea       rcx, [Text_Won]                                     ; load address of the good line
  mov       edx, r12d                                           ; load the number of tries
.main_Show:
  call      printf                                              ; show the last line
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 guess.asm
PS> gcc guess.obj -o guess.exe
PS> .\guess.exe
I think of a number from 1 to 100.
You have 7 tries.
Guess 1: 50
Too high.
Guess 2: hello
Guess 2: 25
Too low.
Guess 3: 37
Too low.
Guess 4: 43
Too high.
Guess 5: 40
Too high.
Guess 6: 38
Too low.
Guess 7: 39
Right! Tries: 7
```

Look at the second guess. Somebody typed *hello*, and the game simply asked again. This is the work of the function `Read_Guess`. If `scanf` understands nothing, the wrong letters are still waiting in the input. So a small loop throws them away, up to the `Enter` key:

**`WEEK043/guess.asm`**

```nasm
Read_Guess:
.Read_Guess_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ebx, ecx                                            ; keep the number of the try
.Read_Guess_Ask:
  lea       rcx, [Text_Ask]                                     ; load address of the line
  mov       edx, ebx                                            ; load the number of the try
  call      printf                                              ; show it
  lea       rcx, [Format]                                       ; load address of the format
  lea       rdx, [Guess]                                        ; load address of the guess
  call      scanf                                               ; wait for the guess
  cmp       eax, 1                                              ; was one number understood?
  je        .Read_Guess_Pop_Registers                           ; yes, return 1
.Read_Guess_Clean:
  call      getchar                                             ; take one letter away
  cmp       eax, 10                                             ; was it the Enter key?
  je        .Read_Guess_Ask                                     ; yes, ask again
  cmp       eax, -1                                             ; is there no more input?
  jne       .Read_Guess_Clean                                   ; there is, take the next one away
  mov       eax, 0                                              ; nobody will answer any more
.Read_Guess_Pop_Registers:
```

---

## Part 5: Why seven tries are enough

If you always guess the number in the **middle**, every answer removes half of all numbers that are possible:

|                    |     |     |     |     |     |     |     |
| ------------------ | --- | --- | --- | --- | --- | --- | --- |
| **Guess**          | 1   | 2   | 3   | 4   | 5   | 6   | 7   |
| **Left before it** | 100 | 50  | 25  | 12  | 6   | 3   | 1   |

After seven guesses nothing can hide any more. With 1,000 numbers you need only ten guesses, and with a million only twenty. This way of searching is called binary search. Without it no phone could find a name in its list as fast as it does. You will build it for a sorted list in chapter 42.

> **Stop and predict**
>
> You have one billion numbers. How many guesses do you need at most? Hint: 2 to the power of 10 is about 1,000.
>
> My answer: \_\_\_\_\_\_\_\_

Thirty. A thousand times a thousand times a thousand, and 10 + 10 + 10.

---

## Part 6: The code of this lesson

**`WEEK043/guess.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern getchar                                                  ; reads one letter
extern printf                                                   ; writes text on the screen
extern scanf                                                    ; reads and understands input
extern time                                                     ; seconds since the year 1970

global main                                                     ; let the linker see main

HIGHEST                       equ 100                           ; largest secret number
TRIES                         equ 7                             ; how many guesses the player has

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Seed:
  dd        1                                                   ; where the row of numbers begins
Text_Start:
  db        "I think of a number from 1 to %d.", 10             ; first line
  db        "You have %d tries.", 10, 0                         ; second line
Text_Ask:
  db        "Guess %d: ", 0                                     ; question
Format:
  db        "%d", 0                                             ; what scanf should look for
Text_Low:
  db        "Too low.", 10, 0                                   ; line for a small number
Text_High:
  db        "Too high.", 10, 0                                  ; line for a large number
Text_Won:
  db        "Right! Tries: %d", 10, 0                           ; line for the winner
Text_Lost:
  db        "It was %d. Next time!", 10, 0                      ; line for the loser

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Guess:
  resd      1                                                   ; the number that was typed

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Gives a number that looks like chance.
;
; @details The next number is calculated from the last one.
;
; @param   ecx  how many different numbers
; @retval  eax  a number from 0 to that count minus 1
;
Random:
.Random_Next:
  mov       ecx, ecx                                            ; keep the count
  imul      eax, [Seed], 1103515245                             ; mix the bits
  add       eax, 12345                                          ; and move them
  mov       [Seed], eax                                         ; keep it for the next time
.Random_Cut:
  shr       eax, 16                                             ; the upper bits are better mixed
  xor       edx, edx                                            ; clear the upper half
  div       ecx                                                 ; edx is the remainder
  mov       eax, edx                                            ; give it back
  ret                                                           ; return to caller

;
; @brief   Asks until the player types a number.
;
; @details What scanf did not understand is thrown away, up to the Enter key.
;
; @param   ecx  number of the try
; @retval  eax  1 for a guess, 0 if there is no more input
;
Read_Guess:
.Read_Guess_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ebx, ecx                                            ; keep the number of the try
.Read_Guess_Ask:
  lea       rcx, [Text_Ask]                                     ; load address of the line
  mov       edx, ebx                                            ; load the number of the try
  call      printf                                              ; show it
  lea       rcx, [Format]                                       ; load address of the format
  lea       rdx, [Guess]                                        ; load address of the guess
  call      scanf                                               ; wait for the guess
  cmp       eax, 1                                              ; was one number understood?
  je        .Read_Guess_Pop_Registers                           ; yes, return 1
.Read_Guess_Clean:
  call      getchar                                             ; take one letter away
  cmp       eax, 10                                             ; was it the Enter key?
  je        .Read_Guess_Ask                                     ; yes, ask again
  cmp       eax, -1                                             ; is there no more input?
  jne       .Read_Guess_Clean                                   ; there is, take the next one away
  mov       eax, 0                                              ; nobody will answer any more
.Read_Guess_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Plays one game.
;
; @details ebx is the secret number, r12d is the number of the try.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
.main_Prepare:
  xor       ecx, ecx                                            ; time should only give it back
  call      time                                                ; seconds since 1970
  mov       [Seed], eax                                         ; begin the row at another place
  mov       ecx, HIGHEST                                        ; load the count of numbers
  call      Random                                              ; choose one
  lea       ebx, [rax+1]                                        ; from 1 to 100
  mov       r12d, 1                                             ; the first try
  lea       rcx, [Text_Start]                                   ; load address of the line
  mov       edx, HIGHEST                                        ; load the largest number
  mov       r8d, TRIES                                          ; load the number of tries
  call      printf                                              ; show it
.main_Next:
  mov       ecx, r12d                                           ; load the number of the try
  call      Read_Guess                                          ; ask the player
  cmp       eax, 0                                              ; is there no more input?
  je        .main_Lost                                          ; then the game is over
.main_Compare:
  lea       rcx, [Text_Low]                                     ; expect that it is too low
  cmp       [Guess], ebx                                        ; compare with the secret number
  je        .main_Won                                           ; branch if both are equal
  jl        .main_Hint                                          ; branch if it is less
  lea       rcx, [Text_High]                                    ; it is too high
.main_Hint:
  call      printf                                              ; show the hint
  inc       r12d                                                ; go to the next try
  cmp       r12d, TRIES                                         ; compare with the last one
  jle       .main_Next                                          ; repeat until all are used
.main_Lost:
  lea       rcx, [Text_Lost]                                    ; load address of the sad line
  mov       edx, ebx                                            ; load the secret number
  jmp       .main_Show                                          ; skip the other part
.main_Won:
  lea       rcx, [Text_Won]                                     ; load address of the good line
  mov       edx, r12d                                           ; load the number of tries
.main_Show:
  call      printf                                              ; show the last line
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

171 lines. A few weeks ago you didn’t know what a register is. Read the program once from top to bottom, and stop at each line that you could not explain to a friend. There should not be many.

> **Try it**
>
> 1. Play it. Then play it with the strategy of the middle.
> 2. Change `HIGHEST` to 1000. How many tries are fair?
> 3. Set the seed to 1 and remove the call of `time`. Which number is it always? Why is that useful while you are building the game?

---

## Part 7: Common mistakes

- **Forgetting the seed.** Every game has the same secret number.
- **`Random` with + 1 in the wrong place.** 0 to 99 becomes 1 to 100 only **after** the division.
- **Writing the whole program before the first test.** Then you search for five mistakes at once.
- **Calling `time` for each number.** In one second you would get the same number many times. Set the seed once.

See every line of the programs of this chapter at work in [WEEK043a.md](WEEK043a.md).

---

## Part 8: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Be the generator

A tiny generator for paper: new number = (old number × 5 + 3), and then only the remainder of a division by 16. The seed is 1. Write the first eight numbers. Do you ever get the same number twice before all 16 were there?

### 2. Which question?

The number is between 1 and 100. The answers were: 50 too low, 75 too high, 62 too high. Which guess is the best one now? How many numbers are possible before it?

### 3. Cut it right

`Random` gives a number from 0 to n − 1. What do you write to get these numbers?

| **You want**                | **`Random` with** | **Then** |
| --------------------------- | ----------------- | -------- |
| a die: 1 to 6               |                   |          |
| a coin: 0 or 1              |                   |          |
| a place from 10 to 19       |                   |          |
| an even number from 0 to 98 |                   |          |

### 4. Be the repair shop

Somebody wants to say *warm* if the guess is less than 5 away from the secret number in `ebx`. It says *warm* for every guess that is too low. Why? Repair it with two more instructions.

```nasm
  mov       eax, [Guess]                                        ; load the guess
  sub       eax, ebx                                            ; how far away is it?
  cmp       eax, 5                                              ; compare with the limit
  jl        .main_Warm                                          ; branch if it is less
```

### 5. Warm and cold

Build it into the game and call it `warm.asm`: after *Too low* or *Too high* the game says *But you are close!* if the guess was less than 5 away.

### 6. Play again

Write `again.asm`. Take the question from `yesno` in chapter 29 and let the player play as often as they want. Which lines belong into the loop, and which ones must run only once?

### 7. Now the computer guesses

Turn it around. **You** think of a number, and the program asks. It keeps the lowest and the highest number that are still possible, and always asks for the middle. You answer with `l` for *too low*, `h` for *too high* or `r` for *right*. Write `reverse.asm`. What should happen if somebody cheats?

### 8. For the game

Enemies should not always hit. That would be unfair. Ours should hit 30 times out of 100. How do you decide that with `Random`? Write `chance.asm`: shoot 1,000 times and count the hits. The result will not be exactly 300. Why is that right?

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 9: Review

1. Why do we build a program in small steps?
2. What does pseudo-random mean?
3. What is a seed?
4. Why can the program use the flags of one `cmp` for three answers?
5. How many guesses do you need for 1,000 numbers?
6. Why must `Read_Guess` throw letters away?
7. *Chapter 20:* Where is the remainder after `div ecx`?
8. *Chapter 27:* Why does the secret number lie in `ebx`?
9. *Chapter 25:* `Random` changes something in memory. Where does it say so?

---

## Part 10: The Programs of This Week

All programs of this chapter lie in the folder `WEEK043`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK043
```

| Program | What it does |
| --- | --- |
| [again.asm](again.asm) | The guessing game asks if the player wants another game. *(solution of an exercise)* |
| [chance.asm](chance.asm) | Solution: an enemy that hits 30 times out of 100. *(solution of an exercise)* |
| [compare.asm](compare.asm) | Step 1 of the project: one single guess. |
| [dice.asm](dice.asm) | Throws a die ten times. |
| [guess.asm](guess.asm) | The finished project: guess the number. |
| [reverse.asm](reverse.asm) | Solution: now the computer guesses. *(solution of an exercise)* |
| [rounds.asm](rounds.asm) | Step 2 of the project: seven tries, but always the same number. *(solution of an exercise)* |
| [warm.asm](warm.asm) | The guessing game says if a guess is close. *(solution of an exercise)* |

Build a program and run it like this:

```powershell
PS> nasm -f win64 again.asm
PS> gcc again.obj -o again.exe
PS> .\again.exe
```

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK043a.md](WEEK043a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [31-guess.pdf](../textbook/steps/31-guess.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. Plan before you write.
2. Build in small steps that always run.
3. Random numbers of a computer are calculated.
4. The clock is a good seed.
5. Seven questions are enough for one hundred numbers.

---

## Glossary

|                   |                                                              |
| ----------------- | ------------------------------------------------------------ |
| **flowchart**     | A picture of the ways through a program.                     |
| **pseudo-random** | Calculated, but it looks like chance.                        |
| **seed**          | The number with which a row of such numbers begins.          |
| **binary search** | Always asking for the middle, so that half of all answers disappears. |

---

## Additional Resources

- [Slides of this week](WEEK043-SLIDES.pdf)
- [Every step in GDB](WEEK043a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/31-guess.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 42](../WEEK042/WEEK042.md) | [All weeks](../README.md#syllabus) | [Week 44](../WEEK044/WEEK044.md)
