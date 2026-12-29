# Week 35: Functions: call, ret and the Return Address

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

- Write a function and call it
- Follow the return address on the stack
- Give numbers to a function and get one back
- Read every program of this book from the first line to the last

This week belongs to **Chapter 25: Functions: call and ret** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf).

## Review from Week 34

Last week was about *The Stack: Your Own Room and Stack Overflow*. You should be able to explain these sentences in your own words:

- sub `rsp` makes room without writing
- Give back exactly as much as you took
- Old numbers stay below `rsp`, but nobody guards them
- When the stack is full, the program ends

---

You write the same four lines for the third time. Then you find a mistake in them, and you have to repair it in three places. And you forget one. Every programmer has been there, and the answer is always the same: write it once, give it a name, and use the name.

A function is a piece of code that can be used from any place and that comes back to this place.

---

## Part 1: Coming back is the hard part

Going there is easy. That is only a jump. But how does the function know where to return? It is called from many places, and the way back is different each time.

So somebody must write down the way back **before** jumping. That is what `call` does:

| **Instruction** | **What the processor does**                                  |
| --------------- | ------------------------------------------------------------ |
| `call Square`   | pushes the address of the **next** instruction, then jumps to `Square` |
| `ret`           | pops an address and jumps there                              |

The address on the stack is called the return address. The one who calls is the caller.

Here is a function that multiplies a number by itself, and a program that uses it three times:

**`WEEK035/square.asm`**

```nasm
;
; @brief   Multiplies a number by itself.
;
; @details It touches no other register.
;
; @param   ecx  the number
; @retval  eax  the product
;
Square:
.Square_Calculate:
  mov       eax, ecx                                            ; copy the number
  imul      eax, eax                                            ; multiply it by itself
  ret                                                           ; return to caller

;
; @brief   Shows three squares.
;
; @details The same two instructions do all three.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
.main_First:
  mov       ecx, 5                                              ; load the number
  call      Square                                              ; calculate the square
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, eax                                            ; load the result
  call      printf                                              ; show it
```

**`WEEK035/square.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "%d", 10, 0                                         ; line for one number

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Multiplies a number by itself.
;
; @details It touches no other register.
;
; @param   ecx  the number
; @retval  eax  the product
;
Square:
.Square_Calculate:
  mov       eax, ecx                                            ; copy the number
  imul      eax, eax                                            ; multiply it by itself
  ret                                                           ; return to caller

;
; @brief   Shows three squares.
;
; @details The same two instructions do all three.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
.main_First:
  mov       ecx, 5                                              ; load the number
  call      Square                                              ; calculate the square
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, eax                                            ; load the result
  call      printf                                              ; show it
.main_Second:
  mov       ecx, 12                                             ; load the number
  call      Square                                              ; calculate the square
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, eax                                            ; load the result
  call      printf                                              ; show it
.main_Third:
  mov       ecx, 100                                            ; load the number
  call      Square                                              ; calculate the square
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, eax                                            ; load the result
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 square.asm
PS> gcc square.obj -o square.exe
PS> .\square.exe
25
144
10000
```

![Figure](img/WEEK035-FIG01.svg)

*`call` leaves a note on the stack. `ret` reads it and throws it away.*

The numbers in the picture are examples. But look at the distance: the `call` lies at `0x1045` and has 5 bytes, so the next instruction lies at `0x104A`. **The return address is always the line after the call.**

You can check it. The function `Top` reads the top of the stack in its first line and gives it back. The program compares it with the address of the line after the call:

**`WEEK035/wayback.asm`**

```nasm
Top:
.Top_Read:
  mov       rax, [rsp]                                          ; read the top of the stack
  ret                                                           ; return to caller

;
; @brief   Compares the return address with the next line.
;
; @details lea gives the address of a line, just as it does for data.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  call      Top                                                 ; ask for the return address
.main_Next_Line:
  lea       rcx, [.main_Next_Line]                              ; load address of this line
  xor       edx, edx                                            ; clear the answer
  cmp       rax, rcx                                            ; compare both addresses
  sete      dl                                                  ; 1 if they are the same
.main_Show:
  mov       edx, edx                                            ; load the answer
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
```

**`WEEK035/wayback.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "The same: %d", 10, 0                               ; line for the answer

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Gives the address to which it will return.
;
; @details At the first line of a function it lies on top of the stack.
;
; @param   None
; @retval  rax  the return address
;
Top:
.Top_Read:
  mov       rax, [rsp]                                          ; read the top of the stack
  ret                                                           ; return to caller

;
; @brief   Compares the return address with the next line.
;
; @details lea gives the address of a line, just as it does for data.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  call      Top                                                 ; ask for the return address
.main_Next_Line:
  lea       rcx, [.main_Next_Line]                              ; load address of this line
  xor       edx, edx                                            ; clear the answer
  cmp       rax, rcx                                            ; compare both addresses
  sete      dl                                                  ; 1 if they are the same
.main_Show:
  mov       edx, edx                                            ; load the answer
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 wayback.asm
PS> gcc wayback.obj -o wayback.exe
PS> .\wayback.exe
The same: 1
```

---

## Part 2: Functions that call functions

What if a function calls another one? Then a second note goes on top of the first one. The stack is made for that. The last note is always the one that is needed first.

![Figure](img/WEEK035-FIG02.svg)

*`main` calls `Try`, and `Try` calls `Clamp`. The notes come and go.*

(The pictures show the top of the stack at the top of the page. In memory it has the smallest address.)

A program with a thousand functions works the same way. At every moment the stack holds the complete way back home. The debugger can read it: the command `bt`, short for *backtrace*, shows all functions that are waiting at this moment.

### `call and ret`: *call*

Pushes the address of the next line and jumps to the function.

**Flags it changes:** none.

**`WEEK035/steps/call.asm`**

```nasm
  mov       ecx, 5                                              ; load the number for the function
  call      Double                                              ; go to the function
  add       eax, 1                                              ; go on here afterwards
  ret                                                           ; return to Windows
```

The function that it calls:

```nasm
Double:
.Double_Steps:
  lea       eax, [rcx+rcx]                                      ; calculate twice the number
  ret                                                           ; return to the caller
```

Every line in words:

| **Line** | **Code**             | **What it does**                                             |
| -------- | -------------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:`       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov ecx, 5`         | It puts the number 5 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 31       | `call Double`        | It calls the function `Double`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Double`. When `Double` is done, its `ret` comes back to the next line. What `Double` does: Doubles a number. |
| 32       | `add eax, 1`         | It adds the number 1 to `eax` (4 bytes). The sum stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 33       | `ret`                | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 43       | `Double:`            | The function `Double` begins here. What it does: Doubles a number. |
| 44       | `.Double_Steps:`     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Double_Steps`. |
| 45       | `lea eax, [rcx+rcx]` | It works out the address in `rcx` plus `rcx` and puts this address into `eax`. It only calculates: it does not read the memory. No flag changes. |
| 46       | `ret`                | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 35 call
```

| **Step** | **Instruction**      | **`rip`**  | **`rsp`** | **`[rsp]`** | **`eax`** |
| -------- | -------------------- | ---------- | --------- | ----------- | --------- |
|          | at `main`            | `main`     | `S`       | `?`         | `?`       |
| 1        | `mov ecx, 5`         | `main+5`   | `S`       | `?`         | `?`       |
| 2        | `call Double`        | `Double`   | `S−8`     | `main+10`   | `?`       |
| 3        | `lea eax, [rcx+rcx]` | `Double+3` | `S−8`     | `main+10`   | `10`      |
| 4        | `ret`                | `main+10`  | `S`       | `?`         | `10`      |
| 5        | `add eax, 1`         | `main+13`  | `S`       | `?`         | `11`      |

Step 2 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff624cc1455 <main+5>:  call   0x7ff624cc145e <Double.Double_Steps>
(gdb) print $rip
$1 = (void (*)()) 0x7ff624cc1455 <main+5>
(gdb) print/x $rsp
$2 = 0x5ffe88
(gdb) x/1ag $rsp
0x5ffe88:  0x7ff624cc10c9 <__tmainCRTStartup+185>
(gdb) stepi

(gdb) print $rip
$3 = (void (*)()) 0x7ff624cc145e <Double.Double_Steps>
(gdb) print/x $rsp
$4 = 0x5ffe80
(gdb) x/1ag $rsp
0x5ffe80:  0x7ff624cc145a <main+10>
```

**Look:** Look at step 2. `rip` is at `Double`, `rsp` is 8 lower, and on the stack lies `main+10`. That is the address of the `add`, the way back. The `ret` in step 4 takes it from the stack, and `rip` is at `main+10` again.

**In a game:** The main loop of a game is mostly a list of calls: read the keys, move the enemies, draw the picture.

---

## Part 3: The promise

A good function makes a promise. You find it in the comment above it, and it is as important as the code:

**`WEEK035/clamp.asm`**

```nasm
;
; @brief   Keeps a number between two limits.
;
; @details It changes only eax.
;
; @param   ecx  the number
; @param   edx  the lower limit
; @param   r8d  the upper limit
; @retval  eax  the number inside the limits
;
```

- **`@brief`** says in one sentence what it does.
- **`@details`** says what you should know, but would not expect.
- **`@param`** says what it wants, and in which register. These inputs are called parameters.
- **`@retval`** says what you get back. This is the return value. It lies in `eax` or `rax`.

If the promise is clear, you can use the function without reading its code. You have done that with `printf` since the first chapter. You don’t know what is inside. You know what it promises.

**`WEEK035/clamp.asm`**

```nasm
Clamp:
.Clamp_Start:
  mov       eax, ecx                                            ; begin with the number
.Clamp_Lower:
  cmp       eax, edx                                            ; compare with the lower limit
  jge       .Clamp_Upper                                        ; branch if it is not too small
  mov       eax, edx                                            ; take the lower limit
.Clamp_Upper:
  cmp       eax, r8d                                            ; compare with the upper limit
  jle       .Clamp_Done                                         ; branch if it is not too large
  mov       eax, r8d                                            ; take the upper limit
.Clamp_Done:
  ret                                                           ; return to caller
```

`Clamp` keeps a number between two limits. You wrote this in chapter 22 as an exercise for the screen. Now it works for every number and every limit, and it exists only once. That is what a function is for.

> **Stop and predict**
>
> `Clamp` gets 130, 0 and 100. Which lines run, and what is in `eax` at the end?
>
> My answer: \_\_\_\_\_\_\_\_

**`WEEK035/clamp.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

LOWEST                        equ 0                             ; lower limit
HIGHEST                       equ 100                           ; upper limit

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "%d becomes %d", 10, 0                              ; line for one number

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Keeps a number between two limits.
;
; @details It changes only eax.
;
; @param   ecx  the number
; @param   edx  the lower limit
; @param   r8d  the upper limit
; @retval  eax  the number inside the limits
;
Clamp:
.Clamp_Start:
  mov       eax, ecx                                            ; begin with the number
.Clamp_Lower:
  cmp       eax, edx                                            ; compare with the lower limit
  jge       .Clamp_Upper                                        ; branch if it is not too small
  mov       eax, edx                                            ; take the lower limit
.Clamp_Upper:
  cmp       eax, r8d                                            ; compare with the upper limit
  jle       .Clamp_Done                                         ; branch if it is not too large
  mov       eax, r8d                                            ; take the upper limit
.Clamp_Done:
  ret                                                           ; return to caller

;
; @brief   Shows a number and what Clamp makes of it.
;
; @details A function may call other functions.
;
; @param   ecx  the number
; @retval  None
;
Try:
.Try_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ebx, ecx                                            ; keep the number
  mov       edx, LOWEST                                         ; load the lower limit
  mov       r8d, HIGHEST                                        ; load the upper limit
  call      Clamp                                               ; keep it inside
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, ebx                                            ; load the number
  mov       r8d, eax                                            ; load the result
  call      printf                                              ; show it
.Try_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Tries three numbers.
;
; @details One is too small, one is right and one is too large.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ecx, -20                                            ; load a small number
  call      Try                                                 ; show what happens
  mov       ecx, 55                                             ; load a number in between
  call      Try                                                 ; show what happens
  mov       ecx, 130                                            ; load a large number
  call      Try                                                 ; show what happens
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 clamp.asm
PS> gcc clamp.obj -o clamp.exe
PS> .\clamp.exe
-20 becomes 0
55 becomes 55
130 becomes 100
```

---

## Part 4: Which registers for the numbers?

The processor doesn’t care. `call` has nothing to do with numbers. A function could take its parameters from `rbx` or from memory. But if everybody did what they liked, nobody could use the functions of anybody else. So there is a rule, and on Windows it says: the first parameters go into `rcx`, `rdx`, `r8` and `r9`, and the result comes back in `rax`. We follow it from the start, for our own functions too. Chapter 27 has all the rules.

---

## Part 5: What makes a function good

- **It does one thing.** If you need the word “and” to say what it does, it is probably two functions.
- **Its name says what.** `Clamp`, `Show_Average`, `Draw_Box`. Not `Help2`.
- **It is short.** If you can see it all at once, you can be sure that it is right.
- **It does nothing in secret.** If it changes something that the caller doesn’t expect, the comment must say so.

A call costs a few beats: one push, two jumps, one pop. Both jumps are easy to guess for the processor. It even has a small stack of its own just for return addresses. So don’t be afraid of small functions.

---

## Part 6: The code of this lesson

**`WEEK035/clamp.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

LOWEST                        equ 0                             ; lower limit
HIGHEST                       equ 100                           ; upper limit

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "%d becomes %d", 10, 0                              ; line for one number

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Keeps a number between two limits.
;
; @details It changes only eax.
;
; @param   ecx  the number
; @param   edx  the lower limit
; @param   r8d  the upper limit
; @retval  eax  the number inside the limits
;
Clamp:
.Clamp_Start:
  mov       eax, ecx                                            ; begin with the number
.Clamp_Lower:
  cmp       eax, edx                                            ; compare with the lower limit
  jge       .Clamp_Upper                                        ; branch if it is not too small
  mov       eax, edx                                            ; take the lower limit
.Clamp_Upper:
  cmp       eax, r8d                                            ; compare with the upper limit
  jle       .Clamp_Done                                         ; branch if it is not too large
  mov       eax, r8d                                            ; take the upper limit
.Clamp_Done:
  ret                                                           ; return to caller

;
; @brief   Shows a number and what Clamp makes of it.
;
; @details A function may call other functions.
;
; @param   ecx  the number
; @retval  None
;
Try:
.Try_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ebx, ecx                                            ; keep the number
  mov       edx, LOWEST                                         ; load the lower limit
  mov       r8d, HIGHEST                                        ; load the upper limit
  call      Clamp                                               ; keep it inside
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, ebx                                            ; load the number
  mov       r8d, eax                                            ; load the result
  call      printf                                              ; show it
.Try_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Tries three numbers.
;
; @details One is too small, one is right and one is too large.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ecx, -20                                            ; load a small number
  call      Try                                                 ; show what happens
  mov       ecx, 55                                             ; load a number in between
  call      Try                                                 ; show what happens
  mov       ecx, 130                                            ; load a large number
  call      Try                                                 ; show what happens
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

`Try` is a function too. It keeps the number in `ebx` while `Clamp` works, because it is needed again for the line on the screen. So it first saves the old `rbx` of its caller.

> **Try it**
>
> 1. Give `Try` a fourth number: 100. Is it changed?
> 2. Build `clamp` and stop in `Clamp` with `gdb` and `break Clamp`. Type `bt`. Which functions are waiting? Type `x/1xg $rsp`. Compare the address with the one behind `#1` in the list.
> 3. Go back and read `WEEK005/gates.asm`. You know every single instruction in it now. In chapter 5 it was a riddle.

---

## Part 7: Common mistakes

- **The `ret` is missing.** The processor runs on into the next function in memory. It doesn’t see the empty line between them.
- **`jmp` and not `call`.** The function works, but its `ret` finds no note and goes somewhere else.
- **A jump into the middle of another function.** Then its `push` lines never ran, but its `pop` lines will.
- **The result is thrown away.** The next `call` overwrites `eax`. Copy the result first.

See every line of the programs of this chapter at work in [WEEK035a.md](WEEK035a.md).

---

## Part 8: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Who is waiting?

`main` calls `Game`, `Game` calls `Move`, `Move` calls `Clamp`. Now the processor is in `Clamp`. How many return addresses are on the stack? Which function gets control after the next `ret`, and which one after the second?

### 2. Put the lines in order

This is the inside of the function `Triple`, which multiplies a number by 3.

\_\_\_\_\_\_\_\_

`add eax, ecx`

\_\_\_\_\_\_\_\_

`ret`

\_\_\_\_\_\_\_\_

`mov eax, ecx`

\_\_\_\_\_\_\_\_

`add eax, eax`

### 3. Fill the gaps

`Double` gives back two times its number. The program should calculate 5 × 2 × 2.

```nasm
sub       rsp, 40                   ; reserve space on the stack
mov       ecx, 5                    ; load the number
_____      Double                   ; two times 5
mov       ecx, _____                ; hand the result on
call      _____                     ; two times 10
add       rsp, 40                   ; release the stack
ret                                 ; return to Windows
```

### 4. Follow the finger

Put your finger on the first line of `main` and follow the processor. Write down `ecx` after each `add`.

**`WEEK035/trace.asm`**

```nasm
Inner:
.Inner_Calculate:
  add       ecx, 3                                              ; add 3
  ret                                                           ; return to caller

;
; @brief   Calls Inner and doubles the result.
;
; @details Two return addresses are on the stack while Inner runs.
;
; @param   ecx  a number
; @retval  ecx  the new number
;
Outer:
.Outer_Calculate:
  call      Inner                                               ; add 3
  add       ecx, ecx                                            ; double it
  ret                                                           ; return to caller

;
; @brief   Calls Outer two times.
;
; @details Follow the processor with your finger.
;
; @param   None
; @retval  eax  the last number
;
main:
.main_Start:
  mov       ecx, 1                                              ; begin with 1
  call      Outer                                               ; first call
  call      Outer                                               ; second call
  mov       eax, ecx                                            ; load the answer
```

### 5. Be the repair shop

`One` should give 1, but the program ends with 2. The mistake is not in `main`.

**`WEEK035/broken.asm`**

```nasm
One:
.One_Load:
  mov       eax, 1                                              ; load 1

;
; @brief   Gives the number 2.
;
; @details It lies in memory directly behind One.
;
; @param   None
; @retval  eax  the number 2
;
Two:
.Two_Load:
  mov       eax, 2                                              ; load 2
  ret                                                           ; return to caller

;
; @brief   Asks for the number 1.
;
; @details The function gives another number.
;
; @param   None
; @retval  eax  should be 1
;
main:
.main_Start:
  sub       rsp, 40                                             ; reserve space on the stack
  call      One                                                 ; ask for 1
  add       rsp, 40                                             ; release the stack
```

### 6. Cube

Write a function `Cube` that gives a number times itself times itself. `main` calls it with 5 and returns the result. Write the comment first, and then the code!

### 7. How far apart?

Write a function `Distance` for two places on a line. From 10 to 30 it is 20, and from 30 to 10 it is 20, too. The result must never be below zero.

### 8. For the game

In a game the health changes in many places: a shot, a trap, a fall. If each place subtracts by itself, one of them will forget to stop at 0. Write a function `Hit` that takes the health and the damage, and gives the new health. `main` begins with 60 and calls it three times, with 25, 10 and 40. The result of each call is the input of the next one.

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 9: Review

1. Which two things does `call` do?
2. What does `ret` do?
3. Where does the return address point to?
4. What do `@param` and `@retval` say?
5. What happens if the `ret` is missing?
6. Why does the stack fit so well to functions that call functions?
7. *Chapter 24:* Why must a function give back all its room before `ret`?
8. *Chapter 22:* What does `jns` ask?
9. *Chapter 23:* A loop begins with 5 and ends with `dec` and `jnz`. How many rounds are that?

---

## Part 10: The Programs of This Week

All programs of this chapter lie in the folder `WEEK035`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK035
```

| Program | What it does |
| --- | --- |
| [apart.asm](apart.asm) | Solution: how far are two numbers apart? *(solution of an exercise)* |
| [broken.asm](broken.asm) | Exercise: this program has a mistake. Find it. |
| [clamp.asm](clamp.asm) | Keeps three numbers inside their limits. |
| [cube.asm](cube.asm) | Solution: a number times itself, three times. *(solution of an exercise)* |
| [fixed.asm](fixed.asm) | Solution: the repaired program. *(solution of an exercise)* |
| [gaps.asm](gaps.asm) | Exercise: this program has gaps in the book. *(solution of an exercise)* |
| [hit.asm](hit.asm) | Solution: a function for every hit in the game. *(solution of an exercise)* |
| [order.asm](order.asm) | Exercise: the lines of this program are mixed in the book. *(solution of an exercise)* |
| [square.asm](square.asm) | A function that is used three times. |
| [trace.asm](trace.asm) | Exercise: trace this program on paper. *(solution of an exercise)* |
| [wayback.asm](wayback.asm) | Looks at its own return address. |

Build a program and run it like this:

```powershell
PS> nasm -f win64 apart.asm
PS> gcc apart.obj -o apart.exe
PS> .\apart.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK035a.md](WEEK035a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [25-functions.pdf](../textbook/steps/25-functions.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. `call` puts the return address on the stack and jumps.
2. `ret` takes it from there.
3. `rsp` must be where it was before you use `ret`.
4. A function promises what it takes, what it gives back and what it destroys.
5. A good function does one thing.

---

## Glossary

|                    |                                                              |
| ------------------ | ------------------------------------------------------------ |
| **function**       | A piece of code with a name that returns to its caller.      |
| **caller**         | The code that calls a function.                              |
| **return address** | The address of the line after the `call`. It lies on the stack. |
| **parameter**      | A number that a function gets.                               |
| **return value**   | The number that a function gives back, in `rax`.             |
| **backtrace**      | The list of all functions that are waiting.                  |

---

## Additional Resources

- [Slides of this week](WEEK035-SLIDES.pdf)
- [Every step in GDB](WEEK035a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/25-functions.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 34](../WEEK034/WEEK034.md) | [All weeks](../README.md#syllabus) | [Week 36](../WEEK036/WEEK036.md)
