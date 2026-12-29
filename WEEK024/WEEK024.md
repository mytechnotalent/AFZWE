# Week 24: Reading and Writing Memory: Names, Addresses and Square Brackets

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

- Put numbers into memory with a name
- Read them, change them and write them back
- Say what the square brackets do
- Choose between a register and memory

This week belongs to **Chapter 19: Reading and writing memory** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the first half of the chapter.

## Review from Week 23

Last week was about *Debugging with GDB: Breakpoints, Registers, Memory and Crashes*. You should be able to explain these sentences in your own words:

- break stops a program at a place
- `stepi` runs one instruction, `nexti` runs a whole `call`
- `info registers` shows every register
- x shows memory at an address
- After a crash, `rip` points to the guilty instruction

---

You have sixteen boxes in the processor, and some of them are taken. A game needs thousands of numbers. They live in memory. You learned what memory is in chapter 8. Now your programs will use it.

---

## Part 1: Numbers with a name

Memory for your own data comes from a section. There are two, and you know both from chapter 11:

```nasm
section .data                                                   ; data section
Health:
  dd        100                                                 ; health at the start

section .bss                                                    ; room section
Hits:
  resd      1                                                   ; number of hits, 0 at the start
```

`Health:` is a label, just like `main:`. It is a name for a place. Behind it, `dd` puts the number 100 into memory, with four bytes. `dd` is not an instruction. It is an order for NASM: write these bytes into the file.

`resd 1` reserves room for one dword. It has no value in the file. At the start it is 0, because the kernel gives out clean pages.

| **With a value** | **Without** | **Size** | **The name comes from**     |
| ---------------- | ----------- | -------- | --------------------------- |
| `db 7`           | `resb 1`    | 1 byte   | *define byte, reserve byte* |
| `dw 7`           | `resw 1`    | 2 bytes  | *word*                      |
| `dd 7`           | `resd 1`    | 4 bytes  | *dword*                     |
| `dq 7`           | `resq 1`    | 8 bytes  | *qword*                     |

One line can have several values: `db 1, 2, 3` makes three bytes in a row. Text is only a short way to write many bytes: `db "Hi"` is the same as `db 0x48, 0x69`.

---

## Part 2: The name is an address

This is the point where many people get stuck. Go slowly here.

`Health` is a **place**. It is an address, for example `0x3000`. At this place lies the number 100. If you want the number, you must say so, with square brackets:

![Figure](img/WEEK024-FIG01.svg)

*The name is the place. The brackets go there.*

| **Instruction**     | **Meaning**                                                  |
| ------------------- | ------------------------------------------------------------ |
| `mov eax, [Health]` | Go to the address, read four bytes, put them into `eax`. Now `eax` is 100. |
| `mov [Health], eax` | Go to the address, write the four bytes of `eax` there.      |
| `lea rax, [Health]` | Don’t go there. Put the *address itself* into `rax`. Now `rax` is `0x3000`. |

`lea` is short for *load effective address*. It is the only instruction for which the brackets don’t mean “go there”. It calculates the address and stops. You need it when you want to give a place to somebody else. `printf`, for example, wants to know where the text lies.

> **Stop and predict**
>
> `Health` lies at `0x3000` and holds 100. What is in the registers at the end?
>
> ```nasm
>   lea       rbx, [Health]
>   mov       eax, [rbx]
>   mov       ecx, ebx
> ```
>
> `rbx`: \_\_\_\_\_\_\_\_ `eax`: \_\_\_\_\_\_\_\_ `ecx`: \_\_\_\_\_\_\_\_

`rbx` is the address, `0x3000`. `eax` is what lies there, 100. The last line has no brackets, so it copies the address: `ecx` is `0x3000` too, or its lower half in a real program. A register between brackets is used as an address. That is a pointer, as you know it from chapter 8.

---

## Part 3: Load, change, store

To change a number in memory you need three steps:

```nasm
  mov       eax, [Health]                                       ; load the health
  sub       eax, DAMAGE                                         ; subtract the damage
  mov       [Health], eax                                       ; store the new health
```

The most common mistake is to forget the third step. Then `eax` holds the new health, and memory still holds the old one. Two copies of a number know nothing about each other.

| **After line** | **eax** | **in memory** |
| -------------- | ------- | ------------- |
| 1              | 100     | 100           |
| 2              | 65      | 100           |
| 3              | 65      | 65            |

You can also let the processor do all three steps in one instruction:

```nasm
  sub       dword [Health], DAMAGE                              ; subtract in memory
```

It is short, but it isn’t magic. Inside, the processor still loads, subtracts and stores.

### mov: load from memory: *load from memory*

With square brackets `mov` reads from memory. The place keeps its number.

**Flags it changes:** none.

In memory:

```nasm
Number:
  dd        100                                                 ; a number in memory
```

**`WEEK024/steps/mov-load.asm`**

```nasm
  mov       eax, [Number]                                       ; load the number
  mov       eax, 5                                              ; replace it in the register
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**            | **What it does**                                             |
| -------- | ------------------- | ------------------------------------------------------------ |
| 21       | `Number:`           | A name for the memory that follows. In the code, `Number` is the address of its first byte, and `[Number]` is what lies there. |
| 22       | `dd 100`            | It writes a number into memory. `dd` means 4 bytes for each number. |
| 39       | `.main_Steps:`      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 40       | `mov eax, [Number]` | It goes to the memory at the place that is called `Number`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 41       | `mov eax, 5`        | It puts the number 5 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 42       | `ret`               | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 24 mov-load
```

| **Step** | **Instruction**     | **`eax`** | **`[Number]`** |
| -------- | ------------------- | --------- | -------------- |
|          | at `main`           | `?`       | `100`          |
| 1        | `mov eax, [Number]` | `100`     | `100`          |
| 2        | `mov eax, 5`        | `5`       | `100`          |

Step 1 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff661421450 <main>:  mov    eax,DWORD PTR [rip+0x1baa]        # 0x7ff661423000 <__data_start__>
(gdb) info registers eax
eax            0x61427170          1631744368
(gdb) x/1dw &Number
0x7ff661423000 <__data_start__>:  100
(gdb) stepi

(gdb) info registers eax
eax            0x64                100
(gdb) x/1dw &Number
0x7ff661423000 <__data_start__>:  100
```

**Look:** Step 1 copies the 100 into `eax`. Step 2 changes only the register. In memory the 100 is still there. `gdb` may write `__data_start__` where you expect `Number`. That is the name the linker gives to the first byte of all data. Both names mean the same place.

**In a game:** Load the health, calculate, and store it again.

### mov: store in memory: *store in memory*

With the brackets on the left `mov` writes into memory. If no register says how large it is, you must write `dword`.

**Flags it changes:** none.

In memory:

```nasm
Number:
  dd        100                                                 ; a number in memory
```

**`WEEK024/steps/mov-store.asm`**

```nasm
  mov       eax, 65                                             ; load the new number
  mov       [Number], eax                                       ; store the register
  mov       dword [Number], 7                                   ; store a number directly
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                | **What it does**                                             |
| -------- | ----------------------- | ------------------------------------------------------------ |
| 21       | `Number:`               | A name for the memory that follows. In the code, `Number` is the address of its first byte, and `[Number]` is what lies there. |
| 22       | `dd 100`                | It writes a number into memory. `dd` means 4 bytes for each number. |
| 39       | `.main_Steps:`          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 40       | `mov eax, 65`           | It puts the number 65 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 41       | `mov [Number], eax`     | It copies the number in `eax` into the memory at the place that is called `Number` (4 bytes). The old number there is gone. No flag changes. |
| 42       | `mov dword [Number], 7` | It copies the number 7 into the memory at the place that is called `Number` (4 bytes). The old number there is gone. No flag changes. |
| 43       | `ret`                   | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 24 mov-store
```

| **Step** | **Instruction**         | **`eax`** | **`[Number]`** |
| -------- | ----------------------- | --------- | -------------- |
|          | at `main`               | `?`       | `100`          |
| 1        | `mov eax, 65`           | `65`      | `100`          |
| 2        | `mov [Number], eax`     | `65`      | `65`           |
| 3        | `mov dword [Number], 7` | `65`      | `7`            |

Step 2 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff6c5221455 <main+5>:  mov    DWORD PTR [rip+0x1ba5],eax        # 0x7ff6c5223000 <__data_start__>
(gdb) x/1dw &Number
0x7ff6c5223000 <__data_start__>:  100
(gdb) stepi

(gdb) x/1dw &Number
0x7ff6c5223000 <__data_start__>:  65
```

**Look:** In step 2 the register stays, and the place in memory changes from 100 to 65. In step 3 no register is involved.

**In a game:** Everything that must be there in the next frame is stored like this.

### add and inc in memory: *calculate in memory*

`add`, `sub`, `inc` and many others can work directly on a place in memory.

**Flags it changes:** none.

In memory:

```nasm
Number:
  dd        100                                                 ; a number in memory
```

**`WEEK024/steps/add-memory.asm`**

```nasm
  add       dword [Number], 5                                   ; add directly in memory
  inc       dword [Number]                                      ; add 1 in memory
  mov       eax, [Number]                                       ; load the result
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                | **What it does**                                             |
| -------- | ----------------------- | ------------------------------------------------------------ |
| 21       | `Number:`               | A name for the memory that follows. In the code, `Number` is the address of its first byte, and `[Number]` is what lies there. |
| 22       | `dd 100`                | It writes a number into memory. `dd` means 4 bytes for each number. |
| 39       | `.main_Steps:`          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 40       | `add dword [Number], 5` | It adds the number 5 to the memory at the place that is called `Number` (4 bytes). The sum stays in that memory. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 41       | `inc dword [Number]`    | It adds 1 to the memory at the place that is called `Number` (4 bytes). It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 42       | `mov eax, [Number]`     | It goes to the memory at the place that is called `Number`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 43       | `ret`                   | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 24 add-memory
```

| **Step** | **Instruction**         | **`[Number]`** | **`eax`** |
| -------- | ----------------------- | -------------- | --------- |
|          | at `main`               | `100`          | `?`       |
| 1        | `add dword [Number], 5` | `105`          | `?`       |
| 2        | `inc dword [Number]`    | `106`          | `?`       |
| 3        | `mov eax, [Number]`     | `106`          | `106`     |

Step 1 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff69df51450 <main>:  add    DWORD PTR [rip+0x1ba9],0x5        # 0x7ff69df53000 <__data_start__>
(gdb) x/1dw &Number
0x7ff69df53000 <__data_start__>:  100
(gdb) stepi

(gdb) x/1dw &Number
0x7ff69df53000 <__data_start__>:  105
```

**Look:** No register changes in the first two steps. The processor loads the number, adds, and stores it, all in one instruction.

**In a game:** Counters: shots, frames, points.

### `lea`: *load effective address*

Calculates the address in the brackets and stops there. It does **not** read the memory. The name is long for a simple idea: tell me **where** it is.

**Flags it changes:** none.

In memory:

```nasm
Table:
  dd        10, 20, 30                                          ; three numbers in a row
```

**`WEEK024/steps/lea.asm`**

```nasm
  lea       rcx, [Table]                                        ; load the address of the table
  mov       eax, [rcx]                                          ; load the first number
  lea       rdx, [rcx+8]                                        ; calculate another address
  mov       eax, [rdx]                                          ; load the third number
  mov       ecx, 5                                              ; load a number
  lea       eax, [rcx+rcx*4]                                    ; calculate 5 * 5
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**               | **What it does**                                             |
| -------- | ---------------------- | ------------------------------------------------------------ |
| 21       | `Table:`               | A name for the memory that follows. In the code, `Table` is the address of its first byte, and `[Table]` is what lies there. |
| 22       | `dd 10, 20, 30`        | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 39       | `.main_Steps:`         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 40       | `lea rcx, [Table]`     | It works out the address of `Table` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 41       | `mov eax, [rcx]`       | It goes to the memory at the address in `rcx`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 42       | `lea rdx, [rcx+8]`     | It works out the address in `rcx` plus 8 and puts this address into `rdx`. It only calculates: it does not read the memory. No flag changes. |
| 43       | `mov eax, [rdx]`       | It goes to the memory at the address in `rdx`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 44       | `mov ecx, 5`           | It puts the number 5 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 45       | `lea eax, [rcx+rcx*4]` | It works out the address in `rcx` plus `rcx` times 4 and puts this address into `eax`. It only calculates: it does not read the memory. No flag changes. |
| 46       | `ret`                  | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 24 lea
```

| **Step** | **Instruction**        | **`rcx`** | **`rdx`** | **`eax`** |
| -------- | ---------------------- | --------- | --------- | --------- |
|          | at `main`              | `?`       | `?`       | `?`       |
| 1        | `lea rcx, [Table]`     | `Table`   | `?`       | `?`       |
| 2        | `mov eax, [rcx]`       | `Table`   | `?`       | `10`      |
| 3        | `lea rdx, [rcx+8]`     | `Table`   | `Table+8` | `10`      |
| 4        | `mov eax, [rdx]`       | `Table`   | `Table+8` | `30`      |
| 5        | `mov ecx, 5`           | `?`       | `Table+8` | `30`      |
| 6        | `lea eax, [rcx+rcx*4]` | `?`       | `Table+8` | `25`      |

Step 3 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff7c4e71459 <main+9>:  lea    rdx,[rcx+0x8]
(gdb) print/x $rdx
$1 = 0x70dd30
(gdb) print &Table
$2 = (<data variable, no debug info> *) 0x7ff7c4e73000 <__data_start__>
(gdb) stepi

(gdb) print/x $rdx
$3 = 0x7ff7c4e73008
(gdb) print &Table
$4 = (<data variable, no debug info> *) 0x7ff7c4e73000 <__data_start__>
```

**Look:** After step 1 `rcx` holds the address of `Table`, not the 10. Step 2 needs the brackets of `mov` to get the 10. Step 3 goes 8 bytes further, without looking. In step 6 there is no address at all. `lea` is just used to calculate 5 + 5 × 4.

**In a game:** A function gets the address of a text, a picture or an enemy with `lea`.

---

## Part 4: The Programs of This Week

All programs of this chapter lie in the folder `WEEK024`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK024
```

| Program | What it does |
| --- | --- |
| [broken.asm](broken.asm) | Exercise: this program has a mistake. Find it. |
| [fixed.asm](fixed.asm) | Solution: the repaired program. *(solution of an exercise)* |
| [gaps.asm](gaps.asm) | Exercise: this program has gaps in the book. *(solution of an exercise)* |
| [health.asm](health.asm) | Keeps the health of a player in memory. |
| [order.asm](order.asm) | Exercise: the lines of this program are mixed in the book. *(solution of an exercise)* |
| [player.asm](player.asm) | Solution: moves a player with a place and a speed in memory. *(solution of an exercise)* |
| [sizes.asm](sizes.asm) | Reads the same address with four sizes. |
| [swap.asm](swap.asm) | Solution: swaps two numbers in memory. *(solution of an exercise)* |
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

Go to [WEEK024a.md](WEEK024a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [19-data.pdf](../textbook/steps/19-data.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. A name in the source code is an address.
2. Square brackets mean the memory at this address.
3. Load, change, store are three steps.
4. Without brackets you get the address and not the number.

---

## Additional Resources

- [Slides of this week](WEEK024-SLIDES.pdf)
- [Every step in GDB](WEEK024a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/19-data.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 23](../WEEK023/WEEK023.md) | [All weeks](../README.md#syllabus) | [Week 25](../WEEK025/WEEK025.md)
