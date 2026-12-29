# Week 38: The Windows x64 Calling Convention: Parameters and Registers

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

- Name the registers for the parameters, in the right order
- Say which registers a function may change, and which not
- Explain every number behind `sub rsp`
- Call any function of the C library

This week belongs to **Chapter 27: The rules for calling Windows** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the first half of the chapter.

## Review from Week 37

Last week was about *Frames: The Chain, Pointers to Local Variables and Buffer Overflow*. You should be able to explain these sentences in your own words:

- Each saved `rbp` points to the frame of the caller
- An address lets a function change the numbers of another one
- A list that is too long can overwrite the return address
- Always check the length before you write

---

Your program calls `printf`. Somebody you will never meet wrote it, many years ago, in another language. And it works. That is only possible because both sides follow the same contract. It is called the calling convention.

The processor doesn’t know it. Every system could have its own, and in fact Windows and Linux have different ones, although the processor is the same. So this chapter is one of the few that would look different in the other edition of this book.

---

## Part 1: Rule 1: where the parameters go

| **Place**   | **1** | **2** | **3** | **4** | **5, 6, 7 …** |
| ----------- | ----- | ----- | ----- | ----- | ------------- |
| **64 bits** | `rcx` | `rdx` | `r8`  | `r9`  | on the stack  |
| **32 bits** | `ecx` | `edx` | `r8d` | `r9d` | on the stack  |

Four places in registers, and all others on the stack. The result comes back in `rax`, or in `eax` if it has 32 bits. Numbers with a decimal point have places of their own, `xmm0` and so on. They come in chapter 43.

The text for `printf` is parameter 1. So the first number in the line is parameter 2. That is why it always lies in `edx`.

---

## Part 2: Rule 2: who may change what

There are only 16 registers, and all functions share them. So the contract divides them into two groups:

![Figure](img/WEEK038-FIG01.svg)

*The two groups of registers on Windows.*

- The first group is called volatile, which means “it may fly away”. After every `call` you must expect nonsense in these registers.
- The second group is called non-volatile. If a function wants to use one of them, it must save it first and put the old number back before it returns. So the caller can trust that nothing has changed.

`rsp` belongs to the second group in its own way: after a call it is exactly where it was before.

Now you see why our programs count in `rbx` and `r12`, and why they begin with `push rbx`. We save it for **our** caller, because we have promised the same thing.

This program makes it visible. It puts 77 into `r10d` and into `ebx`, and calls a function that writes 0 into all volatile registers. That function breaks no rule.

**`WEEK038/wipe.asm`**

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
  db        "r10 holds %d, rbx holds %d", 10, 0                 ; line for the results

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Writes 0 into every register that it may change.
;
; @details It breaks no rule. Every function may do this.
;
; @param   None
; @retval  None
;
Wipe:
.Wipe_Write:
  xor       eax, eax                                            ; clear eax
  xor       ecx, ecx                                            ; clear ecx
  xor       edx, edx                                            ; clear edx
  xor       r8d, r8d                                            ; clear r8d
  xor       r9d, r9d                                            ; clear r9d
  xor       r10d, r10d                                          ; clear r10d
  xor       r11d, r11d                                          ; clear r11d
  ret                                                           ; return to caller

;
; @brief   Keeps two numbers over a call.
;
; @details Only one of them is in a safe place.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       r10d, 77                                            ; keep 77 in r10d
  mov       ebx, 77                                             ; keep 77 in ebx
  call      Wipe                                                ; call any function
.main_Show:
  mov       edx, r10d                                           ; load the first number
  mov       r8d, ebx                                            ; load the second number
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show both
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 wipe.asm
PS> gcc wipe.obj -o wipe.exe
PS> .\wipe.exe
r10 holds 0, rbx holds 77
```

> **Watch out**
>
> The bad thing is that a broken rule often works. You keep a number in a volatile register, call a function, and the number is still there, because this function didn’t need the register. Then you change something else, or you get a new version of the library, and your program breaks. **Don’t test if it works. Follow the rule.**

---

## Part 3: The Programs of This Week

All programs of this chapter lie in the folder `WEEK038`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK038
```

| Program | What it does |
| --- | --- |
| [align.asm](align.asm) | Looks at the last digit of rsp. |
| [box.asm](box.asm) | Solution: a function that will draw a box one day. *(solution of an exercise)* |
| [broken.asm](broken.asm) | Exercise: this program has a mistake. Find it. |
| [digit.asm](digit.asm) | Asks the C library if a letter is a digit. *(solution of an exercise)* |
| [five.asm](five.asm) | Solution: a function with five numbers. *(solution of an exercise)* |
| [fixed.asm](fixed.asm) | Solution: the repaired program. *(solution of an exercise)* |
| [library.asm](library.asm) | Uses three functions of the C library. |
| [many.asm](many.asm) | Calls a function with more numbers than registers. |
| [order.asm](order.asm) | Exercise: the lines of this program are mixed in the book. *(solution of an exercise)* |
| [wipe.asm](wipe.asm) | Shows which registers survive a call. |

Build a program and run it like this:

```powershell
PS> nasm -f win64 align.asm
PS> gcc align.obj -o align.exe
PS> .\align.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK038a.md](WEEK038a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [27-convention.pdf](../textbook/steps/27-convention.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. The first four parameters go into `rcx`, `rdx`, `r8` and `r9`.
2. The result comes back in `rax`.
3. A function may change `rax`, `rcx`, `rdx` and `r8` to `r11`.
4. It must give back `rbx`, `rbp`, `rsi`, `rdi` and `r12` to `r15` as they were.

---

## Additional Resources

- [Slides of this week](WEEK038-SLIDES.pdf)
- [Every step in GDB](WEEK038a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/27-convention.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 37](../WEEK037/WEEK037.md) | [All weeks](../README.md#syllabus) | [Week 39](../WEEK039/WEEK039.md)
