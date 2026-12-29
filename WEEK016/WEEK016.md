# Week 16: Your First Program: Watching the Processor Work in GDB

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

- Write a program, build it and run it
- Explain what `mov` and `ret` do
- Say which number stands in a box after every line
- Run a program one instruction at a time in the debugger
- Read the messages of NASM and repair a broken program

This week belongs to **Chapter 12: Your first program** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the second half of the chapter.

## Review from Week 15

Last week was about *Your First Program: mov, ret and Building It Yourself*. You should be able to explain these sentences in your own words:

- `mov` copies a number into a register
- `ret` goes back to whoever called you
- The number in `eax` at the end is the answer of your program
- NASM reads the text, GCC links the program

---

## Part 1: A box holds only one number

Now read before you run. This is the most important exercise in this book, and you will do it in every chapter. A person who can say what code *will* do can also find out why it does something wrong.

> **Stop and predict**
>
> What is the exit code of this program? Write it down before you read on.
>
> **`WEEK016/twice.asm`**
>
> ```nasm
>   mov       eax, 5                                              ; put 5 into eax
>   mov       eax, 9                                              ; put 9 into eax
>   ret                                                           ; return to Windows
> ```
>
> My answer: \_\_\_\_\_\_\_\_

Build it and run it:

**`WEEK016/twice.asm`**

```nasm
global main                                                     ; let the linker see main

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows that a box holds only one number.
;
; @details The second number replaces the first one.
;
; @param   None
; @retval  eax  the last number
;
main:
.main_Start:
  mov       eax, 5                                              ; put 5 into eax
  mov       eax, 9                                              ; put 9 into eax
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 twice.asm
PS> gcc twice.obj -o twice.exe
PS> .\twice.exe
PS> $LASTEXITCODE
9
```

It is 9. The processor does one line after the other. First it puts 5 into `eax`. Then it puts 9 into the same box, and the 5 is gone forever. There is no way to get it back.

The two numbers are not added. A `mov` never adds. It only replaces.

We can write down what happens in a table. Programmers call this tracing. You go through the program with your finger, line by line, and you write down every box after each line:

| **After this line** | **eax**                |
| ------------------- | ---------------------- |
| `mov eax, 5`        | 5                      |
| `mov eax, 9`        | 9                      |
| `ret`               | 9, and Windows gets it |

---

## Part 2: mov makes a copy

The second operand does not have to be a number. It can be another register:

mov eax, ecx

In words: *copy the number in ecx into eax.*

The name `mov` comes from *move*, and that name is a small lie. If you move a chair from one room to another, the first room has no chair any more. But after a `mov`, both boxes hold the number. It is a copy, like a photo of a page.

![Figure](img/WEEK016-FIG01.svg)

*After the copy, both boxes hold 30.*

> **Stop and predict**
>
> Fill in the table first. Then say what the exit code will be.
>
> **`WEEK016/copy.asm`**
>
> ```nasm
>   mov       ecx, 30                                             ; put 30 into ecx
>   mov       eax, ecx                                            ; copy ecx into eax
>   mov       ecx, 99                                             ; put 99 into ecx
>   ret                                                           ; return to Windows
> ```
>
> | **After this line** | **eax** | **ecx** |
> | ------------------- | ------- | ------- |
> | `mov ecx, 30`       | ?       |         |
> | `mov eax, ecx`      |         |         |
> | `mov ecx, 99`       |         |         |

The exit code is 30. Many people say 99, so don’t worry if you did too. They think that `eax` and `ecx` are now tied together. They are not. The copy was made in the second line, and at that moment `ecx` held 30. What happens to `ecx` afterwards has nothing to do with `eax`.

| **After this line** | **eax** | **ecx** |
| ------------------- | ------- | ------- |
| `mov ecx, 30`       | ?       | 30      |
| `mov eax, ecx`      | 30      | 30      |
| `mov ecx, 99`       | 30      | 99      |

---

## Part 3: Watch the processor work

Until now you had to believe me. You don’t have to! There is a program that stops your program after every single instruction and shows you what is in the boxes. Such a program is a debugger. Ours has the name `gdb`.

You installed it in chapter 1, and you have used it in every chapter since then. Now you will understand what it shows.

From now on, **every new instruction in this book gets a small program of its own**. It has only a few lines, and you go through it step by step. These programs lie in the folder `steps` of each lesson. The first one is `WEEK016/steps/mov.asm`. Go into this folder, build it as always, and start it with `gdb` in front of its name:

```powershell
PS> nasm -f win64 mov.asm
PS> gcc mov.obj -o mov.exe
PS> gdb -q mov.exe
```

Now `gdb` waits for your commands. Five are enough for today:

| **You type**                   | **What it does**                                             |
| ------------------------------ | ------------------------------------------------------------ |
| `set disassembly-flavor intel` | Shows instructions the way we write them.                    |
| `break *main`                  | Stop at the beginning of `main`. The star means: exactly at this address. |
| `run`                          | Start the program. It stops at once, and nothing of `main` has run yet. |
| `info registers eax ecx`       | Show these two registers, once in hex and once in decimal.   |
| `stepi`                        | Run **one** instruction, and stop again.                     |

To leave, type `quit` and then `y`.

The first three commands are the same every time. So there is a helper that builds a small program, starts `gdb` and gives these three commands for you. Type the number of the chapter and the name of the instruction:

```powershell
PS> .\step.ps1 16 mov
```

### How to read the next pages

For each instruction you find the same parts: what it does, the small program, a table with every step, and what `gdb` says at the most important one.

- The first row of the table is the moment when `main` begins. Each row below it shows the boxes **after** one instruction.
- **Red** is what has just changed.
- A **question mark** means that nobody can know this number. Something is in the box, but it is left over from older code. On your computer you will see other numbers there.
- An address such as `0x7ff6...` or `0x5555...` is different on every computer, and often every time.

> **Try it**
>
> Cover the table with a sheet of paper. Read one instruction, say what will change, and then move the paper down by one row. Do the same in `gdb` with `stepi`. If you were right three times, you know the instruction.

### `mov`: *move, but it copies*

Copies the second operand into the first one. The first number is gone, the second one stays.

**`WEEK016/steps/mov.asm`**

```nasm
  mov       eax, 7                                              ; put a number into eax
  mov       ecx, eax                                            ; copy it into ecx
  mov       eax, 3                                              ; replace the number in eax
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**       | **What it does**                                             |
| -------- | -------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:` | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov eax, 7`   | It puts the number 7 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `mov ecx, eax` | It copies the number in `eax` into `ecx`. `eax` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 32       | `mov eax, 3`   | It puts the number 3 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 33       | `ret`          | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 16 mov
```

| **Step** | **Instruction** | **`eax`** | **`ecx`** |
| -------- | --------------- | --------- | --------- |
|          | at `main`       | `?`       | `?`       |
| 1        | `mov eax, 7`    | `7`       | `?`       |
| 2        | `mov ecx, eax`  | `7`       | `7`       |
| 3        | `mov eax, 3`    | `3`       | `7`       |

Step 2 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff6fa021455 <main+5>:  mov    ecx,eax
(gdb) info registers eax ecx
eax            0x7                 7
ecx            0x1                 1
(gdb) stepi

(gdb) info registers eax ecx
eax            0x7                 7
ecx            0x7                 7
```

**Look:** Step 2 changes only `ecx`. The 7 is now in both boxes. Step 3 replaces the 7 in `eax`, and `ecx` does not notice.

**In a game:** Every number moves with it: a position from memory into a register, a new health back into memory.

---

## Part 4: A small puzzle: swap two boxes

`eax` holds 10 and `ecx` holds 20. You want to swap them. How would you do it?

The first idea is usually this one:

```nasm
  mov       eax, ecx
  mov       ecx, eax
```

Trace it. After the first line `eax` holds 20, and so does `ecx`. Where is the 10? It is gone. The second line only copies 20 back to where it came from.

Imagine two glasses, one with milk and one with juice. You can’t swap them by pouring one into the other. You need a third glass. Our third glass is `edx`:

**`WEEK016/swap.asm`**

```nasm
  mov       eax, 10                                             ; put 10 into eax
  mov       ecx, 20                                             ; put 20 into ecx
  mov       edx, eax                                            ; keep a copy of eax in edx
  mov       eax, ecx                                            ; copy ecx into eax
  mov       ecx, edx                                            ; copy the kept number into ecx
  ret                                                           ; return to Windows
```

| **After this line** | **eax** | **ecx** | **edx** |
| ------------------- | ------- | ------- | ------- |
| `mov eax, 10`       | 10      | ?       | ?       |
| `mov ecx, 20`       | 10      | 20      | ?       |
| `mov edx, eax`      | 10      | 20      | 10      |
| `mov eax, ecx`      | 20      | 20      | 10      |
| `mov ecx, edx`      | 20      | 10      | 10      |

The green line saves the 10 before it is overwritten. Remember this trick. You will use it for as long as you write programs.

The exit code is 20, because Windows only gets `eax`. In chapter 18 you will look into all boxes while the program runs.

### `ret`: *return*

Ends a function and goes back to the place that called it. It has no operand. What the function found out is in `eax`.

**`WEEK016/steps/ret.asm`**

```nasm
  mov       eax, 7                                              ; load the result
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**       | **What it does**                                             |
| -------- | -------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:` | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov eax, 7`   | It puts the number 7 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `ret`          | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 16 ret
```

| **Step** | **Instruction** | **`eax`** | **`rip`** |
| -------- | --------------- | --------- | --------- |
|          | at `main`       | `?`       | `main`    |
| 1        | `mov eax, 7`    | `7`       | `main+5`  |

Step 1 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff74c7c1450 <main>:  mov    eax,0x7
(gdb) info registers eax rip
eax            0x4c7c7170          1283223920
rip            0x7ff74c7c1450      0x7ff74c7c1450 <main>
(gdb) stepi

(gdb) info registers eax rip
eax            0x7                 7
rip            0x7ff74c7c1455      0x7ff74c7c1455 <main+5>
```

**Look:** `main+5` means 5 bytes behind the beginning of `main`. The `mov` is 5 bytes long, so there stands the `ret`. If you type `stepi` once more, `rip` leaves your program. You are in the code that called `main`. In chapter 25 you will see how `ret` finds the way.

**In a game:** Every function of a game ends with it.

---

## Part 5: The code of this lesson

The folder `WEEK016` has all programs of this chapter: `first`, `twice`, `copy`, `swap` and the ones from the exercises below. The files `fixed`, `chain` and `round` are solutions. Look at them only after you have tried.

---

## Part 6: When it goes wrong

It will go wrong. That is normal, and it happens to people who have done this for thirty years. A good programmer is not a person who makes no mistakes. It is a person who reads the message.

A message of NASM has three parts:

![Figure](img/WEEK016-FIG02.svg)

Go to that line first. These are the mistakes that almost everybody makes at the beginning. Every message is real:

| **You wrote**    | **The message**                                              | **What it means**                                            |
| ---------------- | ------------------------------------------------------------ | ------------------------------------------------------------ |
| `mvo eax, 42`    | `instruction expected, found 'mvo eax'`                      | NASM does not know the word `mvo`. It is a spelling mistake. |
| `mov 42, eax`    | `invalid combination of opcode and operands`                 | You can’t put something into the number 42. The box must come first. |
| `mov eax 42`     | `comma, colon, decorator or end of line expected after operand` | The comma is missing.                                        |
| wrong file name  | `unable to open input file 'frist.asm'`                      | There is no such file in this folder. Check the name and the folder. |
| no `global main` | `undefined reference to 'WinMain'`                           | This comes from the linker. It could not find your `main`, and then it looked for another name. |

> **Watch out**
>
> The worst mistake gives no message at all. If you forget `ret`, the processor does not stop at the end of your code. It runs on into whatever bytes come next. The program may crash, or it may look fine and give a wrong number. When something is very strange, check first if `ret` is there.

See every line of the programs of this chapter at work in [WEEK016a.md](WEEK016a.md).

---

## Part 7: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Put the lines in order

This program should end with 7 in `eax`. The number 7 may pass through `ecx` first. Write the numbers 1 to 3 in front of the lines.

|                  |                |
| ---------------- | -------------- |
| \_\_\_\_\_\_\_\_ | `ret`          |
| \_\_\_\_\_\_\_\_ | `mov eax, ecx` |
| \_\_\_\_\_\_\_\_ | `mov ecx, 7`   |

### 2. Fill the gaps

The number 77 should travel from `edx` to `ecx` and then to `eax`. Fill in what is missing, and then build the program as `chain.asm`.

![Figure](img/WEEK016-FIG03.svg)

### 3. Be the repair shop

The file `broken.asm` should give 12 to Windows. It has **three** mistakes:

**`WEEK016/broken.asm`**

```nasm
  mvo       ecx, 12                                             ; put 12 into ecx
  mov       eax ecx                                             ; copy ecx into eax
```

NASM says this:

```powershell
PS> nasm -f win64 broken.asm
broken.asm:30: error: instruction expected, found `mvo ecx'
broken.asm:31: error: comma, colon, decorator or end of line expected after operand
broken.asm:31: error: invalid combination of opcode and operands
```

Those are three messages, but only two of the three mistakes. One mistake can cause several messages. So repair the first one, build again, and look at what is left. NASM can’t find the third mistake for you. You know which one it is.

### 4. Build one alone

Write a program with the name `round.asm`. It begins with these three lines:

```nasm
  mov       eax, 1
  mov       ecx, 2
  mov       edx, 3
```

Now let the numbers walk in a circle. `eax` should get the number of `ecx`, `ecx` should get the number of `edx`, and `edx` should get the number that was in `eax`. You may use one more box. It is called `r8d`.

Trace it on paper before you build it. Windows will only show you `eax`.

### 5. Trace it

Leave a field empty if you don’t know what is in the register.

|     | **After this line** | **`eax`** | **`ecx`** | **`edx`** |
| --- | ------------------- | --------- | --------- | --------- |
| 1   | `mov eax, 1`        |           |           |           |
| 2   | `mov ecx, eax`      |           |           |           |
| 3   | `mov eax, 9`        |           |           |           |
| 4   | `mov edx, eax`      |           |           |           |
| 5   | `mov eax, ecx`      |           |           |           |

### 6. Clean up

This program gives 6 to Windows. But most of its lines do nothing that anybody notices at the end. Cross out every line that is not needed. How short can the program get?

**`WEEK016/long.asm`**

```nasm
  mov       ecx, 5                                              ; load a number
  mov       edx, 6                                              ; load a number
  mov       eax, ecx                                            ; copy a number
  mov       ecx, 9                                              ; load a number
  mov       eax, edx                                            ; copy a number
  mov       edx, 1                                              ; load a number
  ret                                                           ; return to Windows
```

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 8: Review

The last four questions go back to older chapters. If one is hard, that is the right moment to look it up.

1. What is a register? Say it in one sentence.
2. In `mov ecx, 5`, which operand receives the number?
3. `eax` holds 8 and `ecx` holds 3. What is in both after `mov ecx, eax`?
4. Why can the processor not run the file `first.asm` directly?
5. You changed your program, but the exit code is still the old one. What did you probably forget?
6. *Chapter 3:* Which number is `101010` in binary?
7. *Chapter 4:* Write the number 26 in hex.
8. *Chapter 8:* What is an address?
9. *Chapter 1:* What does the linker do?

---

## Part 9: The Programs of This Week

All programs of this chapter lie in the folder `WEEK016`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK016
```

| Program | What it does |
| --- | --- |
| [birthday.asm](birthday.asm) | Gives the year of a birthday to Windows. *(solution of an exercise)* |
| [broken.asm](broken.asm) | A program with three mistakes. Can you find them? |
| [chain.asm](chain.asm) | Sends the number 77 through three boxes. *(solution of an exercise)* |
| [copy.asm](copy.asm) | Copies a number from one box to another. |
| [first.asm](first.asm) | My first program. It gives the number 42 to Windows and stops. |
| [fixed.asm](fixed.asm) | The broken program without its three mistakes. *(solution of an exercise)* |
| [long.asm](long.asm) | Exercise: which lines of this program are not needed? *(solution of an exercise)* |
| [round.asm](round.asm) | Lets three numbers walk in a circle. *(solution of an exercise)* |
| [swap.asm](swap.asm) | Swaps the numbers of two boxes with the help of a third box. |
| [trace.asm](trace.asm) | Exercise: trace this program on paper. *(solution of an exercise)* |
| [twice.asm](twice.asm) | Puts two numbers into the same box. |

Build a program and run it like this:

```powershell
PS> nasm -f win64 birthday.asm
PS> gcc birthday.obj -o birthday.exe
PS> .\birthday.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK016a.md](WEEK016a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [12-first-program.pdf](../textbook/steps/12-first-program.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. A register holds only one number, and a new one replaces it.
2. `mov` makes a copy, the source keeps its number.
3. `stepi` runs exactly one instruction.
4. Read the first error message first.
5. Swapping two registers needs a third place.

---

## Glossary

|               |                                                              |
| ------------- | ------------------------------------------------------------ |
| **register**  | A small box inside the processor that holds one number.      |
| **operand**   | A part behind an instruction. It says what the instruction works with. |
| **comment**   | Text behind a semicolon. It is for people, and NASM skips it. |
| **directive** | A note for NASM, and not an instruction for the processor.   |
| **label**     | A name for a place in the code.                              |
| **exit code** | The number that a program gives to Windows when it ends.     |
| **debugger**  | A program that stops another one and shows what is inside.   |
| **tracing**   | Going through a program line by line and writing down every box. |

You can now put numbers into boxes and copy them. In the next chapter you will find out how large these boxes really are, and how one box can have several names.

---

## Additional Resources

- [Slides of this week](WEEK016-SLIDES.pdf)
- [Every step in GDB](WEEK016a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/12-first-program.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 15](../WEEK015/WEEK015.md) | [All weeks](../README.md#syllabus) | [Week 17](../WEEK017/WEEK017.md)
