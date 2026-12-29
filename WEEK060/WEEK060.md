# Week 60: Floating-Point Numbers: xmm Registers, Rounding and Converting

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

- Cut a number with a point into sign, exponent and fraction
- Calculate with the xmm registers
- Say why ten times 0.1 is not 1
- Convert between whole numbers and floats without surprises

This week belongs to **Chapter 43: Numbers with a point, bit by bit** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the second half of the chapter.

## Review from Week 59

Last week was about *Floating-Point Numbers: Sign, Exponent and Fraction*. You should be able to explain these sentences in your own words:

- A float has a sign, an exponent and a fraction
- The point can move, and the exponent says how far
- A float has 32 bits, a double has 64
- 0.1 has no exact form in binary

---

## Part 1: New registers

Floats don’t live in `rax`. They have 16 registers of their own, `xmm0` to `xmm15`. Each one has 128 bits. For one float only the lowest 32 bits are used. What the others are good for comes in chapter 44.

| **Instruction**      | **What it does**            | **For whole numbers** |
| -------------------- | --------------------------- | --------------------- |
| `movss xmm0, [A]`    | loads or stores a float     | `mov`                 |
| `addss xmm0, xmm1`   | adds                        | `add`                 |
| `subss xmm0, xmm1`   | subtracts                   | `sub`                 |
| `mulss xmm0, xmm1`   | multiplies                  | `imul`                |
| `divss xmm0, xmm1`   | divides                     | `idiv`                |
| `sqrtss xmm0, xmm1`  | calculates the square root  | none                  |
| `ucomiss xmm0, xmm1` | compares and sets the flags | `cmp`                 |
| `xorps xmm0, xmm0`   | makes it 0                  | `xor`                 |

The two letters at the end mean *scalar single*: one number, 32 bits. With `sd` you get *scalar double*, one number with 64 bits. And there is no `mov xmm0, 1.5`. A float must come from memory or from another register, so we write it into `.data` with a point: `dd 1.5`. The point is important. `dd 1.0` and `dd 1` are completely different bits.

**`WEEK060/divide.asm`**

```nasm
  movss     xmm0, [Width]                                       ; load the first number
  mulss     xmm0, [Height]                                      ; multiply by the second one
  movss     [Area], xmm0                                        ; keep the product
```

### Floats and functions

On Windows the first four parameters can also be floats. Then they come in `xmm0` to `xmm3`, and the place counts: a float in place 2 comes in `xmm1`. The result comes back in `xmm0`. `xmm0` to `xmm5` are volatile, `xmm6` to `xmm15` are non-volatile.

`printf` is a special case, because the number of its parameters is open. It wants two things: every float must be a **double**, and a copy must be in the normal register of this place. For the second place that is `xmm1` **and** `rdx`:

**`WEEK060/divide.asm`**

```nasm
  sqrtss    xmm0, [Area]                                        ; calculate the square root
  movss     [Root], xmm0                                        ; keep it
  cvtss2sd  xmm1, [Area]                                        ; load the product
  movq      rdx, xmm1                                           ; Windows wants a copy
  cvtss2sd  xmm2, [Root]                                        ; load the root
  movq      r8, xmm2                                            ; Windows wants a copy
  lea       rcx, [Text_Root]                                    ; load address of the line
  call      printf                                              ; show it
```

`cvtss2sd` means *convert scalar single to scalar double*. In the text for `printf` you write `%f`, or `%.2f` for two digits behind the point.

**`WEEK060/divide.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Width:
  dd        7.5                                                 ; width of a room
Height:
  dd        2.0                                                 ; height of a room
Text:
  db        "%.2f times %.2f is %.2f", 10, 0                    ; first line
Text_Root:
  db        "the root of %.2f is %.4f", 10, 0                   ; second line

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Area:
  resd      1                                                   ; the product
Root:
  resd      1                                                   ; the square root

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Multiplies and calculates a square root.
;
; @details printf only takes numbers with 64 bits.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  movss     xmm0, [Width]                                       ; load the first number
  mulss     xmm0, [Height]                                      ; multiply by the second one
  movss     [Area], xmm0                                        ; keep the product
  cvtss2sd  xmm1, [Width]                                       ; load the width
  movq      rdx, xmm1                                           ; Windows wants a copy
  cvtss2sd  xmm2, [Height]                                      ; load the height
  movq      r8, xmm2                                            ; Windows wants a copy
  cvtss2sd  xmm3, [Area]                                        ; load the product
  movq      r9, xmm3                                            ; Windows wants a copy
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
  sqrtss    xmm0, [Area]                                        ; calculate the square root
  movss     [Root], xmm0                                        ; keep it
  cvtss2sd  xmm1, [Area]                                        ; load the product
  movq      rdx, xmm1                                           ; Windows wants a copy
  cvtss2sd  xmm2, [Root]                                        ; load the root
  movq      r8, xmm2                                            ; Windows wants a copy
  lea       rcx, [Text_Root]                                    ; load address of the line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 divide.asm
PS> gcc divide.obj -o divide.exe
PS> .\divide.exe
7.50 times 2.00 is 15.00
the root of 15.00 is 3.8730
```

### `movss`: *move scalar single*

Copies one float. *Scalar single* means: one number, with 32 bits. If it comes from memory, the other three places of the register become 0.

**Flags it changes:** none.

In memory:

```nasm
Speed:
  dd        2.5                                                 ; a float in memory
Place:
  dd        0.0                                                 ; room for a result
```

**`WEEK060/steps/movss.asm`**

```nasm
  movss     xmm0, [Speed]                                       ; load a float
  movss     xmm1, xmm0                                          ; copy it
  movss     [Place], xmm1                                       ; store it
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**              | **What it does**                                             |
| -------- | --------------------- | ------------------------------------------------------------ |
| 21       | `Speed:`              | A name for the memory that follows. In the code, `Speed` is the address of its first byte, and `[Speed]` is what lies there. |
| 22       | `dd 2.5`              | It writes a number into memory. `dd` means 4 bytes for each number. |
| 23       | `Place:`              | A name for the memory that follows. In the code, `Place` is the address of its first byte, and `[Place]` is what lies there. |
| 24       | `dd 0.0`              | It writes a number into memory. `dd` means 4 bytes for each number. |
| 41       | `.main_Steps:`        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 42       | `movss xmm0, [Speed]` | It reads a float (4 bytes) from the memory at the place that is called `Speed` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 43       | `movss xmm1, xmm0`    | It copies the lowest float (4 bytes) of `xmm0` into `xmm1`. The rest of `xmm1` stays. No flag changes. |
| 44       | `movss [Place], xmm1` | It copies the float (4 bytes) in `xmm1` into the memory at the place that is called `Place`. No flag changes. |
| 45       | `ret`                 | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 60 movss
```

| **Step** | **Instruction**       | **`xmm0`** | **`xmm1`** | **`[Place]`** |
| -------- | --------------------- | ---------- | ---------- | ------------- |
|          | at `main`             | `?`        | `?`        | `0`           |
| 1        | `movss xmm0, [Speed]` | `2.5`      | `?`        | `0`           |
| 2        | `movss xmm1, xmm0`    | `2.5`      | `2.5`      | `0`           |
| 3        | `movss [Place], xmm1` | `2.5`      | `2.5`      | `2.5`         |

Step 1 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff7bdb91450 <main>:  movss  xmm0,DWORD PTR [rip+0x1ba8]        # 0x7ff7bdb93000 <__data_start__>
(gdb) print $xmm0.v4_float
$1 = {0, 0, 0, 0}
(gdb) stepi

(gdb) print $xmm0.v4_float
$2 = {2.5, 0, 0, 0}
```

**Look:** It does what `mov` does, but for the `xmm` registers. A `mov xmm0, [Speed]` does not exist.

**In a game:** Every position in the 3D engine is a float.

### `addss`: *add scalar single*

Adds two floats. The sum replaces the first one.

**Flags it changes:** none.

In memory:

```nasm
First:
  dd        1.5                                                 ; the first number
Second:
  dd        2.25                                                ; the second number
```

**`WEEK060/steps/addss.asm`**

```nasm
  movss     xmm0, [First]                                       ; load the first number
  movss     xmm1, [Second]                                      ; load the second number
  addss     xmm0, xmm1                                          ; calculate
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**               | **What it does**                                             |
| -------- | ---------------------- | ------------------------------------------------------------ |
| 21       | `First:`               | A name for the memory that follows. In the code, `First` is the address of its first byte, and `[First]` is what lies there. |
| 22       | `dd 1.5`               | It writes a number into memory. `dd` means 4 bytes for each number. |
| 23       | `Second:`              | A name for the memory that follows. In the code, `Second` is the address of its first byte, and `[Second]` is what lies there. |
| 24       | `dd 2.25`              | It writes a number into memory. `dd` means 4 bytes for each number. |
| 41       | `.main_Steps:`         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 42       | `movss xmm0, [First]`  | It reads a float (4 bytes) from the memory at the place that is called `First` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 43       | `movss xmm1, [Second]` | It reads a float (4 bytes) from the memory at the place that is called `Second` into `xmm1`. The rest of `xmm1` becomes 0. No flag changes. |
| 44       | `addss xmm0, xmm1`     | It adds the number in `xmm1` to `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 45       | `ret`                  | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 60 addss
```

| **Step** | **Instruction**        | **`xmm0`** | **`xmm1`** |
| -------- | ---------------------- | ---------- | ---------- |
|          | at `main`              | `?`        | `?`        |
| 1        | `movss xmm0, [First]`  | `1.5`      | `?`        |
| 2        | `movss xmm1, [Second]` | `1.5`      | `2.25`     |
| 3        | `addss xmm0, xmm1`     | `3.75`     | `2.25`     |

Step 3 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff776531460 <main+16>:  addss  xmm0,xmm1
(gdb) print $xmm0.v4_float
$1 = {1.5, 0, 0, 0}
(gdb) stepi

(gdb) print $xmm0.v4_float
$2 = {3.75, 0, 0, 0}
```

**Look:** 1.5 + 2.25 = 3.75. The second register stays. `gdb` always shows all four places of an `xmm` register. We only use the first one.

**In a game:** position = position + speed

### `subss`: *subtract scalar single*

Subtracts the second float from the first one.

**Flags it changes:** none.

In memory:

```nasm
First:
  dd        1.0                                                 ; the first number
Second:
  dd        2.5                                                 ; the second number
```

**`WEEK060/steps/subss.asm`**

```nasm
  movss     xmm0, [First]                                       ; load the first number
  movss     xmm1, [Second]                                      ; load the second number
  subss     xmm0, xmm1                                          ; calculate
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**               | **What it does**                                             |
| -------- | ---------------------- | ------------------------------------------------------------ |
| 21       | `First:`               | A name for the memory that follows. In the code, `First` is the address of its first byte, and `[First]` is what lies there. |
| 22       | `dd 1.0`               | It writes a number into memory. `dd` means 4 bytes for each number. |
| 23       | `Second:`              | A name for the memory that follows. In the code, `Second` is the address of its first byte, and `[Second]` is what lies there. |
| 24       | `dd 2.5`               | It writes a number into memory. `dd` means 4 bytes for each number. |
| 41       | `.main_Steps:`         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 42       | `movss xmm0, [First]`  | It reads a float (4 bytes) from the memory at the place that is called `First` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 43       | `movss xmm1, [Second]` | It reads a float (4 bytes) from the memory at the place that is called `Second` into `xmm1`. The rest of `xmm1` becomes 0. No flag changes. |
| 44       | `subss xmm0, xmm1`     | It subtracts the number in `xmm1` from `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 45       | `ret`                  | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 60 subss
```

| **Step** | **Instruction**        | **`xmm0`** | **`xmm1`** |
| -------- | ---------------------- | ---------- | ---------- |
|          | at `main`              | `?`        | `?`        |
| 1        | `movss xmm0, [First]`  | `1`        | `?`        |
| 2        | `movss xmm1, [Second]` | `1`        | `2.5`      |
| 3        | `subss xmm0, xmm1`     | `-1.5`     | `2.5`      |

Step 3 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff7100b1460 <main+16>:  subss  xmm0,xmm1
(gdb) print $xmm0.v4_float
$1 = {1, 0, 0, 0}
(gdb) stepi

(gdb) print $xmm0.v4_float
$2 = {-1.5, 0, 0, 0}
```

**Look:** 1 − 2.5 = −1.5. Floats have a sign of their own.

**In a game:** The distance from the enemy to the player.

### `mulss`: *multiply scalar single*

Multiplies two floats.

**Flags it changes:** none.

In memory:

```nasm
First:
  dd        60.0                                                ; the first number
Second:
  dd        0.25                                                ; the second number
```

**`WEEK060/steps/mulss.asm`**

```nasm
  movss     xmm0, [First]                                       ; load the first number
  movss     xmm1, [Second]                                      ; load the second number
  mulss     xmm0, xmm1                                          ; calculate
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**               | **What it does**                                             |
| -------- | ---------------------- | ------------------------------------------------------------ |
| 21       | `First:`               | A name for the memory that follows. In the code, `First` is the address of its first byte, and `[First]` is what lies there. |
| 22       | `dd 60.0`              | It writes a number into memory. `dd` means 4 bytes for each number. |
| 23       | `Second:`              | A name for the memory that follows. In the code, `Second` is the address of its first byte, and `[Second]` is what lies there. |
| 24       | `dd 0.25`              | It writes a number into memory. `dd` means 4 bytes for each number. |
| 41       | `.main_Steps:`         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 42       | `movss xmm0, [First]`  | It reads a float (4 bytes) from the memory at the place that is called `First` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 43       | `movss xmm1, [Second]` | It reads a float (4 bytes) from the memory at the place that is called `Second` into `xmm1`. The rest of `xmm1` becomes 0. No flag changes. |
| 44       | `mulss xmm0, xmm1`     | It multiplies `xmm0` by the number in `xmm1`. These are floats. The result stays in `xmm0`. No flag changes. |
| 45       | `ret`                  | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 60 mulss
```

| **Step** | **Instruction**        | **`xmm0`** | **`xmm1`** |
| -------- | ---------------------- | ---------- | ---------- |
|          | at `main`              | `?`        | `?`        |
| 1        | `movss xmm0, [First]`  | `60`       | `?`        |
| 2        | `movss xmm1, [Second]` | `60`       | `0.25`     |
| 3        | `mulss xmm0, xmm1`     | `15`       | `0.25`     |

Step 3 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff60c4a1460 <main+16>:  mulss  xmm0,xmm1
(gdb) print $xmm0.v4_float
$1 = {60, 0, 0, 0}
(gdb) stepi

(gdb) print $xmm0.v4_float
$2 = {15, 0, 0, 0}
```

**Look:** 60 times a quarter is 15. No second register is needed for the product, as it was with `mul`.

**In a game:** speed × time = how far to move in this frame

### `divss`: *divide scalar single*

Divides the first float by the second one.

**Flags it changes:** none.

In memory:

```nasm
First:
  dd        7.0                                                 ; the first number
Second:
  dd        2.0                                                 ; the second number
```

**`WEEK060/steps/divss.asm`**

```nasm
  movss     xmm0, [First]                                       ; load the first number
  movss     xmm1, [Second]                                      ; load the second number
  divss     xmm0, xmm1                                          ; calculate
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**               | **What it does**                                             |
| -------- | ---------------------- | ------------------------------------------------------------ |
| 21       | `First:`               | A name for the memory that follows. In the code, `First` is the address of its first byte, and `[First]` is what lies there. |
| 22       | `dd 7.0`               | It writes a number into memory. `dd` means 4 bytes for each number. |
| 23       | `Second:`              | A name for the memory that follows. In the code, `Second` is the address of its first byte, and `[Second]` is what lies there. |
| 24       | `dd 2.0`               | It writes a number into memory. `dd` means 4 bytes for each number. |
| 41       | `.main_Steps:`         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 42       | `movss xmm0, [First]`  | It reads a float (4 bytes) from the memory at the place that is called `First` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 43       | `movss xmm1, [Second]` | It reads a float (4 bytes) from the memory at the place that is called `Second` into `xmm1`. The rest of `xmm1` becomes 0. No flag changes. |
| 44       | `divss xmm0, xmm1`     | It divides `xmm0` by the number in `xmm1`. These are floats. The result stays in `xmm0`. No flag changes. |
| 45       | `ret`                  | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 60 divss
```

| **Step** | **Instruction**        | **`xmm0`** | **`xmm1`** |
| -------- | ---------------------- | ---------- | ---------- |
|          | at `main`              | `?`        | `?`        |
| 1        | `movss xmm0, [First]`  | `7`        | `?`        |
| 2        | `movss xmm1, [Second]` | `7`        | `2`        |
| 3        | `divss xmm0, xmm1`     | `3.5`      | `2`        |

Step 3 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff656201460 <main+16>:  divss  xmm0,xmm1
(gdb) print $xmm0.v4_float
$1 = {7, 0, 0, 0}
(gdb) stepi

(gdb) print $xmm0.v4_float
$2 = {3.5, 0, 0, 0}
```

**Look:** 3.5, and no remainder! It is much slower than `mulss`. So people often multiply by 0.5 instead.

**In a game:** Things that are far away look small: size divided by distance.

### `sqrtss`: *square root scalar single*

Calculates the square root: which number times itself gives this one?

**Flags it changes:** none.

In memory:

```nasm
Square:
  dd        2.0                                                 ; a number
```

**`WEEK060/steps/sqrtss.asm`**

```nasm
  movss     xmm0, [Square]                                      ; load 2
  sqrtss    xmm1, xmm0                                          ; calculate the square root
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**               | **What it does**                                             |
| -------- | ---------------------- | ------------------------------------------------------------ |
| 21       | `Square:`              | A name for the memory that follows. In the code, `Square` is the address of its first byte, and `[Square]` is what lies there. |
| 22       | `dd 2.0`               | It writes a number into memory. `dd` means 4 bytes for each number. |
| 39       | `.main_Steps:`         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 40       | `movss xmm0, [Square]` | It reads a float (4 bytes) from the memory at the place that is called `Square` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 41       | `sqrtss xmm1, xmm0`    | It calculates the square root of the number in `xmm0` and puts it into `xmm1`. No flag changes. |
| 42       | `ret`                  | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 60 sqrtss
```

| **Step** | **Instruction**        | **`xmm0`** | **`xmm1`** |
| -------- | ---------------------- | ---------- | ---------- |
|          | at `main`              | `?`        | `?`        |
| 1        | `movss xmm0, [Square]` | `2`        | `?`        |
| 2        | `sqrtss xmm1, xmm0`    | `2`        | `1.414214` |

Step 2 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff609831458 <main+8>:  sqrtss xmm1,xmm0
(gdb) print $xmm1.v4_float[0]
$1 = 1.51339244e+13
(gdb) stepi

(gdb) print $xmm1.v4_float[0]
$2 = 1.41421354
```

**Look:** 1.414214 is not exact. The real number never ends, and a float has only about seven digits.

**In a game:** The length of an arrow, and so every distance between two things.

### `xorps`: *exclusive or, for all lanes*

Works like `xor`, but on all 128 bits of an `xmm` register. With the same register twice it gives 0.

**Flags it changes:** none.

In memory:

```nasm
Speed:
  dd        2.5                                                 ; a float in memory
```

**`WEEK060/steps/xorps.asm`**

```nasm
  movss     xmm0, [Speed]                                       ; load a float
  xorps     xmm0, xmm0                                          ; make everything 0
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**              | **What it does**                                             |
| -------- | --------------------- | ------------------------------------------------------------ |
| 21       | `Speed:`              | A name for the memory that follows. In the code, `Speed` is the address of its first byte, and `[Speed]` is what lies there. |
| 22       | `dd 2.5`              | It writes a number into memory. `dd` means 4 bytes for each number. |
| 39       | `.main_Steps:`        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 40       | `movss xmm0, [Speed]` | It reads a float (4 bytes) from the memory at the place that is called `Speed` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 41       | `xorps xmm0, xmm0`    | It compares `xmm0` with itself, bit by bit. Equal bits give 0, so all of `xmm0` becomes 0. That is 0.0 as a float. No flag changes. |
| 42       | `ret`                 | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 60 xorps
```

|          |                       |            |                           |
| -------- | --------------------- | ---------- | ------------------------- |
| **Step** | **Instruction**       | **`xmm0`** | **`xmm0`**<br>bits in hex |
|          | at `main`             | `?`        | `?`                       |
| 1        | `movss xmm0, [Speed]` | `2.5`      | `0x40200000`              |
| 2        | `xorps xmm0, xmm0`    | `0`        | `0x00000000`              |

Step 2 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff754501458 <main+8>:  xorps  xmm0,xmm0
(gdb) print $xmm0.v4_float
$1 = {2.5, 0, 0, 0}
(gdb) stepi

(gdb) print $xmm0.v4_float
$2 = {0, 0, 0, 0}
```

**Look:** The float 0.0 has only zeros as bits. So the trick from chapter 21 works here, too.

**In a game:** The start of every sum.

---

## Part 2: Ten times one tenth

> **Stop and predict**
>
> The program begins with 0 and adds 0.1 ten times. Then it asks if the sum is equal to 1. What is the answer?

**`WEEK060/tenth.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Tenth:
  dd        0.1                                                 ; one tenth, or nearly
One:
  dd        1.0                                                 ; exactly one
Text:
  db        "sum %.9f, equal to 1: %d", 10, 0                   ; line for the answer

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Adds in a loop and compares with 1.
;
; @details The sum is not exactly 1.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  xorps     xmm0, xmm0                                          ; nothing is added yet
  mov       ecx, 10                                             ; ten times
.main_Next:
  addss     xmm0, [Tenth]                                       ; add one tenth
  dec       ecx                                                 ; one time less
  jnz       .main_Next                                          ; repeat for all
.main_Compare:
  xor       r8d, r8d                                            ; expect that they are different
  ucomiss   xmm0, [One]                                         ; compare with 1
  sete      r8b                                                 ; 1 if both are equal
  cvtss2sd  xmm1, xmm0                                          ; make it a number with 64 bits
  movq      rdx, xmm1                                           ; Windows wants a copy
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 tenth.asm
PS> gcc tenth.obj -o tenth.exe
PS> .\tenth.exe
sum 1.000000119, equal to 1: 0
```

The sum is a little too large, because each 0.1 was a little too large, and because each addition is rounded again. So here is one of the most important rules for floats:

> **Watch out**
>
> **Never ask if two floats are equal** after you have calculated with them. Ask if the difference is small. Or ask for “smaller” or “larger”.

A float has 24 exact bits. For whole numbers up to 16,777,216 it is exact, and then the gaps begin. 16,777,216 + 1 is 16,777,216 again. The 1 is simply lost. So money and points are counted with whole numbers.

### Comparing

`ucomiss` sets the flags like a comparison **without a sign**, even for numbers below zero. So after it you use `ja`, `jb`, `jae` and `jbe`, and never `jg` or `jl`:

| **After `ucomiss xmm0, xmm1`** | **Zero flag** | **Carry flag** |
| ------------------------------ | ------------- | -------------- |
| `xmm0` is larger               | 0             | 0              |
| `xmm0` is smaller              | 0             | 1              |
| both are equal                 | 1             | 0              |
| one of them is a NaN           | 1             | 1              |

### `comiss and ucomiss`: *unordered compare scalar single*

`comiss` and `ucomiss` compare two floats and set the flags. They are nearly the same. Only for “not a number” `comiss` can raise an alarm, and `ucomiss` stays calm.

**Flags it changes:** CF, ZF and PF. SF and OF become 0.

In memory:

```nasm
Small:
  dd        1.5                                                 ; the smaller number
Large:
  dd        2.5                                                 ; the larger number
```

**`WEEK060/steps/ucomiss.asm`**

```nasm
  movss     xmm0, [Small]                                       ; load 1.5
  comiss    xmm0, [Large]                                       ; compare with 2.5
  comiss    xmm0, [Small]                                       ; compare with itself
  movss     xmm0, [Large]                                       ; load 2.5
  ucomiss   xmm0, [Small]                                       ; compare with 1.5
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                | **What it does**                                             |
| -------- | ----------------------- | ------------------------------------------------------------ |
| 21       | `Small:`                | A name for the memory that follows. In the code, `Small` is the address of its first byte, and `[Small]` is what lies there. |
| 22       | `dd 1.5`                | It writes a number into memory. `dd` means 4 bytes for each number. |
| 23       | `Large:`                | A name for the memory that follows. In the code, `Large` is the address of its first byte, and `[Large]` is what lies there. |
| 24       | `dd 2.5`                | It writes a number into memory. `dd` means 4 bytes for each number. |
| 41       | `.main_Steps:`          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 42       | `movss xmm0, [Small]`   | It reads a float (4 bytes) from the memory at the place that is called `Small` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 43       | `comiss xmm0, [Large]`  | It compares the float in `xmm0` with the number in memory at the place that is called `Large`. The flags show the result as for numbers without a sign: CF is 1 if the first is smaller, ZF is 1 if they are equal, PF is 1 if one is not a number. |
| 44       | `comiss xmm0, [Small]`  | It compares the float in `xmm0` with the number in memory at the place that is called `Small`. The flags show the result as for numbers without a sign: CF is 1 if the first is smaller, ZF is 1 if they are equal, PF is 1 if one is not a number. |
| 45       | `movss xmm0, [Large]`   | It reads a float (4 bytes) from the memory at the place that is called `Large` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 46       | `ucomiss xmm0, [Small]` | It compares the float in `xmm0` with the number in memory at the place that is called `Small`. The flags show the result as for numbers without a sign: CF is 1 if the first is smaller, ZF is 1 if they are equal, PF is 1 if one is not a number. |
| 47       | `ret`                   | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 60 ucomiss
```

| **Step** | **Instruction**         | **`xmm0`** | **`CF`** | **`ZF`** | **`PF`** | **`SF`** |
| -------- | ----------------------- | ---------- | -------- | -------- | -------- | -------- |
|          | at `main`               | `?`        | `?`      | `?`      | `?`      | `?`      |
| 1        | `movss xmm0, [Small]`   | `1.5`      | `?`      | `?`      | `?`      | `?`      |
| 2        | `comiss xmm0, [Large]`  | `1.5`      | `1`      | `0`      | `0`      | `0`      |
| 3        | `comiss xmm0, [Small]`  | `1.5`      | `0`      | `1`      | `0`      | `0`      |
| 4        | `movss xmm0, [Large]`   | `2.5`      | `0`      | `1`      | `0`      | `0`      |
| 5        | `ucomiss xmm0, [Small]` | `2.5`      | `0`      | `0`      | `0`      | `0`      |

Step 2 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff702041458 <main+8>:  comiss xmm0,DWORD PTR [rip+0x1ba5]        # 0x7ff702043004 <Large>
(gdb) info registers eflags
eflags         0x206               [ PF IF ]
(gdb) stepi

(gdb) info registers eflags
eflags         0x203               [ CF IF ]
```

**Look:** Smaller: CF is 1. Equal: ZF is 1. Larger: both are 0. SF stays 0 all the time! These are the flags for numbers **without** a sign. So after a comparison of floats you use `ja`, `jae`, `jb` and `jbe`, never `jg` or `jl`.

**In a game:** “Is the wall closer than 32 units?”

### `jp`: *jump if parity*

Jumps if PF is 1. After `ucomiss` that means: one of the two is not a number.

**Flags it changes:** none.

In memory:

```nasm
Zero:
  dd        0.0                                                 ; nothing
```

**`WEEK060/steps/jp.asm`**

```nasm
  movss     xmm0, [Zero]                                        ; load 0
  divss     xmm0, xmm0                                          ; 0 divided by 0 is no number
  ucomiss   xmm0, xmm0                                          ; is it equal to itself?
  jp        .main_Nothing                                       ; it jumps if it is no number
  mov       ecx, 99                                             ; this line never runs
.main_Nothing:
  mov       ecx, 1                                              ; go on here
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**             | **What it does**                                             |
| -------- | -------------------- | ------------------------------------------------------------ |
| 21       | `Zero:`              | A name for the memory that follows. In the code, `Zero` is the address of its first byte, and `[Zero]` is what lies there. |
| 22       | `dd 0.0`             | It writes a number into memory. `dd` means 4 bytes for each number. |
| 39       | `.main_Steps:`       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 40       | `movss xmm0, [Zero]` | It reads a float (4 bytes) from the memory at the place that is called `Zero` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 41       | `divss xmm0, xmm0`   | It divides `xmm0` by the number in `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 42       | `ucomiss xmm0, xmm0` | It compares the float in `xmm0` with the number in `xmm0`. The flags show the result as for numbers without a sign: CF is 1 if the first is smaller, ZF is 1 if they are equal, PF is 1 if one is not a number. |
| 43       | `jp .main_Nothing`   | It asks: was one of the two floats not a number? The flags know it: yes means PF is 1. If yes, the program goes on at `.main_Nothing`. If no, it simply goes on with the next line. |
| 44       | `mov ecx, 99`        | It puts the number 99 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 45       | `.main_Nothing:`     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Nothing`. |
| 46       | `mov ecx, 1`         | It puts the number 1 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 47       | `ret`                | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 60 jp
```

| **Step** | **Instruction**      | **`rip`**         | **`xmm0`** | **`PF`** | **`ecx`** |
| -------- | -------------------- | ----------------- | ---------- | -------- | --------- |
|          | at `main`            | `main`            | `?`        | `?`      | `?`       |
| 1        | `movss xmm0, [Zero]` | `main+8`          | `0`        | `?`      | `?`       |
| 2        | `divss xmm0, xmm0`   | `main+12`         | `nan`      | `?`      | `?`       |
| 3        | `ucomiss xmm0, xmm0` | `main+15`         | `nan`      | `1`      | `?`       |
| 4        | `jp .main_Nothing`   | `.main_Nothing`   | `nan`      | `1`      | `?`       |
| 5        | `mov ecx, 1`         | `.main_Nothing+5` | `nan`      | `1`      | `1`       |

Step 4 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff7be8a145f <main+15>:  jp     0x7ff7be8a1466 <main.main_Nothing>
(gdb) info registers eflags
eflags         0x247               [ CF PF ZF IF ]
(gdb) stepi

(gdb) info registers eflags
eflags         0x247               [ CF PF ZF IF ]
```

**Look:** 0 divided by 0 has no answer. The float then holds a special pattern, and everybody calls it NaN, *not a number*. It is the only thing that is not equal to itself. PF tells you.

**In a game:** A check after a division, before a monster disappears to nowhere.

---

## Part 3: There and back

The bits of the whole number 3 and of the float 3.0 are different. `00000003` and `40400000`. To go from one to the other, you need an instruction that calculates:

| **Instruction**       | **What it does**                                             |
| --------------------- | ------------------------------------------------------------ |
| `cvtsi2ss xmm0, eax`  | whole number to float: 7 becomes 7.0                         |
| `cvttss2si eax, xmm0` | float to whole number, **cuts** the rest: 3.9 becomes 3      |
| `cvtss2si eax, xmm0`  | float to whole number, **rounds** to the nearest one: 3.9 becomes 4 |

The names look terrible, but they are made of parts: *cvt* is convert, *si* is a whole number (signed integer), *2* means “to”, and *ss* is one float. The extra *t* is *truncate*, to cut.

**`WEEK060/convert.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Points:
  dd        7                                                   ; a whole number
Half:
  dd        0.5                                                 ; one half
Text:
  db        "cut %d, rounded %d", 10, 0                         ; line for both ways

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Halves 7 and turns the result back in two ways.
;
; @details cvttss2si cuts, cvtss2si rounds.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  cvtsi2ss  xmm0, dword [Points]                                ; 7 becomes 7.0
  mulss     xmm0, [Half]                                        ; 3.5
  cvttss2si edx, xmm0                                           ; cut the part behind the point
  cvtss2si  r8d, xmm0                                           ; round to the nearest number
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 convert.asm
PS> gcc convert.obj -o convert.exe
PS> .\convert.exe
cut 3, rounded 4
```

What about 2.5? It lies exactly between 2 and 3. The processor takes the **even** one, so 2. And 3.5 becomes 4. Why? If one always rounds up in the middle, long sums get a little too large. This way it evens out.

> **Look deeper**
>
> Cutting goes toward zero: 1.7 becomes 1, and −0.3 becomes 0. In a game that is a famous trap. A map with squares has square 0 from 0 to 1. A player at −0.3 is in square −1, but the cut says 0. For maps you need *floor*, always down. SSE 4.1 has the instruction `roundss` for that.

### `cvtsi2ss`: *convert integer to float*

Turns a whole number into a float. Read the 2 as “to”: *convert signed integer to scalar single*.

**Flags it changes:** none.

In memory:

```nasm
Half:
  dd        0.5                                                 ; one half
```

**`WEEK060/steps/cvtsi2ss.asm`**

```nasm
  mov       eax, 7                                              ; load a whole number
  cvtsi2ss  xmm0, eax                                           ; make a float
  addss     xmm0, [Half]                                        ; now there is a place for a half
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**             | **What it does**                                             |
| -------- | -------------------- | ------------------------------------------------------------ |
| 21       | `Half:`              | A name for the memory that follows. In the code, `Half` is the address of its first byte, and `[Half]` is what lies there. |
| 22       | `dd 0.5`             | It writes a number into memory. `dd` means 4 bytes for each number. |
| 39       | `.main_Steps:`       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 40       | `mov eax, 7`         | It puts the number 7 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 41       | `cvtsi2ss xmm0, eax` | It makes a float from the whole number: it takes the number in `eax` and puts the result into `xmm0`. No flag changes. |
| 42       | `addss xmm0, [Half]` | It adds the number in memory at the place that is called `Half` to `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 43       | `ret`                | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 60 cvtsi2ss
```

|          |                      |           |            |                           |
| -------- | -------------------- | --------- | ---------- | ------------------------- |
| **Step** | **Instruction**      | **`eax`** | **`xmm0`** | **`xmm0`**<br>bits in hex |
|          | at `main`            | `?`       | `?`        | `?`                       |
| 1        | `mov eax, 7`         | `7`       | `?`        | `?`                       |
| 2        | `cvtsi2ss xmm0, eax` | `7`       | `7`        | `0x40E00000`              |
| 3        | `addss xmm0, [Half]` | `7`       | `7.5`      | `0x40F00000`              |

Step 2 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff636e91455 <main+5>:  cvtsi2ss xmm0,eax
(gdb) print $xmm0.v4_float
$1 = {0, 0, 0, 0}
(gdb) stepi

(gdb) print $xmm0.v4_float
$2 = {7, 0, 0, 0}
```

**Look:** The number is 7 both times, but the bits are different: `0x00000007` became `0x40E00000`. A `mov` would copy the bits, and then the number would be wrong.

**In a game:** The size of the window is a whole number. The 3D engine needs it as a float.

### `cvttss2si and cvtss2si`: *convert float to integer, cut off*

Turns a float into a whole number. The one with two t, `cvttss2si`, cuts off everything behind the point. The other one, `cvtss2si`, rounds to the nearest number.

**Flags it changes:** none.

In memory:

```nasm
Number:
  dd        2.75                                                ; above zero
Below:
  dd        -2.75                                               ; below zero
```

**`WEEK060/steps/cvttss2si.asm`**

```nasm
  movss     xmm0, [Number]                                      ; load 2.75
  cvttss2si eax, xmm0                                           ; cut off
  cvtss2si  ecx, xmm0                                           ; round
  movss     xmm0, [Below]                                       ; load -2.75
  cvttss2si eax, xmm0                                           ; cut off
  cvtss2si  ecx, xmm0                                           ; round
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**               | **What it does**                                             |
| -------- | ---------------------- | ------------------------------------------------------------ |
| 21       | `Number:`              | A name for the memory that follows. In the code, `Number` is the address of its first byte, and `[Number]` is what lies there. |
| 22       | `dd 2.75`              | It writes a number into memory. `dd` means 4 bytes for each number. |
| 23       | `Below:`               | A name for the memory that follows. In the code, `Below` is the address of its first byte, and `[Below]` is what lies there. |
| 24       | `dd -2.75`             | It writes a number into memory. `dd` means 4 bytes for each number. |
| 41       | `.main_Steps:`         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 42       | `movss xmm0, [Number]` | It reads a float (4 bytes) from the memory at the place that is called `Number` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 43       | `cvttss2si eax, xmm0`  | It makes a whole number from the float, with everything behind the point cut off: it takes the number in `xmm0` and puts the result into `eax`. No flag changes. |
| 44       | `cvtss2si ecx, xmm0`   | It makes a whole number from the float, rounded to the nearest one: it takes the number in `xmm0` and puts the result into `ecx`. No flag changes. |
| 45       | `movss xmm0, [Below]`  | It reads a float (4 bytes) from the memory at the place that is called `Below` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 46       | `cvttss2si eax, xmm0`  | It makes a whole number from the float, with everything behind the point cut off: it takes the number in `xmm0` and puts the result into `eax`. No flag changes. |
| 47       | `cvtss2si ecx, xmm0`   | It makes a whole number from the float, rounded to the nearest one: it takes the number in `xmm0` and puts the result into `ecx`. No flag changes. |
| 48       | `ret`                  | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 60 cvttss2si
```

| **Step** | **Instruction**        | **`xmm0`** | **`eax`** | **`ecx`** |
| -------- | ---------------------- | ---------- | --------- | --------- |
|          | at `main`              | `?`        | `?`       | `?`       |
| 1        | `movss xmm0, [Number]` | `2.75`     | `?`       | `?`       |
| 2        | `cvttss2si eax, xmm0`  | `2.75`     | `2`       | `?`       |
| 3        | `cvtss2si ecx, xmm0`   | `2.75`     | `2`       | `3`       |
| 4        | `movss xmm0, [Below]`  | `-2.75`    | `2`       | `3`       |
| 5        | `cvttss2si eax, xmm0`  | `-2.75`    | `-2`      | `3`       |
| 6        | `cvtss2si ecx, xmm0`   | `-2.75`    | `-2`      | `-3`      |

Step 2 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff6bb0b1458 <main+8>:  cvttss2si eax,xmm0
(gdb) info registers eax
eax            0xbb0b7170          -1156877968
(gdb) stepi

(gdb) info registers eax
eax            0x2                 2
```

**Look:** 2.75 becomes 2 with the first one and 3 with the second one. Below zero: −2 and −3. The second t stands for *truncate*, to cut off.

**In a game:** A pixel has no half. Before drawing, places become whole numbers.

### `cvtss2sd`: *convert single to double*

Turns a float with 32 bits into a double with 64 bits. The number stays the same.

**Flags it changes:** none.

In memory:

```nasm
Number:
  dd        0.75                                                ; a float
```

**`WEEK060/steps/cvtss2sd.asm`**

```nasm
  movss     xmm0, [Number]                                      ; load a float
  cvtss2sd  xmm1, xmm0                                          ; make a double
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**               | **What it does**                                             |
| -------- | ---------------------- | ------------------------------------------------------------ |
| 21       | `Number:`              | A name for the memory that follows. In the code, `Number` is the address of its first byte, and `[Number]` is what lies there. |
| 22       | `dd 0.75`              | It writes a number into memory. `dd` means 4 bytes for each number. |
| 39       | `.main_Steps:`         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 40       | `movss xmm0, [Number]` | It reads a float (4 bytes) from the memory at the place that is called `Number` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 41       | `cvtss2sd xmm1, xmm0`  | It makes a double from the float: it takes the number in `xmm0` and puts the result into `xmm1`. No flag changes. |
| 42       | `ret`                  | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 60 cvtss2sd
```

|          |                        |            |            |                           |
| -------- | ---------------------- | ---------- | ---------- | ------------------------- |
| **Step** | **Instruction**        | **`xmm0`** | **`xmm1`** | **`xmm0`**<br>bits in hex |
|          | at `main`              | `?`        | `?`        | `?`                       |
| 1        | `movss xmm0, [Number]` | `0.75`     | `?`        | `0x3F400000`              |
| 2        | `cvtss2sd xmm1, xmm0`  | `0.75`     | `0.75`     | `0x3F400000`              |

Step 2 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff78bf31458 <main+8>:  cvtss2sd xmm1,xmm0
(gdb) print $xmm1.v2_double[0]
$1 = 1.9104028324215891e+137
(gdb) stepi

(gdb) print $xmm1.v2_double[0]
$2 = 0.75
```

**Look:** Nothing gets more exact. If digits were missing before, they are still missing. The double only has room for more.

**In a game:** `printf` wants doubles. So this one stands in front of every call that shows a float.

### movsd, mulsd and cvttsd2si: *move scalar double*

The same family once more, for doubles. The last letter says it: `movsd`, `mulsd`, `cvttsd2si` with a `d`, `movss`, `mulss`, `cvttss2si` with an `s`.

**Flags it changes:** none.

In memory:

```nasm
Number:
  dq        1.5                                                 ; a double has eight bytes
```

**`WEEK060/steps/movsd.asm`**

```nasm
  movsd     xmm0, [Number]                                      ; load a double
  mulsd     xmm0, [Number]                                      ; multiply doubles
  cvttsd2si eax, xmm0                                           ; cut off and make it whole
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**               | **What it does**                                             |
| -------- | ---------------------- | ------------------------------------------------------------ |
| 21       | `Number:`              | A name for the memory that follows. In the code, `Number` is the address of its first byte, and `[Number]` is what lies there. |
| 22       | `dq 1.5`               | It writes a number into memory. `dq` means 8 bytes for each number. |
| 39       | `.main_Steps:`         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 40       | `movsd xmm0, [Number]` | It reads a double (8 bytes) from the memory at the place that is called `Number` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 41       | `mulsd xmm0, [Number]` | It multiplies `xmm0` by the number in memory at the place that is called `Number`. These are doubles. The result stays in `xmm0`. No flag changes. |
| 42       | `cvttsd2si eax, xmm0`  | It makes a whole number from the double, with everything behind the point cut off: it takes the number in `xmm0` and puts the result into `eax`. No flag changes. |
| 43       | `ret`                  | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 60 movsd
```

| **Step** | **Instruction**        | **`xmm0`** | **`eax`** |
| -------- | ---------------------- | ---------- | --------- |
|          | at `main`              | `?`        | `?`       |
| 1        | `movsd xmm0, [Number]` | `1.5`      | `?`       |
| 2        | `mulsd xmm0, [Number]` | `2.25`     | `?`       |
| 3        | `cvttsd2si eax, xmm0`  | `2.25`     | `2`       |

Step 2 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff7a5f51458 <main+8>:  mulsd  xmm0,QWORD PTR [rip+0x1ba0]        # 0x7ff7a5f53000 <__data_start__>
(gdb) print $xmm0.v2_double
$1 = {1.5, 0}
(gdb) stepi

(gdb) print $xmm0.v2_double
$2 = {2.25, 0}
```

**Look:** 1.5 × 1.5 = 2.25, and without the part behind the point it is 2. Mixing both families is a common mistake. Then the number is nonsense, and no message appears.

**In a game:** Clocks count seconds as doubles, because a float would soon be too coarse.

### `movq`: *move quadword*

Copies 64 bits between an `xmm` register and a general one. It copies **bits** and converts nothing.

**Flags it changes:** none.

In memory:

```nasm
Number:
  dd        1.0                                                 ; a float
```

**`WEEK060/steps/movq.asm`**

```nasm
  movss     xmm0, [Number]                                      ; load a float
  movq      rax, xmm0                                           ; copy the bits
  mov       ecx, 0x40000000                                     ; the bits of 2.0
  movq      xmm1, rcx                                           ; copy them back
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**               | **What it does**                                             |
| -------- | ---------------------- | ------------------------------------------------------------ |
| 21       | `Number:`              | A name for the memory that follows. In the code, `Number` is the address of its first byte, and `[Number]` is what lies there. |
| 22       | `dd 1.0`               | It writes a number into memory. `dd` means 4 bytes for each number. |
| 39       | `.main_Steps:`         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 40       | `movss xmm0, [Number]` | It reads a float (4 bytes) from the memory at the place that is called `Number` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 41       | `movq rax, xmm0`       | It copies 64 bits from `xmm0` into `rax`, just as they are. Nothing is converted. No flag changes. |
| 42       | `mov ecx, 0x40000000`  | It puts the number `0x40000000` (1073741824) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 43       | `movq xmm1, rcx`       | It copies 64 bits from `rcx` into `xmm1`, just as they are. Nothing is converted. No flag changes. |
| 44       | `ret`                  | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 60 movq
```

|          |                        |            |                      |            |
| -------- | ---------------------- | ---------- | -------------------- | ---------- |
| **Step** | **Instruction**        | **`xmm0`** | **`rax`**<br>hex     | **`xmm1`** |
|          | at `main`              | `?`        | `?`                  | `?`        |
| 1        | `movss xmm0, [Number]` | `1`        | `?`                  | `?`        |
| 2        | `movq rax, xmm0`       | `1`        | `0x000000003F800000` | `?`        |
| 3        | `mov ecx, 0x40000000`  | `1`        | `0x000000003F800000` | `?`        |
| 4        | `movq xmm1, rcx`       | `1`        | `0x000000003F800000` | `2`        |

Step 2 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff7bb031458 <main+8>:  movq   rax,xmm0
(gdb) info registers rax
rax            0x7ff7bb037170      140701971214704
(gdb) stepi

(gdb) info registers rax
rax            0x3f800000          1065353216
```

**Look:** 1.0 as a float has the bits `0x3F800000`, and that is what `rax` gets. It is not 1! And the other way: the bits `0x40000000` are the float 2.0.

**In a game:** On Windows `printf` wants every float in both kinds of registers.

---

## Part 4: The code of this lesson

**`WEEK060/divide.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Width:
  dd        7.5                                                 ; width of a room
Height:
  dd        2.0                                                 ; height of a room
Text:
  db        "%.2f times %.2f is %.2f", 10, 0                    ; first line
Text_Root:
  db        "the root of %.2f is %.4f", 10, 0                   ; second line

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Area:
  resd      1                                                   ; the product
Root:
  resd      1                                                   ; the square root

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Multiplies and calculates a square root.
;
; @details printf only takes numbers with 64 bits.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  movss     xmm0, [Width]                                       ; load the first number
  mulss     xmm0, [Height]                                      ; multiply by the second one
  movss     [Area], xmm0                                        ; keep the product
  cvtss2sd  xmm1, [Width]                                       ; load the width
  movq      rdx, xmm1                                           ; Windows wants a copy
  cvtss2sd  xmm2, [Height]                                      ; load the height
  movq      r8, xmm2                                            ; Windows wants a copy
  cvtss2sd  xmm3, [Area]                                        ; load the product
  movq      r9, xmm3                                            ; Windows wants a copy
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
  sqrtss    xmm0, [Area]                                        ; calculate the square root
  movss     [Root], xmm0                                        ; keep it
  cvtss2sd  xmm1, [Area]                                        ; load the product
  movq      rdx, xmm1                                           ; Windows wants a copy
  cvtss2sd  xmm2, [Root]                                        ; load the root
  movq      r8, xmm2                                            ; Windows wants a copy
  lea       rcx, [Text_Root]                                    ; load address of the line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

> **Try it**
>
> 1. Show the bits of 0.5, 0.25 and 3.0 with `bits`. Which part changes between 0.5 and 0.25?
> 2. Take 0.125 in place of 0.1 in `tenth`, and compare with 1.25. Are they equal now? Why?
> 3. What do you see if you divide 1.0 by 0.0 with `divss`?

---

## Part 5: Common mistakes

- **The point is missing.** `dd 2` in place of `dd 2.0`. The number is nearly 0 then.
- **A whole number is used as a float.** First `cvtsi2ss`, then calculate.
- **`jl` after `ucomiss`.** Use `jb`.
- **The copy for `printf` is missing.** It then shows a wrong number, often `0.00`.
- **`addsd` and `addss` are mixed.** One takes 64 bits, the other 32. The result is garbage.

See every line of the programs of this chapter at work in [WEEK060a.md](WEEK060a.md).

---

## Part 6: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Halves and quarters

Write as decimal numbers: `0.1`, `0.01`, `11.11`, `1.001` (all in binary). Then write 6.5 and 0.375 in binary.

### 2. Build a float

Find sign, exponent and fraction of 1.5, of −4.0 and of 0.5. Write each one in hex, too. Check yourself with the program `bits`.

### 3. Read a float

A dword in memory is `40A00000`. What number is that? Hint: write it in binary and cut it into 1, 8 and 23 bits.

### 4. Put the lines in order

The place is the start plus speed times time. What comes out if you change places of the last two lines of the right solution?

```nasm
[  ]  addss     xmm0, [Start]
[  ]  movss     xmm0, [Speed]
[  ]  mulss     xmm0, [Time]
```

The speed is 2.5, the time is 4.0 and the start is 1.0.

### 5. Be the repair shop

1.5 and 3 should make 4.5, but the program shows 1.50. In `.data` stands `Bonus: dd 1.5` and `Lives: dd 3`. What does the processor see in the four bytes of `Lives`? Repair the **instructions**. The data must stay, because lives are whole numbers.

**`WEEK060/broken.asm`**

```nasm
  movss     xmm0, [Bonus]                                       ; load the bonus
  addss     xmm0, [Lives]                                       ; add the lives
```

### 6. The average

Four laps took 12.5, 11.0, 14.5 and 12.0 seconds. Calculate the average in `average.asm`. The number of laps stands in memory as a whole number.

### 7. The straight way

The player stands at (1, 2), the enemy at (4, 6). How far is it through the air? The rule of Pythagoras: multiply the way to the side by itself, multiply the way up by itself, add both, and take the square root. Write the function `Distance` in `far.asm`. Calculate it by hand first.

### 8. For the game

A stone falls from a height of 2 meters. Games calculate this in small steps. In every step of 0.1 seconds the speed grows by 9.81 × 0.1, and then the height shrinks by speed × 0.1. Write `fall.asm`, show the height after each step and stop when the stone is on the ground. Every jump, every thrown bomb and every falling item works like this.

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 7: Review

1. What is the third place behind the point worth in binary?
2. Which three parts does a float have?
3. Why is 0.1 not exact?
4. What do you use in place of the question “are these floats equal”?
5. Which jump do you take after `ucomiss` for “smaller”?
6. What is the difference between `cvttss2si` and `cvtss2si`?
7. *Chapter 21:* How do you get only the lowest 23 bits of a number?
8. *Chapter 27:* What does volatile mean?
9. *Chapter 19:* How many bytes does `dd 1.5` need?

---

## Part 8: The Programs of This Week

All programs of this chapter lie in the folder `WEEK060`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK060
```

| Program | What it does |
| --- | --- |
| [average.asm](average.asm) | Solution: the average of a list. *(solution of an exercise)* |
| [bits.asm](bits.asm) | Cuts three numbers with a point into their parts. |
| [broken.asm](broken.asm) | Exercise: this program has a mistake. Find it. |
| [convert.asm](convert.asm) | From whole numbers to floats and back. |
| [divide.asm](divide.asm) | Calculates with numbers that have a point. |
| [fall.asm](fall.asm) | Solution: a stone falls from two meters. *(solution of an exercise)* |
| [far.asm](far.asm) | Solution: the straight way between two points. *(solution of an exercise)* |
| [fixed.asm](fixed.asm) | Solution: the repaired program. *(solution of an exercise)* |
| [order.asm](order.asm) | Exercise: the lines of this program are mixed in the book. *(solution of an exercise)* |
| [tenth.asm](tenth.asm) | Adds one tenth ten times. |

Build a program and run it like this:

```powershell
PS> nasm -f win64 average.asm
PS> gcc average.obj -o average.exe
PS> .\average.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK060a.md](WEEK060a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [43-floats.pdf](../textbook/steps/43-floats.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. Floats live in `xmm0` to `xmm15`.
2. `addss` is for a float, `addsd` for a double.
3. Never ask whether two floats are exactly equal.
4. `cvttss2si` cuts off, `cvtss2si` rounds.

---

## Glossary

|                  |                                                        |
| ---------------- | ------------------------------------------------------ |
| **float**        | A number with a point in 32 bits.                      |
| **double**       | A number with a point in 64 bits.                      |
| **exponent**     | The part that says how far the point moves.            |
| **fraction**     | The digits behind the point.                           |
| **NaN**          | Not a number. The answer to an impossible calculation. |
| **xmm register** | One of 16 registers with 128 bits.                     |

---

## Additional Resources

- [Slides of this week](WEEK060-SLIDES.pdf)
- [Every step in GDB](WEEK060a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/43-floats.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 59](../WEEK059/WEEK059.md) | [All weeks](../README.md#syllabus) | [Week 61](../WEEK061/WEEK061.md)
