# Week 15: Your First Program: mov, ret and Building It Yourself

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

- Write a program, build it and run it
- Explain what `mov` and `ret` do
- Say which number stands in a box after every line
- Run a program one instruction at a time in the debugger
- Read the messages of NASM and repair a broken program

This week belongs to **Chapter 12: Your first program** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the first half of the chapter.

## Review from Week 14

Last week was about *Windows, Memory and Your Program: The Stack, the Heap and Threads*. You should be able to explain these sentences in your own words:

- A program has sections for code and data
- The stack grows to lower addresses
- `push` and `call` make `rsp` smaller, `pop` and `ret` make it larger
- The heap is for data that lives longer than a function

---

You are about to talk to a processor in its own language. There is no other program in between that guesses what you mean. You write an instruction, and the processor does it.

Your first program is tiny. It has two instructions. But the largest game is made from the same kind of small steps. It only has more of them.

---

## Part 1: What you already know

Before we start, look back for one minute. You need these four ideas today:

|               |                                                              |
| ------------- | ------------------------------------------------------------ |
| **Chapter 1** | NASM turns your text into bytes. The linker makes a program from them. |
| **Chapter 4** | Hex is a short way to write binary. The number 42 is `2A` in hex. |
| **Chapter 8** | Memory is a long street of bytes. Every byte has a number, its address. |
| **Chapter 9** | A processor does one small instruction after the other.      |

---

## Part 2: Boxes inside the processor

Memory is large, but it is far away from the place where the processor calculates. So the processor has a few boxes of its own, right where it works. Such a box is called a register. You know from chapter 7 what is in it: flip-flops, one for each bit. From now on we only look at the number that they hold.

Think of a cook. The memory is the storage room. It holds everything, but the cook has to walk there. The registers are the few bowls on the kitchen table. There are not many, but the cook reaches them at once.

A register has two rules:

1. It has a **name** that never changes. Today you use `eax`, `ecx` and `edx`.
2. It holds **one number** at a time. A new number replaces the old one.

![Figure](img/WEEK015-FIG01.svg)

*Three registers. The question mark means: we don’t know what is inside.*

A register is never empty. If you did not put a number there, it still holds something: a number that older code left behind. So never trust a box that you did not fill.

> **Look deeper**
>
> The names look strange because they are old. In the 1970s a processor had a register called A. When it grew, it became AX, with an X for *extended*. When it grew again, it became EAX. In chapter 13 you will meet its largest form.

---

## Part 3: The instruction mov

The most used instruction of all is `mov`. In the FighterVex engine it stands more than 2,600 times. You read it like this:

![Figure](img/WEEK015-FIG02.svg)

In words: *put 42 into eax.*

The part that goes behind an instruction is called an operand. This `mov` has two operands, `eax` and `42`. A comma stands between them.

The box that receives the number comes **first**. That feels backwards for many people. This picture helps: read the comma as an arrow to the left.

mov eax ⟵ 42

---

## Part 4: The complete program

Here is the whole file. Do not type it yet. First read it from top to bottom, and look for the two lines that begin with a green word. Those are the only instructions.

**`WEEK015/first.asm`**

```nasm
;
; FILE: first.asm
;
; DESCRIPTION:
; My first program. It gives the number 42 to Windows and stops.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

global main                                                     ; let the linker see main

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Gives a number to Windows.
;
; @details Windows reads eax when the program ends.
;
; @param   None
; @retval  eax  the number 42
;
main:
.main_Start:
  mov       eax, 42                                             ; put 42 into the box eax
  ret                                                           ; return to Windows
```

Most of this file is not for the processor. It is for people. Let us take it apart.

### Lines 1 to 10: who are you?

Everything behind a semicolon is a comment. NASM skips it. The first ten lines are the header of the file. They tell the reader the name of the file, what it does, who wrote it and when. When you write your own programs, your name goes there.

### Line 12: open the door

```text
global main
```

A name in your file is private. Nobody else can see it. The word `global` makes a name public. The linker has to find `main`, because that is where your program begins.

`global` is not an instruction for the processor. It is a note for NASM. Such a note is called a directive.

### Line 18: this part is code

```text
section .text
```

A program has several parts, called sections. The part with the instructions has the name `.text`. That is an old name, and a confusing one, because no text is inside. Say “code” in your head when you read it. In chapter 19 you will add a second section, for data.

### Lines 20 to 27: what does this function do?

These lines describe the function that follows. You will see the same four words in every program of this book:

|            |                                                     |
| ---------- | --------------------------------------------------- |
| `@brief`   | What it does, in one sentence.                      |
| `@details` | Something that is good to know.                     |
| `@param`   | What it needs. Here it needs nothing.               |
| `@retval`  | What it gives back. Here it is the number in `eax`. |

### Lines 28 and 29: names for places

```text
main:
.main_Start:
```

A name with a colon is a label. It gives a name to a place in your code. A label is like a sign at the side of the road. It makes no bytes, and the processor never sees it.

`main` is the name of the whole function. `.main_Start` is the name of its first step. The point at the beginning means that it belongs to `main`. Later your functions will have many steps, and these names will help you to find your way.

### Lines 30 and 31: the program

```nasm
  mov       eax, 42                                             ; put 42 into the box eax
  ret                                                           ; return to Windows
```

Line 30 puts 42 into `eax`.

Line 31 means *return*. Your function is finished, and the processor goes back to the place that called it. In the end Windows gets control again, and it receives the number that you left in `eax`.

![Figure](img/WEEK015-FIG03.svg)

*The whole life of your first program.*

> **Look deeper**
>
> The linker adds a small piece of ready-made code to every program. Windows starts that piece first, it calls your `main`, and it hands your number to Windows. In chapter 27 you will see it, and you will learn to live without it.

---

## Part 5: Build it and run it

Now it is your turn. Make a new folder `mine` for your own programs, open the editor, and type the program into a new file called `first.asm`.

Please type it. Do not copy it. Your fingers will make small mistakes, and finding them is how you learn to see details.

Look at the columns while you type. The instruction begins in column 3, its operands in column 13, and every comment in column 65. Then your eye can run down a column without searching.

Open the terminal in the folder `mine` and give these three commands:

**`WEEK015/first.asm`**

```nasm
global main                                                     ; let the linker see main

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Gives a number to Windows.
;
; @details Windows reads eax when the program ends.
;
; @param   None
; @retval  eax  the number 42
;
main:
.main_Start:
  mov       eax, 42                                             ; put 42 into the box eax
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 first.asm
PS> gcc first.obj -o first.exe
PS> .\first.exe
```

And nothing happens! No window opens and no text appears. That is right. Nobody told the program to show anything. If you see no message, everything went well.

But your number did arrive. Ask the terminal for it:

```powershell
PS> $LASTEXITCODE
42
```

There it is. You have written a program in the language of the processor.

The number that a program gives to Windows when it ends is called its exit code. Programs use it to say how it went. Most programs give 0 when all is well, and another number when something went wrong.

| **Command**                  | **What it does**                                             |
| ---------------------------- | ------------------------------------------------------------ |
| `nasm -f win64 first.asm`    | Turns your text into bytes for 64-bit Windows. Makes `first.obj`. |
| `gcc first.obj -o first.exe` | Calls the linker. It makes the program `first.exe`.          |
| `.\first.exe`                | Runs the program that is in this folder.                     |
| `$LASTEXITCODE`              | Shows the exit code of the last program.                     |

> **Watch out**
>
> Every change needs all three steps again: build with `nasm`, link with `gcc`, run. If you change the text and only run the program, you run the *old* one. This happens to everybody.

> **Try it**
>
> Change 42 to your favorite number. Change the comment too, because a wrong comment is worse than none. Build it, run it, and ask for the exit code.
>
> Then give Windows the year of your birthday.

---

## Part 6: What did NASM make?

NASM can show you the bytes that it made. Add `-l first.txt` to the command. NASM then writes a file with your lines and the bytes next to them:

```powershell
PS> nasm -f win64 first.asm -l first.txt
```

In `first.txt` you find these two lines. The comments are left out here:

```powershell
30 00000000 B82A000000      mov       eax, 42
31 00000005 C3              ret
```

The first number is the line. The second one is the address inside your code. Then follow the bytes, written in hex:

![Figure](img/WEEK015-FIG04.svg)

*Your program is six bytes long.*

Do you see your number? 42 is `2A` in hex, and there it stands. You met this order in chapter 8: the lowest byte comes first.

Look at the first byte, `B8`. You decoded it with your own hands in chapter 9.

This is what the word *assembler* means. One line of your text becomes one instruction in bytes. NASM hides nothing from you.

---

## Part 7: The Programs of This Week

All programs of this chapter lie in the folder `WEEK015`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK015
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

Go to [WEEK015a.md](WEEK015a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [12-first-program.pdf](../textbook/steps/12-first-program.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. `mov` copies a number into a register.
2. `ret` goes back to whoever called you.
3. The number in `eax` at the end is the answer of your program.
4. NASM reads the text, GCC links the program.

---

## Additional Resources

- [Slides of this week](WEEK015-SLIDES.pdf)
- [Every step in GDB](WEEK015a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/12-first-program.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 14](../WEEK014/WEEK014.md) | [All weeks](../README.md#syllabus) | [Week 16](../WEEK016/WEEK016.md)
