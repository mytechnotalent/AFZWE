# Week 25: Reading and Writing Memory: Sizes, Alignment and Choosing a Place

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

- Put numbers into memory with a name
- Read them, change them and write them back
- Say what the square brackets do
- Choose between a register and memory

This week belongs to **Chapter 19: Reading and writing memory** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the second half of the chapter.

## Review from Week 24

Last week was about *Reading and Writing Memory: Names, Addresses and Square Brackets*. You should be able to explain these sentences in your own words:

- A name in the source code is an address
- Square brackets mean the memory at this address
- Load, change, store are three steps
- Without brackets you get the address and not the number

---

## Part 1: How large is it?

In `mov eax, [Health]` it is clear that four bytes are meant, because `eax` has four. But in `sub [Health], 35` nothing tells NASM the size. A number can be a byte or a dword. Older versions of NASM stop with an error here. Ours says nothing and takes **one byte**. That is a nasty trap: a health of 1,030 becomes 1,251 and not 995, because the borrow stops at the end of the byte. So always write the size in front: `byte`, `word`, `dword` or `qword`.

NASM does not remember that you wrote `dd` behind `Health`. A label is only a place. If you read eight bytes from a place that holds four, you also get the four bytes of its neighbor. No one warns you:

**`WEEK025/sizes.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Number:
  dq        0x1122334455667788                                  ; eight bytes
Text_Byte:
  db        "byte   %02X", 10, 0                                ; line for one byte
Text_Word:
  db        "word   %04X", 10, 0                                ; line for two bytes
Text_Dword:
  db        "dword  %08X", 10, 0                                ; line for four bytes
Text_Qword:
  db        "qword  %016llX", 10, 0                             ; line for eight bytes

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Reads one, two, four and eight bytes.
;
; @details The address is always the same.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
.main_Show:
  lea       rcx, [Text_Byte]                                    ; load address of the line
  movzx     edx, byte [Number]                                  ; read one byte
  call      printf                                              ; show it
  lea       rcx, [Text_Word]                                    ; load address of the line
  movzx     edx, word [Number]                                  ; read two bytes
  call      printf                                              ; show it
  lea       rcx, [Text_Dword]                                   ; load address of the line
  mov       edx, [Number]                                       ; read four bytes
  call      printf                                              ; show it
  lea       rcx, [Text_Qword]                                   ; load address of the line
  mov       rdx, [Number]                                       ; read eight bytes
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

> **Not explained yet**
>
> - `call`: goes to a function (chapter 25)
> - `xor`: turns bits around, or makes a register 0 (chapter 21)

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 sizes.asm
PS> gcc sizes.obj -o sizes.exe
PS> .\sizes.exe
byte   88
word   7788
dword  55667788
qword  1122334455667788
```

The address is always the same. The size of the register decides how much is read. The shorter reads give the *lowest* bytes. You know the reason: little-endian.

---

## Part 2: Not from memory to memory

`mov [Hits], [Health]` does not exist. In chapter 14 you saw why: only one of the two operands can be a place in memory, because ModRM has just one field for it. So a copy goes through a register:

```nasm
  mov       eax, [Health]                                       ; load
  mov       [Hits], eax                                         ; store
```

---

## Part 3: Even addresses

A dword should lie at an address that can be divided by 4, and a qword at one that can be divided by 8. This is called aligned. The processor can read other addresses too. But then a number may lie half in one cache line and half in the next, and two lines must be read. For some instructions, which come in chapter 44, a wrong address even ends the program.

NASM puts things one after the other. If you have a byte first and a dword behind it, the dword lies at an odd address. So put large things first and small things last. Or write `align 4` in front of a label, and NASM fills up with empty bytes.

---

## Part 4: Register or memory?

|              | **Register**                     | **Memory**                                       |
| ------------ | -------------------------------- | ------------------------------------------------ |
| **how many** | about 14 free ones               | as many as you like                              |
| **how fast** | at once                          | some beats, or hundreds if it isn’t in the cache |
| **how long** | until somebody needs the box     | until the program ends                           |
| **good for** | what you calculate at the moment | what must be remembered                          |

A good habit: load what you need into registers, calculate there, and store the result at the end.

---

## Part 5: The code of this lesson

**`WEEK025/health.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

DAMAGE                        equ 35                            ; what one hit costs

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Health:
  dd        100                                                 ; health at the start
Text:
  db        "health %d  hits %d", 10, 0                         ; line for both numbers

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Hits:
  resd      1                                                   ; number of hits, 0 at the start

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Loads, changes and stores numbers in memory.
;
; @details The first hit goes through a register, the second one works in memory directly.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
.main_First:
  mov       eax, [Health]                                       ; load the health
  sub       eax, DAMAGE                                         ; subtract the damage
  mov       [Health], eax                                       ; store the new health
  add       dword [Hits], 1                                     ; count the hit
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, [Health]                                       ; load the health
  mov       r8d, [Hits]                                         ; load the hits
  call      printf                                              ; show it
.main_Second:
  sub       dword [Health], DAMAGE                              ; subtract in memory
  inc       dword [Hits]                                        ; count the hit
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, [Health]                                       ; load the health
  mov       r8d, [Hits]                                         ; load the hits
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

> **Not explained yet**
>
> - `call`: goes to a function (chapter 25)
> - `xor`: turns bits around, or makes a register 0 (chapter 21)

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 health.asm
PS> gcc health.obj -o health.exe
PS> .\health.exe
health 65  hits 1
health 30  hits 2
```

The first hit goes through a register in three steps. The second one works in memory directly. Both do the same.

`default rel` at the top tells NASM to store addresses as distances from `rip`. You saw in chapter 18 what becomes of it.

> **Try it**
>
> 1. Add a potion that gives 25 health. Use a name for the number.
> 2. Write a program `swap.asm`. It has two dwords in memory, `Left` with 7 and `Right` with 9. Swap them, and then give `Left` to Windows as the exit code. It should be 9.
> 3. Read too far: put `dd 1` and `dd 2` in a row and read the first one with `mov rax`. What do you get, and why?

---

## Part 6: Common mistakes

- **Forgetting the brackets.** `mov rax, Health` gives you the address, and not the number.
- **Forgetting to store.** The number in memory only changes if you write it.
- **No size.** `sub [Health], 35` changes only one byte. Write `sub dword [Health], 35`.
- **A wrong size.** `mov rax, [Health]` reads eight bytes, although only four are yours.

See every line of the programs of this chapter at work in [WEEK025a.md](WEEK025a.md).

---

## Part 7: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Address or contents?

`Lives` lies at `0x3000` and holds 3. Directly behind it, at `0x3004`, lies another dword with 9. A number in the brackets is added to the address. What does the register hold?

| **Instruction**      | **Result** |
| -------------------- | ---------- |
| `mov eax, [Lives]`   |            |
| `lea rax, [Lives]`   |            |
| `mov eax, [Lives+4]` |            |
| `lea rax, [Lives+4]` |            |

### 2. Draw the memory

These lines stand one below the other. Write down all bytes in order, in hex. `H` is `48` and `i` is `69`.

```nasm
  dw        0x1234
  db        5
  dd        10
  db        "Hi"
```

### 3. Put the lines in order

`Score` holds 90. The program adds a bonus of 10, stores the result and ends with 200 in `eax`.

```nasm
[  ]  add       eax, [Score]
[  ]  mov       [Score], eax
[  ]  mov       eax, [Score]
[  ]  add       eax, 10
```

### 4. Fill the gaps

A player has 50 shots and fires eight.

```nasm
sub       _____ _____, 8            ; fire eight shots
mov       eax, _____                ; load what is left
ret                                 ; return to Windows
```

### 5. Trace it

`Left` begins with 5 and `Right` with 8.

|     | **After this line** | **`eax`** | **`ecx`** | **`[Left]`** | **`[Right]`** |
| --- | ------------------- | --------- | --------- | ------------ | ------------- |
| 1   | `mov eax, [Left]`   |           |           |              |               |
| 2   | `add eax, [Right]`  |           |           |              |               |
| 3   | `mov [Left], eax`   |           |           |              |               |
| 4   | `mov ecx, [Left]`   |           |           |              |               |
| 5   | `sub [Right], ecx`  |           |           |              |               |
| 6   | `mov eax, [Right]`  |           |           |              |               |
| 7   | `neg eax`           |           |           |              |               |
| 8   | `add eax, [Left]`   |           |           |              |               |

### 6. Be the repair shop

A player with 100 health loses 30. The program still gives 100.

**`WEEK025/broken.asm`**

```nasm
  mov       eax, [Health]                                       ; load the health
  sub       eax, 30                                             ; subtract the damage
  mov       eax, [Health]                                       ; load the new health
  ret                                                           ; return to Windows
```

### 7. For the game

In a game everything that moves has a place and a speed, and both have two numbers: one to the side (X) and one up and down (Y). Put four dwords into memory: `Place_X` with 64, `Place_Y` with 32, `Speed_X` with 8 and `Speed_Y` with −4. Write `player.asm`, which moves the player for two pictures. To check it with one exit code, add both numbers of the place at the end. What should come out?

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 8: Review

1. What is the difference between `mov eax, [Hits]` and `lea rax, [Hits]`?
2. Which three steps does `inc dword [Hits]` do inside?
3. `Hits` is a dword. What is wrong with `add [Hits], 1`?
4. How do you reserve room for ten dwords that are 0?
5. Why is there no instruction that copies from memory to memory?
6. What does `db "A", 65` put into memory? `A` has the number 65.
7. *Chapter 11:* Why does `.bss` need no space in the file?
8. *Chapter 16:* How do you load a signed byte from memory into `eax`?
9. *Chapter 10:* Why is the second read of the same number fast?

---

## Part 9: The Programs of This Week

All programs of this chapter lie in the folder `WEEK025`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK025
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

Go to [WEEK025a.md](WEEK025a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [19-data.pdf](../textbook/steps/19-data.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. dword means four bytes, qword means eight.
2. No `mov` can copy from memory to memory.
3. An even address is faster than a crooked one.
4. Registers are for now, memory is for later.

---

## Glossary

|                                    |                                                           |
| ---------------------------------- | --------------------------------------------------------- |
| **`db`, `dw`, `dd`, `dq`**         | Put values with 1, 2, 4 or 8 bytes into memory.           |
| **`resb`, `resw`, `resd`, `resq`** | Reserve room without a value.                             |
| **square brackets**                | Use what lies at this address.                            |
| **`lea`**                          | Puts an address into a register and does not read memory. |
| **load, store**                    | Read from memory into a register, and write back.         |
| **aligned**                        | At an address that can be divided by the size.            |

---

## Additional Resources

- [Slides of this week](WEEK025-SLIDES.pdf)
- [Every step in GDB](WEEK025a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/19-data.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 24](../WEEK024/WEEK024.md) | [All weeks](../README.md#syllabus) | [Week 26](../WEEK026/WEEK026.md)
