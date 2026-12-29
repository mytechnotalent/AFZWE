# Week 33: The Stack: push and pop, Byte by Byte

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

By the end of this week and the next one, you will be able to:

- Say exactly what `push` and `pop` do, byte by byte
- Use the stack to keep numbers safe and to turn an order around
- Make room on the stack for your own data
- Explain what a stack overflow is

This week belongs to **Chapter 24: The stack, byte by byte** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the first half of the chapter.

## Review from Week 32

Last week was about *Loops: Counting Up, Counting Down and Loops Inside Loops*. You should be able to explain these sentences in your own words:

- A loop is a jump that goes back
- A loop needs a beginning, a body, a change and an end
- Off by one is the most common mistake
- Counting down to zero saves a `cmp`
- In nested loops the inner one starts again in every round

---

In chapter 11 you saw the stack from far away: a pile of plates in memory. You have used it in every program since then, with `push rbx` and `sub rsp, 40`, without knowing why. Now we go close enough to touch the bytes.

---

## Part 1: Two instructions, taken apart

The stack is ordinary memory. Nothing about these bytes is special. Only one thing makes them a stack: the register `rsp`, the stack pointer, holds the address of the **top**, the last thing that was put there.

`push rax` is the same as these two lines, in one instruction:

```nasm
  sub       rsp, 8                                              ; go down by 8 bytes
  mov       [rsp], rax                                          ; store the number there
```

And `pop rcx` is the way back:

```nasm
  mov       rcx, [rsp]                                          ; load the number from the top
  add       rsp, 8                                              ; go up by 8 bytes
```

(There is one small difference. `push` and `pop` don’t change the flags, and `sub` and `add` do.)

Two things surprise everybody at first:

- **The stack grows downward.** The top of the stack has the smallest address. We still say “on top” for the last thing.
- **`pop` deletes nothing.** The bytes stay in memory. They are only below `rsp` now, and below `rsp` is no man’s land. The next `push`, or a function, or the system will write over them.

![Figure](img/WEEK033-FIG01.svg)

*The stack after `push 11` and `push 22`. Each place has 8 bytes.*

`push` always moves 8 bytes in our programs. You can push a register with 64 bits, a small number, or a qword in memory. `push eax` does not exist. NASM refuses it.

---

## Part 2: Watch rsp move

This program pushes numbers and shows two things in between: how far `rsp` has moved, and which number lies on top.

**`WEEK033/watch.asm`**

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
  db        "rsp moved by %lld, on top lies %lld", 10, 0        ; line for one step

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows how far rsp has moved, and the number on top.
;
; @details It must subtract its own return address and its own space.
;
; @param   rbx  first rsp
; @retval  None
;
Show:
.Show_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
.Show_Calculate:
  lea       rax, [rsp+48]                                       ; where rsp was before the call
  mov       rdx, rbx                                            ; load the first rsp
  sub       rdx, rax                                            ; subtract the new one
  mov       r8, [rax]                                           ; read what lies on top
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show both
.Show_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Pushes three numbers and takes them off again.
;
; @details rbx keeps the first rsp. r12 is saved only to have 16 bytes.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  mov       rbx, rsp                                            ; remember where rsp is now
.main_Push:
  push      11                                                  ; first number
  push      22                                                  ; second number
  call      Show                                                ; show the top
  push      33                                                  ; third number
  push      44                                                  ; fourth number
  call      Show                                                ; show the top
.main_Pop:
  pop       rax                                                 ; take 44 off
  pop       rax                                                 ; take 33 off
  call      Show                                                ; show the top
  pop       rax                                                 ; take 22 off
  pop       rax                                                 ; take 11 off
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

> **Not explained yet**
>
> - `call`: goes to a function (chapter 25)

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 watch.asm
PS> gcc watch.obj -o watch.exe
PS> .\watch.exe
rsp moved by 16, on top lies 22
rsp moved by 32, on top lies 44
rsp moved by 16, on top lies 22
```

Two pushes are 16 bytes, four are 32. After two pops the 22 is on top again. Nobody has touched it in the meantime.

> **Stop and predict**
>
> `rsp` is `0x7000`. Then come three `push`, one `pop` and one `push`. Where is `rsp` now?
>
> My answer: \_\_\_\_\_\_\_\_

Three down, one up, one down: together three places, 24 bytes. In hex 24 is `18`, so `rsp` is `0x6FE8`.

### `push`: *push*

Makes `rsp` smaller by 8 and stores its operand there.

**Flags it changes:** none.

**`WEEK033/steps/push.asm`**

```nasm
  mov       rax, 7                                              ; load a number
  push      rax                                                 ; put it on the stack
  mov       rax, 8                                              ; load another number
  push      rax                                                 ; put it on top
  pop       rax                                                 ; clean up the stack
  pop       rax                                                 ; clean up the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**       | **What it does**                                             |
| -------- | -------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:` | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov rax, 7`   | It puts the number 7 into `rax`. The old number in `rax` is gone. No flag changes. |
| 31       | `push rax`     | It puts the number in `rax` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 32       | `mov rax, 8`   | It puts the number 8 into `rax`. The old number in `rax` is gone. No flag changes. |
| 33       | `push rax`     | It puts the number in `rax` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 34       | `pop rax`      | It takes the top number from the stack and puts it into `rax`, then `rsp` becomes 8 larger. No flag changes. |
| 35       | `pop rax`      | It takes the top number from the stack and puts it into `rax`, then `rsp` becomes 8 larger. No flag changes. |
| 36       | `ret`          | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 33 push
```

| **Step** | **Instruction** | **`rax`** | **`rsp`** | **`[rsp]`** |
| -------- | --------------- | --------- | --------- | ----------- |
|          | at `main`       | `?`       | `S`       | `?`         |
| 1        | `mov rax, 7`    | `7`       | `S`       | `?`         |
| 2        | `push rax`      | `7`       | `S−8`     | `7`         |
| 3        | `mov rax, 8`    | `8`       | `S−8`     | `7`         |
| 4        | `push rax`      | `8`       | `S−16`    | `8`         |
| 5        | `pop rax`       | `8`       | `S−8`     | `7`         |
| 6        | `pop rax`       | `7`       | `S`       | `?`         |

Step 2 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff654f21455 <main+5>:  push   rax
(gdb) x/1dg $rsp
0x5ffe88:  140695963832521
(gdb) print/x $rsp
$1 = 0x5ffe88
(gdb) stepi

(gdb) x/1dg $rsp
0x5ffe80:  7
(gdb) print/x $rsp
$2 = 0x5ffe80
```

**Look:** S stands for the address in `rsp` when `main` began. After step 2 `rsp` is 8 lower, and the 7 lies there. After step 4 it is 16 lower, and the 8 is on top. The 7 is still below it.

**In a game:** Keeping a register safe while a function needs it for something else.

### `pop`: *pop*

Copies the number at the top of the stack into its operand and makes `rsp` larger by 8.

**Flags it changes:** none.

**`WEEK033/steps/pop.asm`**

```nasm
  mov       rax, 7                                              ; load a number
  push      rax                                                 ; put it on the stack
  mov       rax, 0                                              ; forget it
  pop       rcx                                                 ; take it from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**       | **What it does**                                             |
| -------- | -------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:` | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov rax, 7`   | It puts the number 7 into `rax`. The old number in `rax` is gone. No flag changes. |
| 31       | `push rax`     | It puts the number in `rax` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 32       | `mov rax, 0`   | It puts the number 0 into `rax`. The old number in `rax` is gone. No flag changes. |
| 33       | `pop rcx`      | It takes the top number from the stack and puts it into `rcx`, then `rsp` becomes 8 larger. No flag changes. |
| 34       | `ret`          | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 33 pop
```

| **Step** | **Instruction** | **`rax`** | **`rcx`** | **`rsp`** | **`[rsp]`** |
| -------- | --------------- | --------- | --------- | --------- | ----------- |
|          | at `main`       | `?`       | `?`       | `S`       | `?`         |
| 1        | `mov rax, 7`    | `7`       | `?`       | `S`       | `?`         |
| 2        | `push rax`      | `7`       | `?`       | `S−8`     | `7`         |
| 3        | `mov rax, 0`    | `0`       | `?`       | `S−8`     | `7`         |
| 4        | `pop rcx`       | `0`       | `7`       | `S`       | `?`         |

Step 4 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff6b3ac145b <main+11>:  pop    rcx
(gdb) info registers rcx
rcx            0x1                 1
(gdb) print/x $rsp
$1 = 0x5ffe80
(gdb) stepi

(gdb) info registers rcx
rcx            0x7                 7
(gdb) print/x $rsp
$2 = 0x5ffe88
```

**Look:** The 7 comes back, and here it goes into another register. `rsp` is at S again, as if nothing had happened. Below it the 7 still lies in memory, but nobody may count on it.

**In a game:** Every `push` at the beginning of a function has its `pop` at the end, in the opposite order.

---

## Part 3: Last in, first out

What you push last comes off first. That is called LIFO, *last in, first out*. This simple rule is good for three things.

**1. Keep something safe.** You need a register, but there is an important number in it. Push it, use the register, pop it again:

**`WEEK033/gaps.asm`**

```nasm
  mov       eax, 8                                              ; load a number
  push      rax                                                 ; keep it safe
  mov       eax, 6                                              ; load another number
  imul      eax, eax, 7                                         ; calculate with it
  pop       rcx                                                 ; get the first number back
  add       eax, ecx                                            ; add it
  ret                                                           ; return to Windows
```

If you keep several registers safe, you must take them off **in the opposite order**. That is why our programs end with a list of `pop` that is the beginning read backwards.

**2. Turn an order around.** In chapter 20 you divided 507 by 10 and got the digits 7, then 0, then 5. That is the wrong way for the screen. Push each digit as you find it. When you pop them, the 5 comes first:

![Figure](img/WEEK033-FIG02.svg)

*The digit that was found last is shown first.*

**`WEEK033/digits.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

NUMBER                        equ 507                           ; number to show
BASE                          equ 10                            ; divide by this

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Turns a number into letters.
;
; @details Division finds the last digit first. The stack turns the order around.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ebx, NUMBER                                         ; load the number
  mov       r12d, BASE                                          ; load the divisor
  mov       r13d, 0                                             ; no digit is on the stack
.main_Split:
  mov       eax, ebx                                            ; load what is left
  xor       edx, edx                                            ; clear the upper half
  div       r12d                                                ; edx is the last digit
  mov       ebx, eax                                            ; keep the rest
  push      rdx                                                 ; put the digit on the stack
  inc       r13d                                                ; count it
  cmp       ebx, 0                                              ; is anything left?
  jne       .main_Split                                         ; yes, go on
.main_Show:
  pop       rcx                                                 ; take the last digit off
  add       ecx, '0'                                            ; turn it into a letter
  call      Put                                                 ; show it
  dec       r13d                                                ; one digit less
  jnz       .main_Show                                          ; repeat for all digits
.main_End:
  mov       ecx, 10                                             ; load the code for a new line
  call      Put                                                 ; end the line
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows

;
; @brief   Shows one letter.
;
; @details rsp may lie anywhere, so it is rounded down first. rbp keeps the old one.
;
; @param   ecx  the letter
; @retval  None
;
Put:
.Put_Push_Registers:
  push      rbp                                                 ; push rbp to the stack
  mov       rbp, rsp                                            ; remember where rsp is
  and       rsp, -16                                            ; round down to 16 bytes
  sub       rsp, 32                                             ; reserve space on the stack
.Put_Show:
  call      putchar                                             ; show the letter
.Put_Pop_Registers:
  mov       rsp, rbp                                            ; go back to the old place
  pop       rbp                                                 ; pop rbp from the stack
  ret                                                           ; return to caller
```

> **Not explained yet**
>
> - `call`: goes to a function (chapter 25)

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 digits.asm
PS> gcc digits.obj -o digits.exe
PS> .\digits.exe
507
```

**`WEEK033/digits.asm`**

```nasm
.main_Split:
  mov       eax, ebx                                            ; load what is left
  xor       edx, edx                                            ; clear the upper half
  div       r12d                                                ; edx is the last digit
  mov       ebx, eax                                            ; keep the rest
  push      rdx                                                 ; put the digit on the stack
  inc       r13d                                                ; count it
  cmp       ebx, 0                                              ; is anything left?
  jne       .main_Split                                         ; yes, go on
.main_Show:
  pop       rcx                                                 ; take the last digit off
  add       ecx, '0'                                            ; turn it into a letter
  call      Put                                                 ; show it
  dec       r13d                                                ; one digit less
  jnz       .main_Show                                          ; repeat for all digits
```

> **Not explained yet**
>
> - `call`: goes to a function (chapter 25)

The first loop doesn’t know how many digits there are. So it counts them in `r13d`, and the second loop takes exactly as many off again. A digit is a number from 0 to 9, but the screen wants a letter. The letters `'0'` to `'9'` have the numbers 48 to 57, so adding `'0'` makes a letter out of the digit. More about that in chapter 35.

**3. Remember the way back.** That is what `call` and `ret` do, and it is the most important use of all. It gets chapter 25 for itself.

---

## Part 4: The Programs of This Week

All programs of this chapter lie in the folder `WEEK033`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK033
```

| Program | What it does |
| --- | --- |
| [broken.asm](broken.asm) | Exercise: this program has a mistake. Find it. |
| [calculator.asm](calculator.asm) | Solution: a calculator with a stack. *(solution of an exercise)* |
| [digits.asm](digits.asm) | Shows the digits of a number in the right order. |
| [fixed.asm](fixed.asm) | Solution: the repaired program. *(solution of an exercise)* |
| [gaps.asm](gaps.asm) | Exercise: this program has gaps in the book. |
| [order.asm](order.asm) | Exercise: the lines of this program are mixed in the book. *(solution of an exercise)* |
| [overflow.asm](overflow.asm) | Fills the stack until it is full. It crashes on purpose. |
| [room.asm](room.asm) | Uses room on the stack without push. |
| [trace.asm](trace.asm) | Exercise: trace this program on paper. *(solution of an exercise)* |
| [undo.asm](undo.asm) | Solution: takes back the last two moves. *(solution of an exercise)* |
| [watch.asm](watch.asm) | Watches rsp while numbers come and go. |

Build a program and run it like this:

```powershell
PS> nasm -f win64 broken.asm
PS> gcc broken.obj -o broken.exe
PS> .\broken.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK033a.md](WEEK033a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [24-stack.pdf](../textbook/steps/24-stack.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. `push` makes `rsp` 8 smaller and then writes.
2. `pop` reads and then makes `rsp` 8 larger.
3. The last thing in is the first thing out.
4. Every `push` needs its `pop`.

---

## Additional Resources

- [Slides of this week](WEEK033-SLIDES.pdf)
- [Every step in GDB](WEEK033a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/24-stack.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 32](../WEEK032/WEEK032.md) | [All weeks](../README.md#syllabus) | [Week 34](../WEEK034/WEEK034.md)
