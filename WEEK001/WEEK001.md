# Week 1: Your Workshop: Installing NASM, GCC and an Editor and Running Your First Program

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

- Install an assembler, a linker and an editor
- Use the terminal
- Turn a text file into a program and run it
- Say what each tool does with your file

This week belongs to **Chapter 1: Your workshop** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf).

---

This book teaches you the language of the processor itself. At the end you will have written a 3D game in it, and you will know what every part of your computer does while the game runs. Nothing will be hidden from you.

You don’t need to know anything about programming. You need a computer with Windows, some patience, and the habit of trying things out.

---

## Part 1: How this book works

Every chapter has the same parts. After a few chapters you will know your way around without thinking about it.

|                             |                                                              |
| --------------------------- | ------------------------------------------------------------ |
| **Stop and predict**        | Say what will happen *before* you run the code. This is the best way to learn, even when you are wrong. |
| **Try it**                  | A small job for you at the computer.                         |
| **Watch out**               | A mistake that many people make.                             |
| **Look deeper**             | More detail for the curious.                                 |
| **The code of this lesson** | A real program for every chapter, in its own folder.         |
| **Your turn**               | Exercises, from easy to hard. The last one often belongs to a game. |
| **Review**                  | Questions. Some of them go back to older chapters, because you remember what you use again. |

The answers are at the end of the book.

In the first eleven chapters you build a computer in your head, from a single switch up to a program in memory. The programs in these chapters show each idea at work. You will not understand every line of them yet, and you don’t have to. Run them, look at what they do, and come back later. After chapter 25 you will be able to read all of them.

---

## Part 2: What a program is

A processor understands only numbers. A program is a long row of numbers in a file, and each group of numbers is an order for the processor.

People can’t read that well. So we write short words instead, for example `mov` or `add`. This language is called assembler language, or just assembler. Each line stands for one order.

Three programs help us:

| **Tool** | **What it does**                                             |
| -------- | ------------------------------------------------------------ |
| Editor   | You write your text with it. The text is called source code. |
| NASM     | It is the assembler. It reads your source code and writes the numbers for the processor. |
| Linker   | It puts the numbers of NASM together with other parts and makes a file that Windows can start. |

![Figure](img/WEEK001-FIG01.svg)

*The way of your text to a program.*

The file in the middle is called an object file. It has the numbers already, but some addresses are still open. The linker fills them in. In chapter 46 you will look into all three files, byte by byte.

---

## Part 3: Install the tools

Ask the owner of the computer first, if it isn’t yours. You need about 1 GB of space.

### 1. NASM

1. Go to `https://www.nasm.us` and open the page of the newest stable version. This book was tested with version 3.02.
2. Open the folder `win64` and download the installer.
3. Start it. Write down the folder that it shows, because you need it in step 3.

### 2. The linker

The linker belongs to a package called GCC. We get it from MSYS2.

1. Go to `https://www.msys2.org`, download the installer and start it. Keep the folder `C:\msys64`.
2. At the end a window with the name UCRT64 opens. Type this line and press Enter:

```powershell
pacman -S mingw-w64-ucrt-x86_64-gcc mingw-w64-ucrt-x86_64-gdb
```

3. When it asks, press Enter again. Then close the window.

GCC can translate a language called C. We don’t use that. We only use its linker and a few ready-made functions, such as one that writes text on the screen. The second package is `gdb`, a debugger. It shows you what happens inside a program, and you will use it in every chapter.

### 3. Tell Windows where the tools are

When you type `nasm`, Windows looks for a program with this name. It does not search the whole disk. It only looks into the folders of a list, and this list is called PATH.

1. Press the Windows key, type `environment` and choose *Edit environment variables for your account*.
2. Choose the line *Path* and press *Edit*.
3. Press *New* and type `C:\msys64\ucrt64\bin`.
4. Press *New* again and type the folder of NASM from step 1.
5. Close all three windows with *OK*.

### 4. An editor

Any editor for plain text works. This book uses Visual Studio Code, from `https://code.visualstudio.com`. Install the extension *x86 assembly syntax* in it, so that instructions get colors.

Do not use Word. It stores much more than your letters, and NASM can’t read that.

### 5. Show the endings of files

Windows hides the last part of a file name. You need to see it, or you will wonder one day why `first.asm` is really called `first.asm.txt`. Open any folder, choose *View*, *Show* and *File name extensions*.

> **Watch out**
>
> Some computers with Windows 11 have a guard called *Smart App Control*. It blocks programs that nobody knows yet. A program that you made one minute ago is exactly that, so it may be blocked.
>
> You find the guard in Windows Security, under *App & browser control*. There is no way to allow a single program. You can only turn the guard off for the whole computer, and then it no longer protects you from bad programs either. On older versions of Windows 11 you could not turn it on again without installing Windows anew.
>
> So don’t do this alone on a computer of your family or school. Talk to the owner first. If the guard must stay on, use another computer for this book.

---

## Part 4: The terminal

A terminal is a window in which you talk to the computer with words. It looks old, but it is fast and exact. Press the Windows key, type `terminal` and press Enter. A window with PowerShell opens.

The terminal always stands in one folder, and your commands work there. These five commands are enough for this book:

| **Command**  | **What it does**                         |
| ------------ | ---------------------------------------- |
| `pwd`        | Shows the folder in which you stand.     |
| `ls`         | Shows the files in it.                   |
| `cd code`    | Goes into the folder `code`.             |
| `cd ..`      | Goes back to the folder above.           |
| `mkdir code` | Makes a new folder with the name `code`. |

In this book a line that you type begins with `PS>`. Don’t type the `PS>` itself. Lines without it are the answer of the computer.

Now ask all three tools for their version:

```powershell
PS> nasm -v
NASM version 3.02 compiled on Jun 28 2026
PS> gcc --version
gcc.exe (Rev8, Built by MSYS2 project) 15.2.0
PS> gdb --version
GNU gdb (GDB) 16.3
```

Your numbers may be a little different, and that is fine.

> **Watch out**
>
> If you read that `nasm` *is not recognized*, Windows did not find it. Look at step 3 again. A terminal that was open before your change does not know the new list, so close it and open a new one.

---

## Part 5: The code of this lesson

The folder `AFZWE` belongs to this course. It has one folder for every week. Download it once: on the [start page](https://github.com/mytechnotalent/AFZWE) press *Code* and then *Download ZIP*. Unpack it, and give the folder the name `C:\AFZWE`, so that `C:\AFZWE\WEEK001` is the folder of this week. The first program lies in `WEEK001` and has the name `works.asm`. Open it in your editor. This is its source code, the text that a person has written:

**`WEEK001/works.asm`**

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
  db        "The tools work.", 10, 0                            ; the words, a new line, the end

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Writes one line on the screen.
;
; @details You will understand every line of it soon.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
.main_Show:
  lea       rcx, [Text]                                         ; load address of the words
  call      printf                                              ; show them
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

> **Not explained yet**
>
> - `sub`: subtracts (chapter 15)
> - `lea`: calculates an address (chapter 19)
> - `call`: goes to a function (chapter 25)
> - `xor`: turns bits around, or makes a register 0 (chapter 21)
> - `add`: adds (chapter 15)
> - `ret`: goes back from a function (chapter 12)

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

You can see that it has three columns: on the left the orders, next to them what they work with, and on the right an explanation for people. This book keeps every program in these columns. After some weeks your eye will find each thing without searching.

You are not supposed to understand it yet. But nothing in this book is a secret, so here is what each line does:

Every line in words:

| **Line** | **Code**                      | **What it does**                                             |
| -------- | ----------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                 | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`               | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`                 | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 22       | `section .data`               | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 23       | `Text:`                       | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 24       | `db "The tools work.", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 30       | `section .text`               | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 40       | `main:`                       | The function `main` begins here. What it does: Writes one line on the screen. |
| 41       | `.main_Push_Registers:`       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 42       | `sub rsp, 40`                 | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 43       | `.main_Show:`                 | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Show`. |
| 44       | `lea rcx, [Text]`             | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 45       | `call printf`                 | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 46       | `.main_Pop_Registers:`        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 47       | `xor eax, eax`                | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 48       | `add rsp, 40`                 | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 49       | `ret`                         | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

---

## Part 6: Your first run

Now turn this text into a program. Open the terminal and go to the folder of the first lesson:

```powershell
PS> cd C:\AFZWE\WEEK001
PS> ls
```

You see the file `works.asm`. Turn it into a program with three lines:

```powershell
PS> nasm -f win64 works.asm
PS> gcc works.obj -o works.exe
PS> .\works.exe
The tools work.
```

If you see this sentence, your workshop is complete. A text file became a program, and the processor ran it.

| **Part of the command** | **What it means**                                            |
| ----------------------- | ------------------------------------------------------------ |
| `-f win64`              | Make numbers in the form that 64-bit Windows needs. The `f` stands for *format*. |
| `-o works`              | The name of the file that is made. The `o` stands for *output*. |
| `.\`                    | Look in this folder. Without it, the terminal only searches the folders of PATH. |

> **Try it**
>
> Open `works.asm` in your editor. Find the words `The tools work.` and write your own sentence between the quotation marks. Save the file, and give the three commands again.

---

## Part 7: Look inside: your first session with gdb

A debugger is a program that runs another program, stops it, and lets you look inside. Ours has the name `gdb`. It has no window and no buttons. You type a line, press Enter, and it answers. Do every step of this section on your computer.

### Go to the folder and build the program

You need a finished program first. Open the terminal and type these lines, one at a time:

```powershell
PS> cd C:\AFZWE\WEEK001
PS> nasm -f win64 works.asm
PS> gcc works.obj -o works.exe
```

### Start gdb with your program

```powershell
PS> gdb -q .\works.exe
Reading symbols from .\works.exe...
(gdb) 
```

| **Part**      | **What it means**                                            |
| ------------- | ------------------------------------------------------------ |
| `gdb`         | Start the debugger.                                          |
| `-q`          | `q` stands for *quiet*. Without it, `gdb` first writes a long text about itself. |
| `.\works.exe` | The program that you want to look into. It is loaded, but it does not run yet. |
| `(gdb)`       | This is the **prompt**. It means: `gdb` waits for you. From now on you talk to `gdb`, and not to the terminal. You type only what stands behind it. |

### Stop at the first line of main

```powershell
(gdb) set disassembly-flavor intel
(gdb) break *main
Breakpoint 1 at 0x140001450
(gdb) run
Starting program: C:\AFZWE\WEEK001\works.exe
Breakpoint 1, 0x00007ff66c291450 in main ()
```

| **You type**                   | **What it does**                                             |
| ------------------------------ | ------------------------------------------------------------ |
| `set disassembly-flavor intel` | `gdb` can write instructions in two ways. This one is ours. You need it once after each start. |
| `break *main`                  | Put a stop sign, a breakpoint, at the first instruction of `main`. The star means: exactly at this address. |
| `run`                          | Start the program. It comes to the stop sign and stands still. **Nothing of `main` has run yet.** |

The address after `run` is another one than before. That is right: the system chooses a new place for the program when it starts. `gdb` may write some more lines about threads, or `Thread 1 hit` in front of `Breakpoint 1`.

### Which instruction comes next?

```powershell
(gdb) x/i $rip
=> 0x7ff66c291450 <main>:    sub    rsp,0x28
```

`x` stands for *examine*, `i` for *instruction*, and `rip` is the register that holds the address of the next instruction. The arrow `=>` points at it. Now find the same line in the source code above. It is line 42, `sub rsp, 40`.

### Run one instruction

```powershell
(gdb) stepi
0x00007ff66c291454 in main.main_Show ()
```

`stepi` stands for *step instruction*. The processor has done exactly one line, and it stands still again. `main.main_Show` is the label at which it stands.

### Look at all registers

```powershell
(gdb) info registers
rax            0x7ff66c297170      140696353337712
rbx            0x7ff66c297040      140696353337408
rcx            0x1                 1
rdx            0x7c86c0            8160960
rsi            0x1                 1
rdi            0x2e                46
rbp            0x7ff66c297048      0x7ff66c297048 <__native_startup_state>
rsp            0x5ffe60            0x5ffe60
r8             0x7cba20            8174112
r9             0x7cb778            8173432
r10            0xfd1dc1d01625      278304247518757
r11            0x5ffe88            6291080
r12            0x1                 1
r13            0x7c86c0            8160960
r14            0x0                 0
r15            0x7c8650            8160848
rip            0x7ff66c291454      0x7ff66c291454 <main.main_Show>
eflags         0x206               [ PF IF ]
cs             0x33                51
ss             0x2b                43
ds             0x2b                43
es             0x2b                43
fs             0x53                83
gs             0x2b                43
```

Each line is one register, a small box inside the processor. First comes its name, then its number in hex, and then the same number once more, in decimal or as an address. The line `eflags` shows which flags are on. If a long list stops with `--Type <RET> for more`, press Enter.

### Look at the memory

```powershell
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff66c297040
0x5ffe80:    0x0000000000000001    0x00007ff66c2910c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

This shows eight numbers of the stack, a part of the memory that every program needs. `8` is how many, `x` means hex, and `g` means 8 bytes each. In front of the colon stands the address of the first number.

### Leave gdb

```powershell
(gdb) quit
A debugging session is active.

	Inferior 1 [process 4242] will be killed.

Quit anyway? (y or n) y
```

Now you are back in the terminal.

### The short way

The first lines are the same every time. A helper builds the program, starts `gdb` and types them for you. Go to the folder `C:\AFZWE`, and type the number of the week and the name of the program:

```powershell
PS> cd C:\
PS> .\step.ps1 1 works
```

### How this book shows a step

The black boxes below are these same answers. To save paper, the registers stand in three columns. **Red** numbers have just changed. Addresses such as `0x7ff66c291450` are different on every computer, and that is normal.

---

## Part 8: Common mistakes

| **What you see**              | **What to do**                                               |
| ----------------------------- | ------------------------------------------------------------ |
| Your change does not show up  | Did you save the file? Did you give all three commands, and not only the last one? |
| `unable to open input file`   | You stand in another folder. Type `ls` and look if the file is there. |
| The name ends with `.asm.txt` | The editor added an ending. Give the file its right name.    |

See every line of the programs of this chapter at work in [WEEK001a.md](WEEK001a.md).

---

## Part 9: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Put the steps in order

Write the numbers 1 to 4 in front of the lines.

\_\_\_\_\_\_\_\_ NASM turns the text into numbers

\_\_\_\_\_\_\_\_ You start the program

\_\_\_\_\_\_\_\_ You write the text

\_\_\_\_\_\_\_\_ The linker makes a file that Windows can start

### 2. Who made it?

Three files lie in your folder after you have built `works`. Who made each one, and can you read it in your editor?

| **File**    | **Made by** | **Can you read it?** |
| ----------- | ----------- | -------------------- |
| `works.asm` |             |                      |
| `works.obj` |             |                      |
| `works.exe` |             |                      |

### 3. Be the repair shop

Each of these commands has one mistake. Find it and write the right command next to it.

`nasm -f win64 works` \_\_\_\_\_\_\_\_

`gcc works.asm -o works.exe` \_\_\_\_\_\_\_\_

`works.exe` \_\_\_\_\_\_\_\_

### 4. Where am I?

You stand in the folder `C:\code`. In it are the folders `01-workshop` and `02-switches`. In which folder do you stand after each command? Do it on paper first, and then in the terminal with `pwd`.

| **Command**      | **Now I am in** |
| ---------------- | --------------- |
| `cd 01-workshop` |                 |
| `cd ..`          |                 |
| `cd 02-switches` |                 |
| `cd ..`          |                 |
| `cd ..`          |                 |

### 5. Write two lines

Copy `works.asm`, and give the copy the name `lines.asm`. In the text, the number 10 behind the quotation marks begins a new line on the screen, and the 0 says that the text ends. Change the program so that it writes two lines. Hint: you need a second `db` below the first one, and only the last one ends with 0.

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 10: Review

1. What does an assembler do?
2. Which tool makes the file that Windows can start?
3. What is source code?
4. Which command shows the files in a folder?
5. Why do you type `.\works.exe` and not only the name?

---

## Part 11: The Programs of This Week

All programs of this chapter lie in the folder `WEEK001`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK001
```

| Program | What it does |
| --- | --- |
| [lines.asm](lines.asm) | Solution: writes two lines. *(solution of an exercise)* |
| [works.asm](works.asm) | Shows that all tools work. |

Build a program and run it like this:

```powershell
PS> nasm -f win64 lines.asm
PS> gcc lines.obj -o lines.exe
PS> .\lines.exe
```

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK001a.md](WEEK001a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [01-workshop.pdf](../textbook/steps/01-workshop.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. The assembler turns your text into machine code.
2. The linker turns object files into a program that Windows can start.
3. The editor only changes text, so save before you build.
4. The terminal works in one folder at a time.
5. Every change needs all steps again: assemble, link, run.

---

## Glossary

|                        |                                                              |
| ---------------------- | ------------------------------------------------------------ |
| **assembler language** | A language in which one line stands for one order to the processor. |
| **assembler**          | The program that turns this language into numbers. Ours is NASM. |
| **source code**        | The text that a programmer writes.                           |
| **object file**        | The numbers that NASM makes, before the linker has finished them. |
| **linker**             | The program that makes a finished program from object files. |
| **terminal**           | A window in which you give orders with words.                |
| **PATH**               | The list of folders in which the system searches for programs. |

---

## Additional Resources

- [Slides of this week](WEEK001-SLIDES.pdf)
- [Every step in GDB](WEEK001a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/01-workshop.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[All weeks](../README.md#syllabus) | [Week 2](../WEEK002/WEEK002.md)
