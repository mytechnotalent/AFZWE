# Week 17: Registers: One Box, Many Names from rax down to al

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

- Name all sixteen registers in every size
- Say which bits `rax`, `eax`, `ax`, `al` and `ah` mean
- Say what happens to the rest of a register when you write a part of it
- Choose the right size for a number

This week belongs to **Chapter 13: Every register and all of its names** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf).

## Review from Week 16

Last week was about *Your First Program: Watching the Processor Work in GDB*. You should be able to explain these sentences in your own words:

- A register holds only one number, and a new one replaces it
- `mov` makes a copy, the source keeps its number
- `stepi` runs exactly one instruction
- Read the first error message first
- Swapping two registers needs a third place

---

In the last chapter you used `eax`, `ecx` and `edx`. These are not whole registers. They are windows that show a part of a larger box. Today you will see the whole box.

---

## Part 1: The whole register

Your processor has sixteen general registers, and each has 64 bits. The first one is called `rax`. The names from the last chapter are names for **parts** of it:

![Figure](img/WEEK017-FIG01.svg)

*One register and its five names. All of them are the same flip-flops.*

- `rax` is all 64 bits.
- `eax` is the lower 32 bits, from bit 0 to bit 31.
- `ax` is the lowest 16 bits.
- `al` is the lowest byte. The `l` stands for *low*.
- `ah` is the byte above it, bits 8 to 15. The `h` stands for *high*.

Please don’t think of five boxes. There is only one. In chapter 7 you saw what it is made of: 64 flip-flops in a row. The name only decides how many of them take part. If you change `al`, you have changed `rax`, because the eight flip-flops of `al` *are* the lowest eight of `rax`.

> **Stop and predict**
>
> `rbx` holds `0x1122334455667788`. It has the same kind of parts: `ebx`, `bx`, `bh` and `bl`. What does each of them hold? Remember that two hex digits are one byte.
>
> |       |     |
> | ----- | --- |
> | `ebx` |     |
> | `bx`  |     |
> | `bh`  |     |
> | `bl`  |     |

Here is the answer, given by the processor itself:

**`WEEK017/names.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Rbx:
  db        "rbx  %016llX", 10, 0                               ; line for all 64 bits
Text_Ebx:
  db        "ebx  %08X", 10, 0                                  ; line for the lower 32 bits
Text_Bx:
  db        "bx   %04X", 10, 0                                  ; line for the lower 16 bits
Text_Bh:
  db        "bh   %02X", 10, 0                                  ; line for bits 8 to 15
Text_Bl:
  db        "bl   %02X", 10, 0                                  ; line for the lowest byte

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows one register under five names.
;
; @details rbx never changes. Only the name decides which bits are read.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, 0x1122334455667788                             ; fill all 64 bits
.main_Show:
  lea       rcx, [Text_Rbx]                                     ; load address of the line
  mov       rdx, rbx                                            ; load 64 bits
  call      printf                                              ; show it
  lea       rcx, [Text_Ebx]                                     ; load address of the line
  mov       edx, ebx                                            ; load 32 bits
  call      printf                                              ; show it
  lea       rcx, [Text_Bx]                                      ; load address of the line
  movzx     edx, bx                                             ; load 16 bits
  call      printf                                              ; show it
  lea       rcx, [Text_Bh]                                      ; load address of the line
  movzx     edx, bh                                             ; load bits 8 to 15
  call      printf                                              ; show it
  lea       rcx, [Text_Bl]                                      ; load address of the line
  movzx     edx, bl                                             ; load 8 bits
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

> **Not explained yet**
>
> - `push`: puts a number on the stack (chapter 24)
> - `sub`: subtracts (chapter 15)
> - `lea`: calculates an address (chapter 19)
> - `call`: goes to a function (chapter 25)
> - `xor`: turns bits around, or makes a register 0 (chapter 21)
> - `add`: adds (chapter 15)
> - `pop`: takes a number from the stack (chapter 24)

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 names.asm
PS> gcc names.obj -o names.exe
PS> .\names.exe
rbx  1122334455667788
ebx  55667788
bx   7788
bh   77
bl   88
```

Count the digits from the right. `bl` is the last two, `bh` the two before them. `bx` is both together. `ebx` is the last eight.

There is no name for the upper half alone. If you want bits 32 to 63, you must first move them down. You will learn that in chapter 21.

---

## Part 2: All names of all registers

The first eight registers have old names with a history. The other eight came later, when 64 bits were introduced, and their names follow one simple rule.

| **64 bits**   | **32 bits** | **16 bits** | **8 bits** | **bits 8–15** | **where the name comes from**               |
| ------------- | ----------- | ----------- | ---------- | ------------- | ------------------------------------------- |
| `rax`         | `eax`       | `ax`        | `al`       | `ah`          | *accumulator*, it collects results          |
| `rbx`         | `ebx`       | `bx`        | `bl`       | `bh`          | *base*, the start of something in memory    |
| `rcx`         | `ecx`       | `cx`        | `cl`       | `ch`          | *counter*                                   |
| `rdx`         | `edx`       | `dx`        | `dl`       | `dh`          | *data*                                      |
| `rsi`         | `esi`       | `si`        | `sil`      |               | *source index*                              |
| `rdi`         | `edi`       | `di`        | `dil`      |               | *destination index*                         |
| `rbp`         | `ebp`       | `bp`        | `bpl`      |               | *base pointer*                              |
| `rsp`         | `esp`       | `sp`        | `spl`      |               | *stack pointer*, never use it as a free box |
| `r8`          | `r8d`       | `r8w`       | `r8b`      |               | number 8, with *dword*, *word* and *byte*   |
| `r9` to `r15` | `r9d` …     | `r9w` …     | `r9b` …    |               | the same rule                               |

You don’t have to learn this table by heart. You will know it after a few weeks, because you will see these names every day.

Why so many names? It is history that never stopped. In 1978 a processor had registers with 16 bits, such as `ax`. In 1985 they grew to 32 bits. The old names had to stay, because old programs should still run. So the larger register got an `e` in front, for *extended*. In 2003 they grew to 64 bits and got an `r`, for *register*. Your new processor can still run instructions from 1978.

---

## Part 3: What happens to the rest?

This is the most important part of the chapter. If you write a part of a register, what happens to the other bits?

> **Stop and predict**
>
> Each time, `rbx` first holds `0x1122334455667788`. What does it hold after the one instruction?
>
> |                       |     |
> | --------------------- | --- |
> | `mov bl, 0xFF`        |     |
> | `mov bx, 0xFFFF`      |     |
> | `mov ebx, 0xFFFFFFFF` |     |

**`WEEK017/write.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Bl:
  db        "after bl   %016llX", 10, 0                         ; line for the first test
Text_Bx:
  db        "after bx   %016llX", 10, 0                         ; line for the second test
Text_Ebx:
  db        "after ebx  %016llX", 10, 0                         ; line for the third test

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Writes to bl, bx and ebx.
;
; @details Small parts leave the rest alone. A write to ebx clears the upper half.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
.main_Byte:
  mov       rbx, 0x1122334455667788                             ; fill all 64 bits
  mov       bl, 0xFF                                            ; write the lowest byte
  lea       rcx, [Text_Bl]                                      ; load address of the line
  mov       rdx, rbx                                            ; load the whole register
  call      printf                                              ; show it
.main_Word:
  mov       rbx, 0x1122334455667788                             ; fill all 64 bits again
  mov       bx, 0xFFFF                                          ; write the lowest two bytes
  lea       rcx, [Text_Bx]                                      ; load address of the line
  mov       rdx, rbx                                            ; load the whole register
  call      printf                                              ; show it
.main_Dword:
  mov       rbx, 0x1122334455667788                             ; fill all 64 bits again
  mov       ebx, 0xFFFFFFFF                                     ; write the lower half
  lea       rcx, [Text_Ebx]                                     ; load address of the line
  mov       rdx, rbx                                            ; load the whole register
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

> **Not explained yet**
>
> - `push`: puts a number on the stack (chapter 24)
> - `sub`: subtracts (chapter 15)
> - `lea`: calculates an address (chapter 19)
> - `call`: goes to a function (chapter 25)
> - `xor`: turns bits around, or makes a register 0 (chapter 21)
> - `add`: adds (chapter 15)
> - `pop`: takes a number from the stack (chapter 24)

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 write.asm
PS> gcc write.obj -o write.exe
PS> .\write.exe
after bl   11223344556677FF
after bx   112233445566FFFF
after ebx  00000000FFFFFFFF
```

The first two are as you may have expected. Only the bits with the name change, and the rest stays.

The third one surprises everybody. The upper half has become **zero**, although you only wrote the lower one.

**The rule:** Writing 8 or 16 bits leaves the rest of the register alone. Writing 32 bits sets the upper 32 bits to zero.

Is that a mistake of the processor? No, it was done on purpose, and it has to do with chapter 10. A modern processor works on many instructions at once. If a write to `ebx` kept the upper half, the new value would depend on the old one, and the processor would have to wait for it. By clearing the upper half, it is free at once.

It is also practical for you. After `mov eax, 5` you can use `rax` too, and it is 5. In this book you will often see 32-bit instructions that prepare a 64-bit register. Now you know why that is right.

> **Watch out**
>
> The rule for 8 and 16 bits is a trap. After `mov al, 5` the register `eax` is **not** 5, unless its other bits were zero before. If you load a byte and want to calculate with 32 bits, use `movzx`:
>
> ```nasm
>   movzx     eax, bl                                             ; load a byte, clear the rest
> ```
>
> Its name is short for *move with zero extend*. It copies the small part and fills everything above it with zeros.

### mov and the parts of a register: *the parts of a register*

The same `mov` with four names of one register. How much changes depends on the name.

**`WEEK017/steps/mov-parts.asm`**

```nasm
  mov       rax, -1                                             ; all 64 bits are 1
  mov       al, 0                                               ; change the lowest byte
  mov       ax, 0                                               ; change the lowest two bytes
  mov       eax, 5                                              ; change the lower half
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**       | **What it does**                                             |
| -------- | -------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:` | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov rax, -1`  | It puts the number -1 into `rax`. The old number in `rax` is gone. No flag changes. |
| 31       | `mov al, 0`    | It puts the number 0 into `al`. The old number in `al` is gone. No flag changes. |
| 32       | `mov ax, 0`    | It puts the number 0 into `ax`. The old number in `ax` is gone. No flag changes. |
| 33       | `mov eax, 5`   | It puts the number 5 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 34       | `ret`          | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 17 mov-parts
```

|          |                 |                      |                  |                 |                 |
| -------- | --------------- | -------------------- | ---------------- | --------------- | --------------- |
| **Step** | **Instruction** | **`rax`**<br>hex     | **`eax`**<br>hex | **`ax`**<br>hex | **`al`**<br>hex |
|          | at `main`       | `?`                  | `?`              | `?`             | `?`             |
| 1        | `mov rax, -1`   | `0xFFFFFFFFFFFFFFFF` | `0xFFFFFFFF`     | `0xFFFF`        | `0xFF`          |
| 2        | `mov al, 0`     | `0xFFFFFFFFFFFFFF00` | `0xFFFFFF00`     | `0xFF00`        | `0x00`          |
| 3        | `mov ax, 0`     | `0xFFFFFFFFFFFF0000` | `0xFFFF0000`     | `0x0000`        | `0x00`          |
| 4        | `mov eax, 5`    | `0x0000000000000005` | `0x00000005`     | `0x0005`        | `0x05`          |

Step 4 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff7c8da145d <main+13>:  mov    eax,0x5
(gdb) info registers rax
rax            0xffffffffffff0000  -65536
(gdb) stepi

(gdb) info registers rax
rax            0x5                 5
```

**Look:** Follow `rax`. With `al` two hex digits change, with `ax` four of them. Everything else stays. But step 4 makes the **whole** upper half 0. Only the 32-bit names do that.

**In a game:** Colors are bytes, so you often write to `al`. Then make sure that you know what the rest holds.

### `movzx`: *move with zero extend*

Copies a small number into a larger register and fills the rest with zeros. The second operand has 8 or 16 bits, the first one 32 or 64.

**`WEEK017/steps/movzx.asm`**

```nasm
  mov       eax, -1                                             ; every bit of eax is 1
  mov       cl, 200                                             ; a small number in one byte
  movzx     eax, cl                                             ; make it large, with zeros in front
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**        | **What it does**                                             |
| -------- | --------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:`  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov eax, -1`   | It puts the number -1 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `mov cl, 200`   | It puts the number 200 into `cl`. The old number in `cl` is gone. No flag changes. |
| 32       | `movzx eax, cl` | It copies the number in `cl` (1 byte) into the larger register `eax`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 33       | `ret`           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 17 movzx
```

|          |                 |                  |           |          |
| -------- | --------------- | ---------------- | --------- | -------- |
| **Step** | **Instruction** | **`eax`**<br>hex | **`eax`** | **`cl`** |
|          | at `main`       | `?`              | `?`       | `?`      |
| 1        | `mov eax, -1`   | `0xFFFFFFFF`     | `-1`      | `?`      |
| 2        | `mov cl, 200`   | `0xFFFFFFFF`     | `-1`      | `200`    |
| 3        | `movzx eax, cl` | `0x000000C8`     | `200`     | `200`    |

Step 3 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff66baa1457 <main+7>:  movzx  eax,cl
(gdb) info registers eax cl
eax            0xffffffff          -1
cl             0xc8                -56
(gdb) stepi

(gdb) info registers eax cl
eax            0xc8                200
cl             0xc8                -56
```

**Look:** Before step 3 all bits of `eax` are 1. After it the lowest byte is 200, and everything else is 0. So `eax` is really 200. With `mov al, cl` the old ones would still stand in front of it.

**In a game:** A color in a picture is one byte. Load it with `movzx`, then you can calculate with all of `eax`.

---

## Part 4: Which size should you use?

| **Size** | **Largest number**         | **Good for**                                      |
| -------- | -------------------------- | ------------------------------------------------- |
| 64 bits  | 18,446,744,073,709,551,615 | every address, and very large numbers             |
| 32 bits  | 4,294,967,295              | all usual numbers: points, health, counters       |
| 16 bits  | 65,535                     | almost only data in files that is stored this way |
| 8 bits   | 255                        | letters, parts of colors, single bytes            |

Our rule is simple. **Addresses are always 64 bits. Everything else is 32 bits, unless there is a reason.** 32-bit instructions are often one byte shorter, and they are never slower than the others.

---

## Part 5: Both sides must fit

An instruction works with one size. Both operands must have it:

| **Instruction** | **Allowed?** | **Why**                                                      |
| --------------- | ------------ | ------------------------------------------------------------ |
| `mov eax, ecx`  | yes          | 32 and 32 bits                                               |
| `mov rax, rcx`  | yes          | 64 and 64 bits                                               |
| `mov rax, ecx`  | no           | 64 and 32 bits. Write `mov eax, ecx`, and the upper half is cleared for you. |
| `mov al, ecx`   | no           | 32 bits don’t fit into 8. Write `mov al, cl`.                |

For a wrong pair NASM says `invalid combination of opcode and operands`. You know this message from the last chapter. It means: the processor has no such instruction.

---

## Part 6: Which ones are free?

A register belongs to nobody. But functions share all sixteen, and so there are rules about who may change what. You will learn them in chapter 27. For now this is enough: use `eax`, `ecx`, `edx` and `r8d` to `r11d` as you like. If you need a box that still holds its number after you have called `printf`, use `ebx` or `r12d`, and save it at the start of your function with `push`, as all programs in this book do.

And leave `rsp` alone. If it points to the wrong place, the next `ret` jumps into nowhere.

---

## Part 7: The code of this lesson

`names` shows one register under five names. `write` changes parts of it. The outputs of both stand above. This is `write`:

**`WEEK017/write.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Bl:
  db        "after bl   %016llX", 10, 0                         ; line for the first test
Text_Bx:
  db        "after bx   %016llX", 10, 0                         ; line for the second test
Text_Ebx:
  db        "after ebx  %016llX", 10, 0                         ; line for the third test

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Writes to bl, bx and ebx.
;
; @details Small parts leave the rest alone. A write to ebx clears the upper half.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
.main_Byte:
  mov       rbx, 0x1122334455667788                             ; fill all 64 bits
  mov       bl, 0xFF                                            ; write the lowest byte
  lea       rcx, [Text_Bl]                                      ; load address of the line
  mov       rdx, rbx                                            ; load the whole register
  call      printf                                              ; show it
.main_Word:
  mov       rbx, 0x1122334455667788                             ; fill all 64 bits again
  mov       bx, 0xFFFF                                          ; write the lowest two bytes
  lea       rcx, [Text_Bx]                                      ; load address of the line
  mov       rdx, rbx                                            ; load the whole register
  call      printf                                              ; show it
.main_Dword:
  mov       rbx, 0x1122334455667788                             ; fill all 64 bits again
  mov       ebx, 0xFFFFFFFF                                     ; write the lower half
  lea       rcx, [Text_Ebx]                                     ; load address of the line
  mov       rdx, rbx                                            ; load the whole register
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

> **Not explained yet**
>
> - `push`: puts a number on the stack (chapter 24)
> - `sub`: subtracts (chapter 15)
> - `lea`: calculates an address (chapter 19)
> - `call`: goes to a function (chapter 25)
> - `xor`: turns bits around, or makes a register 0 (chapter 21)
> - `add`: adds (chapter 15)
> - `pop`: takes a number from the stack (chapter 24)

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

The number is so large that it does not fit into a usual instruction. `mov` with 64 bits is the only instruction that can hold a number of eight bytes. In chapter 14 you will see it from the inside.

> **Try it**
>
> 1. Change `write`, so that it writes `bh` too. Predict first.
> 2. What does `rbx` hold after `mov ebx, ebx`? It looks as if it did nothing. Try it with the large number.

`mov ebx, ebx` copies the lower half to itself, and that clears the upper half. A useful little trick.

---

## Part 8: Common mistakes

- **“`eax` and `rax` are two registers.”** They are one. Writing one changes the other.
- **Using `al` and forgetting the rest.** Load bytes with `movzx`.
- **Using a 32-bit register for an address.** The upper half of the address is lost, and the program crashes.

See every line of the programs of this chapter at work in [WEEK017a.md](WEEK017a.md).

---

## Part 9: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Put the lines in order

The program should end with 200 in `eax`. It loads only the lowest byte with 200, so the rest must be clean.

```nasm
[  ]  mov       eax, ecx
[  ]  mov       ecx, 0
[  ]  mov       cl, 200
```

### 2. Fill the gaps

`ecx` gets two bytes. The program should give the upper one of them, `0x12`, to Windows.

```nasm
mov       ecx, 0x1234               ; load two bytes
movzx     _____, _____              ; copy the upper one of the two
ret                                 ; return to Windows
```

### 3. Trace it

Write all numbers in hex. Only one part of the register changes in some of the lines.

|     | **After this line**   | **`eax`** | **`ecx`** |
| --- | --------------------- | --------- | --------- |
| 1   | `mov eax, 0x11223344` |           |           |
| 2   | `mov al, 0x55`        |           |           |
| 3   | `mov ah, 0x66`        |           |           |
| 4   | `mov ax, 7`           |           |           |
| 5   | `mov ecx, 0xFFFFFFFF` |           |           |
| 6   | `mov cl, al`          |           |           |
| 7   | `movzx eax, cl`       |           |           |

### 4. Be the repair shop

This program should give 100 to Windows. An old number is still in `eax`.

**`WEEK017/broken.asm`**

```nasm
  mov       eax, 0x500                                          ; an old number is in eax
  mov       cl, 100                                             ; load a small number
  mov       eax, cl                                             ; copy it into eax
  ret                                                           ; return to Windows
```

NASM refuses line 32. A friend says: “Just write `mov al, cl`. Then NASM is happy.” Try it. Which number is in `eax` then, in hex? Look into it with paper, and then repair the program correctly.

### 5. Two bytes, one number

Write a program `pair.asm`. It clears `eax`, puts 1 into `ah` and 44 into `al`. Which number is `eax` now? Say it before you run it.

### 6. Choose the name

You want to store these things in the register number 0. Which name do you use: `rax`, `eax`, `ax` or `al`?

| **What**                           | **Name** |
| ---------------------------------- | -------- |
| the address of a picture           |          |
| the points of a player             |          |
| one letter                         |          |
| a place of 16 bits from a map file |          |

### 7. For the game

A point on the screen has the color `0x20A0C0`: red `20`, green `A0` and blue `C0`. Put the color into `ecx`. Write a program `green.asm` that gives only the green part to Windows, with one single instruction after the `mov`. Which name do you need? And why is there no such name for the red part?

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 10: Review

1. How many bits do `rdx`, `edx`, `dx` and `dl` have?
2. What is the name of the lower 32 bits of `r10`?
3. `rax` is `0xFFFFFFFFFFFFFFFF`. What is it after `mov eax, 1`?
4. `rax` is `0xFFFFFFFFFFFFFFFF`. What is it after `mov al, 1`?
5. Which bits does `ch` mean?
6. Why does NASM refuse `mov cl, eax`?
7. *Chapter 12:* What is in `eax` and `ecx` after `mov eax, 3` and `mov ecx, eax`?
8. *Chapter 3:* What is the largest number in 16 bits?
9. *Chapter 11:* What does `rsp` point at?

---

## Part 11: The Programs of This Week

All programs of this chapter lie in the folder `WEEK017`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK017
```

| Program | What it does |
| --- | --- |
| [broken.asm](broken.asm) | Exercise: this program has a mistake. Find it. |
| [fixed.asm](fixed.asm) | Solution: the repaired program. *(solution of an exercise)* |
| [gaps.asm](gaps.asm) | Exercise: this program has gaps in the book. *(solution of an exercise)* |
| [green.asm](green.asm) | Solution: takes the green part out of a color. *(solution of an exercise)* |
| [names.asm](names.asm) | Shows the names of one register, from 64 bits down to 8. |
| [order.asm](order.asm) | Exercise: the lines of this program are mixed in the book. *(solution of an exercise)* |
| [pair.asm](pair.asm) | Solution: builds one number from two bytes. *(solution of an exercise)* |
| [trace.asm](trace.asm) | Exercise: trace this program on paper. *(solution of an exercise)* |
| [write.asm](write.asm) | Writes to a part of a register and shows the whole. |

Build a program and run it like this:

```powershell
PS> nasm -f win64 broken.asm
PS> gcc broken.obj -o broken.exe
PS> .\broken.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK017a.md](WEEK017a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [13-registers.pdf](../textbook/steps/13-registers.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. `rax`, `eax`, `ax` and `al` are windows onto the same register.
2. Writing `eax` clears the upper half of `rax`.
3. Writing `ax` or `al` leaves the other bits alone.
4. Both operands must have the same size.
5. Take 32 bits unless you need more or less.

---

## Glossary

|                            |                                                              |
| -------------------------- | ------------------------------------------------------------ |
| **general register**       | One of the sixteen registers for numbers and addresses.      |
| **`movzx`**                | Copies a small number into a large register and fills up with zeros. |
| **zero extend**            | To fill the upper bits with zeros.                           |
| **upper half, lower half** | Bits 32 to 63 and bits 0 to 31 of a register.                |

---

## Additional Resources

- [Slides of this week](WEEK017-SLIDES.pdf)
- [Every step in GDB](WEEK017a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/13-registers.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 16](../WEEK016/WEEK016.md) | [All weeks](../README.md#syllabus) | [Week 18](../WEEK018/WEEK018.md)
