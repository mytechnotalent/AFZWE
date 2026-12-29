# Week 23: Debugging with GDB: Breakpoints, Registers, Memory and Crashes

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

- Start a program in the debugger
- Run it one instruction at a time
- Look at registers, flags, memory and the stack
- Find the place where a program crashed

This week belongs to **Chapter 18: Looking inside with the debugger** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf).

## Review from Week 22

Last week was about *Flags: Who Changes Them and How to Read Them*. You should be able to explain these sentences in your own words:

- A subtraction sets CF if it had to borrow
- `mov` and `lea` never change a flag
- `inc` and `dec` `leave` CF alone
- Read a flag before the next instruction changes it

---

Since chapter 12 you have used `gdb` to watch single instructions. But a debugger can do much more. What do you do if a program gives a wrong number and you don’t know why? Then you hunt. In this chapter you learn how the debugger works, which commands you need, and how to find a mistake that you don’t see.

A mistake in a program is called a bug. The word is older than computers. But in 1947 people really found a moth between the contacts of a computer in the USA. They glued it into their notebook, and the page still exists.

---

## Part 1: How is that possible?

A debugger is a program that runs another one. It can stop it at any place. How does it do that? With an idea that is wonderfully simple.

It writes a single byte into your code: `CC`. This is the instruction `int3`. When the processor comes to it, it jumps into the kernel, just as with a page fault. The kernel sees that a debugger is watching, freezes your program and wakes up the debugger. The debugger then puts the old byte back, so that you never notice.

Such a place is called a breakpoint. To run only one instruction, there is a bit in `rflags`, the trap flag. If it is 1, the processor stops by itself after the next instruction. All registers of your frozen program lie in the memory of the kernel, as in a context switch, and the debugger asks for them.

So a debugger does nothing that you could not understand. It uses the machine that you built in Part 1.

---

## Part 2: The debugger gdb

You know the first commands. Here they are again, together with the others. These ten are enough for a long time:

| **Command**      | **short** | **What it does**                                             |
| ---------------- | --------- | ------------------------------------------------------------ |
| `break main`     | `b main`  | stop when `main` is reached                                  |
| `run`            | `r`       | start the program                                            |
| `stepi`          | `si`      | run one instruction. At a `call` it goes into the function   |
| `nexti`          | `ni`      | run one instruction. At a `call` it runs the whole function  |
| `continue`       | `c`       | run on until the next breakpoint                             |
| `info registers` | `i r`     | show the registers. You can add names, such as `i r eax ecx` |
| `x/8i $rip`      |           | show the next 8 instructions                                 |
| `x/4xb ADDRESS`  |           | show 4 bytes of memory in hex                                |
| `backtrace`      | `bt`      | show which functions were called                             |
| `quit`           | `q`       | leave                                                        |

If you press Enter without a command, `gdb` repeats the last one. So you type `si` once and then only press Enter.

`x` stands for *examine*. After the slash you say how many, in which form (`x` hex, `d` decimal, `i` instructions) and how large (`b` 1 byte, `h` 2 bytes, `w` 4 bytes, `g` 8 bytes).

> **Watch out**
>
> `gdb` was made at a time when a word had 32 bits on its computers. So `w` means **four** bytes there. In assembler a word has two. You have to live with both.

---

## Part 3: The program

**`WEEK023/boxes.asm`**

```nasm
  mov       eax, 40                                             ; put 40 into eax
  mov       ecx, 2                                              ; put 2 into ecx
  add       eax, ecx                                            ; add both
  push      rax                                                 ; put the result on the stack
  add       [Number], eax                                       ; add it to the number in memory
  xor       eax, eax                                            ; clear eax
  pop       rax                                                 ; get the result back
  ret                                                           ; return to Windows
```

> **Not explained yet**
>
> - `push`: puts a number on the stack (chapter 24)
> - `xor`: turns bits around, or makes a register 0 (chapter 21)
> - `pop`: takes a number from the stack (chapter 24)

> **Stop and predict**
>
> Trace it on paper first. What is in `eax` and `ecx` after each line? What does the number in memory become? What is the exit code?

---

## Part 4: A real session

Build the program as always, and then start it with the debugger. The first command makes `gdb` show instructions the way we write them. Without it you see another style, in which the operands are swapped.

```powershell
PS> nasm -f win64 boxes.asm
PS> gcc boxes.obj -o boxes.exe
PS> gdb -q boxes.exe
(gdb) set disassembly-flavor intel
(gdb) break main
(gdb) run
Breakpoint 1, 0x00007ff712921450 in main ()
```

The program is frozen now. The first instruction of `main` has **not** run yet. Look at what comes next:

```powershell
(gdb) x/8i $rip
=> 0x7ff712921450 <main>:     mov    eax,0x28
   0x7ff712921455 <main+5>:   mov    ecx,0x2
   0x7ff71292145a <main+10>:  add    eax,ecx
   0x7ff71292145c <main+12>:  push   rax
   0x7ff71292145d <main+13>:  add    DWORD PTR [rip+0x1b9d],eax
   0x7ff712921463 <main+19>:  xor    eax,eax
   0x7ff712921465 <main+21>:  pop    rax
   0x7ff712921466 <main+22>:  ret
```

You know everything in this picture:

- The arrow `=>` is where `rip` points.
- `<main+5>` says that this instruction begins 5 bytes after `main`. The first one had five bytes.
- `0x28` is 40.
- `[Number]` has become `[rip+...]`. That is the distance from chapter 14. Calculate it: the next instruction lies at `0x7ff712921463`. Add `0x1b9d`, and you get the address of the number, `0x7ff712923000`.

Your own addresses may be different. Now run three instructions and look at the registers:

```powershell
(gdb) stepi
(gdb) stepi
(gdb) stepi
(gdb) info registers rax rcx rip
rax            0x2a                42
rcx            0x2                 2
rip            0x7ff71292145c      0x7ff71292145c <main+12>
```

`rax` holds 42, once in hex and once in decimal. `rip` points at the `push`, which has not run yet.

### The stack at work

```powershell
(gdb) print/x $rsp
$1 = 0x5ffe88
(gdb) stepi
(gdb) print/x $rsp
$2 = 0x5ffe80
(gdb) x/1dg $rsp
0x5ffe80:	42
```

`rsp` became 8 smaller, and at its new place lies 42. That is exactly what you read in chapter 11. But now you have seen it with your own eyes, in the memory of a program that runs.

### Memory

```powershell
(gdb) x/1dw &Number
1000
(gdb) stepi
(gdb) x/1dw &Number
1042
(gdb) x/4xb &Number
0x12	0x04	0x00	0x00
```

The `add` changed the number in memory from 1,000 to 1,042. In hex that is `0x412`, and the last command shows its bytes with the lowest one first. (The addresses at the front of each line are left out here.)

### Flags

```powershell
(gdb) stepi
(gdb) info registers eflags
eflags         0x246               [ PF ZF IF ]
(gdb) continue
[Inferior 1 (process 26548) exited with code 052]
```

The `xor eax, eax` gave 0, so ZF is on. `gdb` only names the flags that are 1. IF belongs to the kernel: it allows interrupts.

The last line says 052, but we expected 42! This number is written in **octal**, the system with eight digits. The 0 in front tells you so. 5 × 8 + 2 = 42. Octal is very old, and you will rarely meet it.

---

## Part 5: When a program crashes

The debugger is at its best when something goes wrong. The program `crash.asm` of chapter 20 divides by zero. Start it in `gdb` and just type `run`:

```powershell
(gdb) run
Thread 1 received signal SIGFPE, Arithmetic exception.
0x00007ff6c7061459 in main ()
(gdb) x/i $rip
=> 0x7ff6c7061459 <main+9>:	div    ecx
(gdb) info registers eax ecx edx
eax            0xa                 10
ecx            0x0                 0
edx            0x0                 0
```

It stopped at the exact instruction, with all registers as they were. `ecx` is 0. You found the reason with three commands.

If an address was wrong, the message is `SIGSEGV, Segmentation fault`. Then look at which register stands in the square brackets, and what it holds. In most cases it is 0 or a number that makes no sense as an address.

---

## Part 6: How to look for a bug

Many people look for a bug by changing something and hoping. That sometimes takes days. This way is better:

1. **Repeat it.** Find out what you must do, so that it goes wrong every time.
2. **Say what you expect.** “After this line `ebx` must be 350.”
3. **Look.** Stop there and compare.
4. **Cut it in half.** If all is right in the middle of the program, the bug is in the second half. If not, it is in the first. With each step half of the code is out. For 1,000 lines you need about ten steps.
5. **Understand it** before you repair it. If you don’t know why your change helps, it probably doesn’t.

---

## Part 7: The code of this lesson

**`WEEK023/boxes.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Number:
  dd        1000                                                ; a number in memory

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Moves some numbers.
;
; @details Nothing appears on the screen. The debugger shows everything.
;
; @param   None
; @retval  eax  the result
;
main:
.main_Start:
  mov       eax, 40                                             ; put 40 into eax
  mov       ecx, 2                                              ; put 2 into ecx
  add       eax, ecx                                            ; add both
  push      rax                                                 ; put the result on the stack
  add       [Number], eax                                       ; add it to the number in memory
  xor       eax, eax                                            ; clear eax
  pop       rax                                                 ; get the result back
  ret                                                           ; return to Windows
```

> **Not explained yet**
>
> - `push`: puts a number on the stack (chapter 24)
> - `xor`: turns bits around, or makes a register 0 (chapter 21)
> - `pop`: takes a number from the stack (chapter 24)

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

> **Try it**
>
> 1. Go through `boxes` with `stepi`, and compare each line with your table on paper.
> 2. Look into `first` from chapter 12. What does `x/6xb main` show?
> 3. You can change registers, too. Stop before the `add`, type `set $eax = 100`, and run on. What is the exit code? Remember that it is shown in octal.

---

## Part 8: Common mistakes

- **“The instruction at the arrow has run.”** It is the next one.
- **Wrong style.** If you see `%eax` and `$0x28`, you have forgotten `set disassembly-flavor intel`.
- **Using `stepi` at `call printf`.** You will get lost in thousands of foreign instructions. Use `nexti`.

See every line of the programs of this chapter at work in [WEEK023a.md](WEEK023a.md).

---

## Part 9: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Which command?

| **You want to**                                  | **Command** |
| ------------------------------------------------ | ----------- |
| run one instruction and go into a function       |             |
| run one instruction and stay out of the function |             |
| see the next five instructions                   |             |
| see four bytes at the address in `rsp`           |             |
| run on until the next breakpoint                 |             |

### 2. Read the answers of gdb

1. `x/4xb` shows `0x10 0x27 0x00 0x00`. Which number is the dword at this place?
2. `info registers eflags` shows `[ CF SF IF ]` after a `cmp` of `eax` and `ecx`. Which of the two was smaller, seen without a sign?
3. Three programs `exited with code` 07, 0144 and 0377. What are these numbers in decimal?

### 3. Hunt the bug

This program should add 10, 20 and 30. It gives 30. You probably see the mistake at once. Hunt it with the debugger anyway, because one day a program will have a thousand lines. Write down what you expect in `eax`, `ecx` and `edx`, go on with `stepi`, and find the first line where something else happens.

**`WEEK023/hunt.asm`**

```nasm
  mov       ecx, 10                                             ; load the first number
  mov       edx, 20                                             ; load the second number
  mov       r8d, 30                                             ; load the third number
  mov       eax, ecx                                            ; begin with the first number
  add       eax, edx                                            ; add the second number
  add       edx, r8d                                            ; add the third number
  ret                                                           ; return to Windows
```

### 4. Why does it crash?

Build `nowhere.asm`, start it in `gdb` and type `run`.

**`WEEK023/nowhere.asm`**

```nasm
  xor       ecx, ecx                                            ; clear ecx
  mov       eax, [rcx]                                          ; read the number
  ret                                                           ; return to Windows
```

> **Not explained yet**
>
> - `xor`: turns bits around, or makes a register 0 (chapter 21)

1. What is the message?
2. At which instruction did it stop?
3. What is in `rcx`, and what should be there?

### 5. Repair it while it runs

Start the same program again, but this time with a breakpoint at `main`. Do one `stepi`. Now `rcx` is 0. Give it the right address yourself:

```powershell
(gdb) set $rcx = &Number
(gdb) continue
```

The program ends without a crash. Which exit code do you see, and which decimal number is it? Then repair the file.

### 6. For the game

Every message of a game goes through a function. Catch one before it appears! Take `score` from chapter 15 and set a breakpoint at `main` and, after `run`, one at `printf`. Type `continue`. Now the program stands at the beginning of `printf`. The address of the text is in `rcx`, and the points are in `edx`:

```powershell
(gdb) x/s $rcx
(gdb) info registers edx
```

The `s` stands for *string*, a row of letters. Which number of points do you see at the first stop, and which one after another `continue`?

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 10: Review

1. What does a breakpoint do in the code?
2. What is the difference between `stepi` and `nexti`?
3. Which command shows 8 bytes of memory at `rsp` in hex?
4. `gdb` says *exited with code 012*. What is this number in decimal?
5. Why does it help to cut the program in half?
6. *Chapter 14:* Why does the debugger show `[rip+...]` and not the name of the number?
7. *Chapter 17:* Which flags are on after `xor eax, eax`?
8. *Chapter 11:* What does `push` do with `rsp`?

---

## Part 11: The Programs of This Week

All programs of this chapter lie in the folder `WEEK023`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK023
```

| Program | What it does |
| --- | --- |
| [boxes.asm](boxes.asm) | A short program to look into with the debugger. |
| [found.asm](found.asm) | Solution: the repaired program. *(solution of an exercise)* |
| [hunt.asm](hunt.asm) | Exercise: this program has a mistake. Find it. *(solution of an exercise)* |
| [nowhere.asm](nowhere.asm) | Exercise: this program crashes. Why? *(solution of an exercise)* |

Build a program and run it like this:

```powershell
PS> nasm -f win64 boxes.asm
PS> gcc boxes.obj -o boxes.exe
PS> .\boxes.exe
```

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK023a.md](WEEK023a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [18-debugger.pdf](../textbook/steps/18-debugger.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. break stops a program at a place.
2. `stepi` runs one instruction, `nexti` runs a whole `call`.
3. `info registers` shows every register.
4. x shows memory at an address.
5. After a crash, `rip` points to the guilty instruction.

---

## Glossary

|                |                                               |
| -------------- | --------------------------------------------- |
| **bug**        | A mistake in a program.                       |
| **breakpoint** | A place where the debugger stops the program. |
| **to step**    | To run one instruction and stop again.        |
| **octal**      | The way of writing numbers with eight digits. |

---

## Additional Resources

- [Slides of this week](WEEK023-SLIDES.pdf)
- [Every step in GDB](WEEK023a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/18-debugger.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 22](../WEEK022/WEEK022.md) | [All weeks](../README.md#syllabus) | [Week 24](../WEEK024/WEEK024.md)
