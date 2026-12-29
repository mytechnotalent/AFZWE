# Week 61: SSE: Four Numbers at Once and Alignment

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

- Add four numbers with one instruction
- Put data in memory so that the processor likes it
- Make a picture brighter without a single jump
- Measure how much faster your program became

This week belongs to **Chapter 44: Many numbers at once: SSE** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the first half of the chapter.

## Review from Week 60

Last week was about *Floating-Point Numbers: xmm Registers, Rounding and Converting*. You should be able to explain these sentences in your own words:

- Floats live in `xmm0` to `xmm15`
- `addss` is for a float, `addsd` for a double
- Never ask whether two floats are exactly equal
- `cvttss2si` cuts off, `cvtss2si` rounds

---

An `xmm` register has 128 bits. In the last chapter we used 32 of them. What a waste! In this chapter we fill it: **four floats next to each other**, and one instruction calculates with all four at the same time.

---

## Part 1: Four lanes

Think of a road with four lanes. One car on each lane, and all four drive through the gate at the same moment. The idea has the name SIMD, *single instruction, multiple data*. On our processors it is called SSE.

![Figure](img/WEEK061-FIG01.svg)

*`addps` adds four pairs. The lanes never touch each other.*

**`WEEK061/four.asm`**

```nasm
  movaps    xmm0, [Left]                                        ; load four numbers at once
  addps     xmm0, [Right]                                       ; add four numbers at once
  movaps    [Sum], xmm0                                         ; store four numbers at once
```

Only the last two letters are new. `ss` was *scalar single*, one number. `ps` is *packed single*, four floats packed into one register.

**`WEEK061/four.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen
extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
  align     16                                                  ; begin at a multiple of 16
Left:
  dd        1.0, 2.0, 3.0, 4.0                                  ; four numbers
Right:
  dd        10.0, 20.0, 30.0, 40.0                              ; four more
Form:
  db        "%.0f ", 0                                          ; one number

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
  alignb    16                                                  ; begin at a multiple of 16
Sum:
  resd      4                                                   ; room for four results

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Adds and shows the four results.
;
; @details One register holds four floats with 32 bits each.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  movaps    xmm0, [Left]                                        ; load four numbers at once
  addps     xmm0, [Right]                                       ; add four numbers at once
  movaps    [Sum], xmm0                                         ; store four numbers at once
  xor       ebx, ebx                                            ; begin with number 0
.main_Next:
  lea       rax, [Sum]                                          ; load address of the results
  cvtss2sd  xmm1, dword [rax+rbx*4]                             ; load one result
  movq      rdx, xmm1                                           ; Windows wants a copy
  lea       rcx, [Form]                                         ; load address of the line
  call      printf                                              ; show it
  inc       ebx                                                 ; go to the next one
  cmp       ebx, 4                                              ; compare with the count
  jl        .main_Next                                          ; repeat for all
  mov       ecx, 10                                             ; load the letter
  call      putchar                                             ; end the line
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 four.asm
PS> gcc four.obj -o four.exe
PS> .\four.exe
11 22 33 44 
```

| **Instruction**                    | **Lanes** | **What it does in every lane**      |
| ---------------------------------- | --------- | ----------------------------------- |
| `addps`, `subps`, `mulps`, `divps` | 4 floats  | calculates                          |
| `sqrtps`                           | 4 floats  | takes the root                      |
| `minps`, `maxps`                   | 4 floats  | keeps the smaller or the larger one |
| `paddd`, `psubd`                   | 4 dwords  | adds or subtracts whole numbers     |
| `paddb`                            | 16 bytes  | adds bytes                          |
| `paddusb`                          | 16 bytes  | adds bytes and stops at 255         |

The register itself doesn’t know what is in it. 128 bits are 128 bits. **The instruction decides** if they are four floats, four dwords or sixteen bytes. You met this idea in chapter 16: the bits are only bits.

### `movaps and movups`: *move aligned packed single*

Copies four floats at once. `movaps` needs an address that is a multiple of 16. `movups` takes any address. The `u` stands for *unaligned*.

**Flags it changes:** none.

In memory:

```nasm
  align     16                                                  ; movaps needs a multiple of 16
Left:
  dd        1.0, 2.0, 3.0, 4.0                                  ; four floats
Right:
  dd        10.0, 20.0, 30.0, 40.0                              ; four more
```

**`WEEK061/steps/movaps.asm`**

```nasm
  movaps    xmm0, [Left]                                        ; load four floats
  movups    xmm1, [Left+4]                                      ; load from any address
  movaps    xmm2, xmm0                                          ; copy all four
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                    | **What it does**                                             |
| -------- | --------------------------- | ------------------------------------------------------------ |
| 21       | `align 16`                  | It leaves bytes empty until the address is divisible by 16.  |
| 22       | `Left:`                     | A name for the memory that follows. In the code, `Left` is the address of its first byte, and `[Left]` is what lies there. |
| 23       | `dd 1.0, 2.0, 3.0, 4.0`     | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 24       | `Right:`                    | A name for the memory that follows. In the code, `Right` is the address of its first byte, and `[Right]` is what lies there. |
| 25       | `dd 10.0, 20.0, 30.0, 40.0` | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 42       | `.main_Steps:`              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 43       | `movaps xmm0, [Left]`       | It copies four floats (16 bytes) from the memory at the place that is called `Left` into `xmm0`. The address must be divisible by 16, or the program crashes. No flag changes. |
| 44       | `movups xmm1, [Left+4]`     | It copies four floats (16 bytes) from the memory at the address of `Left` plus 4 into `xmm1`. The address may be any address. No flag changes. |
| 45       | `movaps xmm2, xmm0`         | It copies four floats (16 bytes) from `xmm0` into `xmm2`. No flag changes. |
| 46       | `ret`                       | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 61 movaps
```

| **Step** | **Instruction**         | **`xmm0`** | **`xmm1`** | **`xmm2`** |
| -------- | ----------------------- | ---------- | ---------- | ---------- |
|          | at `main`               | `?`        | `?`        | `?`        |
| 1        | `movaps xmm0, [Left]`   | `1 2 3 4`  | `?`        | `?`        |
| 2        | `movups xmm1, [Left+4]` | `1 2 3 4`  | `2 3 4 10` | `?`        |
| 3        | `movaps xmm2, xmm0`     | `1 2 3 4`  | `2 3 4 10` | `1 2 3 4`  |

Step 1 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff61e8b1450 <main>:  movaps xmm0,XMMWORD PTR [rip+0x1ba9]        # 0x7ff61e8b3000 <__data_start__>
(gdb) print $xmm0.v4_float
$1 = {0, 0, 0, 0}
(gdb) stepi

(gdb) print $xmm0.v4_float
$2 = {1, 2, 3, 4}
```

**Look:** All four numbers arrive in one step. `movups` begins 4 bytes later, so it gets the 2, 3 and 4, and then the first number of the next line.

**In a game:** Loading a place with x, y and z in one step.

### `addps`: *add packed single*

Adds four floats to four floats. Lane by lane, and no lane knows its neighbor.

**Flags it changes:** none.

In memory:

```nasm
  align     16                                                  ; movaps needs a multiple of 16
Left:
  dd        1.0, 2.0, 3.0, 4.0                                  ; four floats
Right:
  dd        10.0, 20.0, 30.0, 40.0                              ; four more
```

**`WEEK061/steps/addps.asm`**

```nasm
  movaps    xmm0, [Left]                                        ; load four floats
  movaps    xmm1, [Right]                                       ; load four more
  addps     xmm0, xmm1                                          ; all at once
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                    | **What it does**                                             |
| -------- | --------------------------- | ------------------------------------------------------------ |
| 21       | `align 16`                  | It leaves bytes empty until the address is divisible by 16.  |
| 22       | `Left:`                     | A name for the memory that follows. In the code, `Left` is the address of its first byte, and `[Left]` is what lies there. |
| 23       | `dd 1.0, 2.0, 3.0, 4.0`     | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 24       | `Right:`                    | A name for the memory that follows. In the code, `Right` is the address of its first byte, and `[Right]` is what lies there. |
| 25       | `dd 10.0, 20.0, 30.0, 40.0` | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 42       | `.main_Steps:`              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 43       | `movaps xmm0, [Left]`       | It copies four floats (16 bytes) from the memory at the place that is called `Left` into `xmm0`. The address must be divisible by 16, or the program crashes. No flag changes. |
| 44       | `movaps xmm1, [Right]`      | It copies four floats (16 bytes) from the memory at the place that is called `Right` into `xmm1`. The address must be divisible by 16, or the program crashes. No flag changes. |
| 45       | `addps xmm0, xmm1`          | It adds the number in `xmm1` to `xmm0`. These are four pairs of floats at once. The result stays in `xmm0`. No flag changes. |
| 46       | `ret`                       | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 61 addps
```

| **Step** | **Instruction**        | **`xmm0`**    | **`xmm1`**    |
| -------- | ---------------------- | ------------- | ------------- |
|          | at `main`              | `?`           | `?`           |
| 1        | `movaps xmm0, [Left]`  | `1 2 3 4`     | `?`           |
| 2        | `movaps xmm1, [Right]` | `1 2 3 4`     | `10 20 30 40` |
| 3        | `addps xmm0, xmm1`     | `11 22 33 44` | `10 20 30 40` |

Step 3 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff7af98145e <main+14>:  addps  xmm0,xmm1
(gdb) print $xmm0.v4_float
$1 = {1, 2, 3, 4}
(gdb) stepi

(gdb) print $xmm0.v4_float
$2 = {11, 22, 33, 44}
```

**Look:** 1 + 10, 2 + 20, 3 + 30, 4 + 40. Four additions in the time of one.

**In a game:** A thousand sparks that all fall a little.

---

## Part 2: The address must fit

Four floats have 16 bytes. The instruction `movaps` loads them in one go, and it has a rule: **the address must be a multiple of 16**. The *a* stands for *aligned*. In hex you see it at once: the last digit must be 0. In `.data` the line `align 16` takes care of it. NASM puts empty bytes in front until the address fits. In `.bss` the same thing is called `alignb 16`.

> **Stop and predict**
>
> In front of four numbers stands one dword with their count. The list begins at `0x…04`. What does `movaps` do?

If the address doesn’t fit, the program crashes. For data whose address you don’t know, there is `movups`, *unaligned*. It takes every address. The same goes for whole numbers: `movdqa` is aligned, `movdqu` is not.

|               | **aligned** | **any address** |
| ------------- | ----------- | --------------- |
| four floats   | `movaps`    | `movups`        |
| whole numbers | `movdqa`    | `movdqu`        |

> **Watch out**
>
> `addps xmm0, [Right]` also reads 16 bytes from memory. So `Right` must be aligned, too. If it isn’t, load it with `movups` into a register first.

And here comes the reason for a rule that you learned in chapter 27. **Before each `call` the stack must be a multiple of 16.** Library functions store xmm registers on the stack with `movaps`. If `rsp` is wrong by 8, they crash. Not in your code, but deep in the code of somebody else.

---

## Part 3: A picture gets brighter

A point of a gray picture is a byte: 0 is black, 255 is white. To make the picture brighter, add 50 to every point. But 230 + 50 is 280, and a byte can’t hold this. With `add` the carry falls out and 24 is left. **The brightest point becomes nearly black.**

You could compare and jump for every point. But there is an instruction for exactly this case. `paddusb` adds 16 bytes and stops at 255. This is called saturation, like a sponge that can’t take more water.

**`WEEK061/bright.asm`**

```nasm
  movdqa    xmm0, [Points]                                      ; load 16 points at once
  paddusb   xmm0, [More]                                        ; add 50 to each of them
  movdqa    [Points], xmm0                                      ; store 16 points at once
```

**`WEEK061/bright.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen
extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
  align     16                                                  ; begin at a multiple of 16
Points:
  db        0, 20, 40, 60, 80, 100, 120, 140                    ; first 8 points
  db        160, 180, 200, 210, 220, 230, 240, 255              ; last 8 points
More:
  times     16 db 50                                            ; add 50 to every point
Form:
  db        "%d ", 0                                            ; one number

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Adds 50 to 16 bytes, and stops at 255.
;
; @details paddusb means: add bytes without a sign and saturate.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  movdqa    xmm0, [Points]                                      ; load 16 points at once
  paddusb   xmm0, [More]                                        ; add 50 to each of them
  movdqa    [Points], xmm0                                      ; store 16 points at once
  xor       ebx, ebx                                            ; begin with point 0
.main_Next:
  lea       rax, [Points]                                       ; load address of the points
  lea       rcx, [Form]                                         ; load address of the line
  movzx     edx, byte [rax+rbx]                                 ; load one point
  call      printf                                              ; show it
  inc       ebx                                                 ; go to the next one
  cmp       ebx, 16                                             ; compare with the count
  jl        .main_Next                                          ; repeat for all
  mov       ecx, 10                                             ; load the letter
  call      putchar                                             ; end the line
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 bright.asm
PS> gcc bright.obj -o bright.exe
PS> .\bright.exe
50 70 90 110 130 150 170 190 210 230 250 255 255 255 255 255 
```

Three instructions for 16 points, with no loop and no jump. The last five numbers are all 255, and nothing became dark.

### `mulps`: *multiply packed single*

Multiplies four floats by four floats.

**Flags it changes:** none.

In memory:

```nasm
  align     16                                                  ; movaps needs a multiple of 16
Left:
  dd        1.0, 2.0, 3.0, 4.0                                  ; four floats
Right:
  dd        10.0, 20.0, 30.0, 40.0                              ; four more
```

**`WEEK061/steps/mulps.asm`**

```nasm
  movaps    xmm0, [Left]                                        ; load four floats
  movaps    xmm1, [Right]                                       ; load four more
  mulps     xmm0, xmm1                                          ; all at once
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                    | **What it does**                                             |
| -------- | --------------------------- | ------------------------------------------------------------ |
| 21       | `align 16`                  | It leaves bytes empty until the address is divisible by 16.  |
| 22       | `Left:`                     | A name for the memory that follows. In the code, `Left` is the address of its first byte, and `[Left]` is what lies there. |
| 23       | `dd 1.0, 2.0, 3.0, 4.0`     | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 24       | `Right:`                    | A name for the memory that follows. In the code, `Right` is the address of its first byte, and `[Right]` is what lies there. |
| 25       | `dd 10.0, 20.0, 30.0, 40.0` | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 42       | `.main_Steps:`              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 43       | `movaps xmm0, [Left]`       | It copies four floats (16 bytes) from the memory at the place that is called `Left` into `xmm0`. The address must be divisible by 16, or the program crashes. No flag changes. |
| 44       | `movaps xmm1, [Right]`      | It copies four floats (16 bytes) from the memory at the place that is called `Right` into `xmm1`. The address must be divisible by 16, or the program crashes. No flag changes. |
| 45       | `mulps xmm0, xmm1`          | It multiplies `xmm0` by the number in `xmm1`. These are four pairs of floats at once. The result stays in `xmm0`. No flag changes. |
| 46       | `ret`                       | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 61 mulps
```

| **Step** | **Instruction**        | **`xmm0`**     | **`xmm1`**    |
| -------- | ---------------------- | -------------- | ------------- |
|          | at `main`              | `?`            | `?`           |
| 1        | `movaps xmm0, [Left]`  | `1 2 3 4`      | `?`           |
| 2        | `movaps xmm1, [Right]` | `1 2 3 4`      | `10 20 30 40` |
| 3        | `mulps xmm0, xmm1`     | `10 40 90 160` | `10 20 30 40` |

Step 3 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff7d830145e <main+14>:  mulps  xmm0,xmm1
(gdb) print $xmm0.v4_float
$1 = {1, 2, 3, 4}
(gdb) stepi

(gdb) print $xmm0.v4_float
$2 = {10, 40, 90, 160}
```

**Look:** 10, 40, 90, 160. The lanes stay apart.

**In a game:** Turning a point needs many products. Four at a time are done quickly.

### `maxps`: *maximum packed single*

Compares the lanes and keeps the larger number of each pair.

**Flags it changes:** none.

In memory:

```nasm
  align     16                                                  ; movaps needs a multiple of 16
Left:
  dd        9.0, 2.0, 7.0, 4.0                                  ; four floats
Right:
  dd        5.0, 6.0, 1.0, 8.0                                  ; four more
```

**`WEEK061/steps/maxps.asm`**

```nasm
  movaps    xmm0, [Left]                                        ; load four floats
  movaps    xmm1, [Right]                                       ; load four more
  maxps     xmm0, xmm1                                          ; all at once
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                | **What it does**                                             |
| -------- | ----------------------- | ------------------------------------------------------------ |
| 21       | `align 16`              | It leaves bytes empty until the address is divisible by 16.  |
| 22       | `Left:`                 | A name for the memory that follows. In the code, `Left` is the address of its first byte, and `[Left]` is what lies there. |
| 23       | `dd 9.0, 2.0, 7.0, 4.0` | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 24       | `Right:`                | A name for the memory that follows. In the code, `Right` is the address of its first byte, and `[Right]` is what lies there. |
| 25       | `dd 5.0, 6.0, 1.0, 8.0` | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 42       | `.main_Steps:`          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 43       | `movaps xmm0, [Left]`   | It copies four floats (16 bytes) from the memory at the place that is called `Left` into `xmm0`. The address must be divisible by 16, or the program crashes. No flag changes. |
| 44       | `movaps xmm1, [Right]`  | It copies four floats (16 bytes) from the memory at the place that is called `Right` into `xmm1`. The address must be divisible by 16, or the program crashes. No flag changes. |
| 45       | `maxps xmm0, xmm1`      | It compares the floats, all four pairs at once in `xmm0` with the number in `xmm1`, and keeps the larger one in `xmm0`. There is no jump. No flag changes. |
| 46       | `ret`                   | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 61 maxps
```

| **Step** | **Instruction**        | **`xmm0`** | **`xmm1`** |
| -------- | ---------------------- | ---------- | ---------- |
|          | at `main`              | `?`        | `?`        |
| 1        | `movaps xmm0, [Left]`  | `9 2 7 4`  | `?`        |
| 2        | `movaps xmm1, [Right]` | `9 2 7 4`  | `5 6 1 8`  |
| 3        | `maxps xmm0, xmm1`     | `9 6 7 8`  | `5 6 1 8`  |

Step 3 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff72777145e <main+14>:  maxps  xmm0,xmm1
(gdb) print $xmm0.v4_float
$1 = {9, 2, 7, 4}
(gdb) stepi

(gdb) print $xmm0.v4_float
$2 = {9, 6, 7, 8}
```

**Look:** Count the lanes from 0. In lanes 0 and 2 the left number wins, in lanes 1 and 3 the right one.

**In a game:** The highest point of a map, four numbers at a time.

### `haddps`: *horizontal add packed single*

Adds **neighbors**. The lower two results come from the first register, the upper two from the second one.

**Flags it changes:** none.

In memory:

```nasm
  align     16                                                  ; movaps needs a multiple of 16
Left:
  dd        1.0, 2.0, 3.0, 4.0                                  ; four floats
Right:
  dd        10.0, 20.0, 30.0, 40.0                              ; four more
```

**`WEEK061/steps/haddps.asm`**

```nasm
  movaps    xmm0, [Left]                                        ; load four floats
  movaps    xmm1, [Right]                                       ; load four more
  haddps    xmm0, xmm1                                          ; all at once
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                    | **What it does**                                             |
| -------- | --------------------------- | ------------------------------------------------------------ |
| 21       | `align 16`                  | It leaves bytes empty until the address is divisible by 16.  |
| 22       | `Left:`                     | A name for the memory that follows. In the code, `Left` is the address of its first byte, and `[Left]` is what lies there. |
| 23       | `dd 1.0, 2.0, 3.0, 4.0`     | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 24       | `Right:`                    | A name for the memory that follows. In the code, `Right` is the address of its first byte, and `[Right]` is what lies there. |
| 25       | `dd 10.0, 20.0, 30.0, 40.0` | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 42       | `.main_Steps:`              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 43       | `movaps xmm0, [Left]`       | It copies four floats (16 bytes) from the memory at the place that is called `Left` into `xmm0`. The address must be divisible by 16, or the program crashes. No flag changes. |
| 44       | `movaps xmm1, [Right]`      | It copies four floats (16 bytes) from the memory at the place that is called `Right` into `xmm1`. The address must be divisible by 16, or the program crashes. No flag changes. |
| 45       | `haddps xmm0, xmm1`         | It adds neighbors: the floats of `xmm0` in pairs, and the floats of `xmm1` in pairs. The four sums stay in `xmm0`. No flag changes. |
| 46       | `ret`                       | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 61 haddps
```

| **Step** | **Instruction**        | **`xmm0`**  | **`xmm1`**    |
| -------- | ---------------------- | ----------- | ------------- |
|          | at `main`              | `?`         | `?`           |
| 1        | `movaps xmm0, [Left]`  | `1 2 3 4`   | `?`           |
| 2        | `movaps xmm1, [Right]` | `1 2 3 4`   | `10 20 30 40` |
| 3        | `haddps xmm0, xmm1`    | `3 7 30 70` | `10 20 30 40` |

Step 3 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff7412c145e <main+14>:  haddps xmm0,xmm1
(gdb) print $xmm0.v4_float
$1 = {1, 2, 3, 4}
(gdb) stepi

(gdb) print $xmm0.v4_float
$2 = {3, 7, 30, 70}
```

**Look:** 1 + 2 = 3 and 3 + 4 = 7. Then 10 + 20 and 30 + 40. If you do it twice with the same register, all four numbers are added.

**In a game:** The end of a sum over many numbers.

### `movhlps`: *move high to low packed single*

Copies the upper two floats of the second register into the lower two places of the first one.

**Flags it changes:** none.

In memory:

```nasm
  align     16                                                  ; movaps needs a multiple of 16
Left:
  dd        1.0, 2.0, 3.0, 4.0                                  ; four floats
Right:
  dd        10.0, 20.0, 30.0, 40.0                              ; four more
```

**`WEEK061/steps/movhlps.asm`**

```nasm
  movaps    xmm0, [Left]                                        ; load four floats
  movaps    xmm1, [Right]                                       ; load four more
  movhlps   xmm0, xmm1                                          ; all at once
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                    | **What it does**                                             |
| -------- | --------------------------- | ------------------------------------------------------------ |
| 21       | `align 16`                  | It leaves bytes empty until the address is divisible by 16.  |
| 22       | `Left:`                     | A name for the memory that follows. In the code, `Left` is the address of its first byte, and `[Left]` is what lies there. |
| 23       | `dd 1.0, 2.0, 3.0, 4.0`     | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 24       | `Right:`                    | A name for the memory that follows. In the code, `Right` is the address of its first byte, and `[Right]` is what lies there. |
| 25       | `dd 10.0, 20.0, 30.0, 40.0` | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 42       | `.main_Steps:`              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 43       | `movaps xmm0, [Left]`       | It copies four floats (16 bytes) from the memory at the place that is called `Left` into `xmm0`. The address must be divisible by 16, or the program crashes. No flag changes. |
| 44       | `movaps xmm1, [Right]`      | It copies four floats (16 bytes) from the memory at the place that is called `Right` into `xmm1`. The address must be divisible by 16, or the program crashes. No flag changes. |
| 45       | `movhlps xmm0, xmm1`        | It copies the two upper floats of `xmm1` into the two lower places of `xmm0`. No flag changes. |
| 46       | `ret`                       | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 61 movhlps
```

| **Step** | **Instruction**        | **`xmm0`**  | **`xmm1`**    |
| -------- | ---------------------- | ----------- | ------------- |
|          | at `main`              | `?`         | `?`           |
| 1        | `movaps xmm0, [Left]`  | `1 2 3 4`   | `?`           |
| 2        | `movaps xmm1, [Right]` | `1 2 3 4`   | `10 20 30 40` |
| 3        | `movhlps xmm0, xmm1`   | `30 40 3 4` | `10 20 30 40` |

Step 3 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff7a6a3145e <main+14>:  movhlps xmm0,xmm1
(gdb) print $xmm0.v4_float
$1 = {1, 2, 3, 4}
(gdb) stepi

(gdb) print $xmm0.v4_float
$2 = {30, 40, 3, 4}
```

**Look:** 30 and 40 come down. The 3 and the 4 in `xmm0` stay where they were.

**In a game:** The first half of bringing four results together.

### `shufps`: *shuffle packed single*

Builds a new row from two registers. The last operand says which lanes to take, two bits for each. The lower two come from the first register, the upper two from the second one.

**Flags it changes:** none.

In memory:

```nasm
  align     16                                                  ; movaps needs a multiple of 16
Left:
  dd        1.0, 2.0, 3.0, 4.0                                  ; four floats
Right:
  dd        10.0, 20.0, 30.0, 40.0                              ; four more
```

**`WEEK061/steps/shufps.asm`**

```nasm
  movaps    xmm0, [Left]                                        ; load four floats
  movaps    xmm1, [Right]                                       ; load four more
  shufps    xmm0, xmm1, 0b00011011                              ; all at once
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                        | **What it does**                                             |
| -------- | ------------------------------- | ------------------------------------------------------------ |
| 21       | `align 16`                      | It leaves bytes empty until the address is divisible by 16.  |
| 22       | `Left:`                         | A name for the memory that follows. In the code, `Left` is the address of its first byte, and `[Left]` is what lies there. |
| 23       | `dd 1.0, 2.0, 3.0, 4.0`         | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 24       | `Right:`                        | A name for the memory that follows. In the code, `Right` is the address of its first byte, and `[Right]` is what lies there. |
| 25       | `dd 10.0, 20.0, 30.0, 40.0`     | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 42       | `.main_Steps:`                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 43       | `movaps xmm0, [Left]`           | It copies four floats (16 bytes) from the memory at the place that is called `Left` into `xmm0`. The address must be divisible by 16, or the program crashes. No flag changes. |
| 44       | `movaps xmm1, [Right]`          | It copies four floats (16 bytes) from the memory at the place that is called `Right` into `xmm1`. The address must be divisible by 16, or the program crashes. No flag changes. |
| 45       | `shufps xmm0, xmm1, 0b00011011` | It builds a new order of floats in `xmm0`: two from `xmm0` and two from `xmm1`. The number 0b00011011 says which ones. No flag changes. |
| 46       | `ret`                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 61 shufps
```

| **Step** | **Instruction**                 | **`xmm0`**  | **`xmm1`**    |
| -------- | ------------------------------- | ----------- | ------------- |
|          | at `main`                       | `?`         | `?`           |
| 1        | `movaps xmm0, [Left]`           | `1 2 3 4`   | `?`           |
| 2        | `movaps xmm1, [Right]`          | `1 2 3 4`   | `10 20 30 40` |
| 3        | `shufps xmm0, xmm1, 0b00011011` | `4 3 20 10` | `10 20 30 40` |

Step 3 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff6cf66145e <main+14>:  shufps xmm0,xmm1,0x1b
(gdb) print $xmm0.v4_float
$1 = {1, 2, 3, 4}
(gdb) stepi

(gdb) print $xmm0.v4_float
$2 = {4, 3, 20, 10}
```

**Look:** The lanes are counted from 0. The mask is `00 01 10 11`, read from the right: lane 3 and lane 2 of `xmm0`, then lane 1 and lane 0 of `xmm1`. So 4, 3, 20, 10.

**In a game:** Bringing one number into all four lanes, or turning their order around.

### `movlps`: *move low packed single*

Copies only the lower two floats of a register, here into memory. Its partner `movhps` does the same with the upper two.

**Flags it changes:** none.

In memory:

```nasm
  align     16                                                  ; movaps needs a multiple of 16
Left:
  dd        1.0, 2.0, 3.0, 4.0                                  ; four floats
Place:
  dd        0.0, 0.0, 0.0, 0.0                                  ; room for four floats
```

**`WEEK061/steps/movlps.asm`**

```nasm
  movaps    xmm0, [Left]                                        ; load four floats
  movlps    [Place], xmm0                                       ; store only the lower two
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                | **What it does**                                             |
| -------- | ----------------------- | ------------------------------------------------------------ |
| 21       | `align 16`              | It leaves bytes empty until the address is divisible by 16.  |
| 22       | `Left:`                 | A name for the memory that follows. In the code, `Left` is the address of its first byte, and `[Left]` is what lies there. |
| 23       | `dd 1.0, 2.0, 3.0, 4.0` | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 24       | `Place:`                | A name for the memory that follows. In the code, `Place` is the address of its first byte, and `[Place]` is what lies there. |
| 25       | `dd 0.0, 0.0, 0.0, 0.0` | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 42       | `.main_Steps:`          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 43       | `movaps xmm0, [Left]`   | It copies four floats (16 bytes) from the memory at the place that is called `Left` into `xmm0`. The address must be divisible by 16, or the program crashes. No flag changes. |
| 44       | `movlps [Place], xmm0`  | It copies the two lower floats of `xmm0` into the memory at the place that is called `Place`. No flag changes. |
| 45       | `ret`                   | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 61 movlps
```

| **Step** | **Instruction**        | **`xmm0`** | **`[Place]`** | **`[Place+4]`** | **`[Place+8]`** |
| -------- | ---------------------- | ---------- | ------------- | --------------- | --------------- |
|          | at `main`              | `?`        | `0`           | `0`             | `0`             |
| 1        | `movaps xmm0, [Left]`  | `1 2 3 4`  | `0`           | `0`             | `0`             |
| 2        | `movlps [Place], xmm0` | `1 2 3 4`  | `1`           | `2`             | `0`             |

Step 2 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff732131457 <main+7>:  movlps QWORD PTR [rip+0x1bb2],xmm0        # 0x7ff732133010 <Place>
(gdb) x/3fw &Place
0x7ff732133010 <Place>:  0  0  0
(gdb) stepi

(gdb) x/3fw &Place
0x7ff732133010 <Place>:  1  2  0
```

**Look:** 1 and 2 arrive in `Place` and `Place+4`. `Place+8` still holds 0, because the other two floats stay in the register.

**In a game:** Storing a point with x and y, for example the position of the mouse.

### movdqa, movdqu and paddd: *move aligned double quadword*

The same for whole numbers. `movdqa` needs an address that fits, `movdqu` does not. `paddd` adds four dwords, each in its own lane.

**Flags it changes:** none.

In memory:

```nasm
  align     16                                                  ; movdqa needs a multiple of 16
Left:
  dd        1, 2, 3, 4                                          ; four whole numbers
Right:
  dd        10, 20, 30, 40                                      ; four more
```

**`WEEK061/steps/movdqa.asm`**

```nasm
  movdqa    xmm0, [Left]                                        ; load four whole numbers
  movdqu    xmm1, [Right]                                       ; load four more from any address
  paddd     xmm0, xmm1                                          ; add four dwords
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**               | **What it does**                                             |
| -------- | ---------------------- | ------------------------------------------------------------ |
| 21       | `align 16`             | It leaves bytes empty until the address is divisible by 16.  |
| 22       | `Left:`                | A name for the memory that follows. In the code, `Left` is the address of its first byte, and `[Left]` is what lies there. |
| 23       | `dd 1, 2, 3, 4`        | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 24       | `Right:`               | A name for the memory that follows. In the code, `Right` is the address of its first byte, and `[Right]` is what lies there. |
| 25       | `dd 10, 20, 30, 40`    | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 42       | `.main_Steps:`         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 43       | `movdqa xmm0, [Left]`  | It copies 16 bytes from the memory at the place that is called `Left` into `xmm0`. The address must be divisible by 16, or the program crashes. No flag changes. |
| 44       | `movdqu xmm1, [Right]` | It copies 16 bytes from the memory at the place that is called `Right` into `xmm1`. The address may be any address. No flag changes. |
| 45       | `paddd xmm0, xmm1`     | It adds four whole numbers of 4 bytes to the four in `xmm0`, all at once: the number in `xmm1`. No flag changes. |
| 46       | `ret`                  | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 61 movdqa
```

| **Step** | **Instruction**        | **`xmm0`**    | **`xmm1`**    |
| -------- | ---------------------- | ------------- | ------------- |
|          | at `main`              | `?`           | `?`           |
| 1        | `movdqa xmm0, [Left]`  | `1 2 3 4`     | `?`           |
| 2        | `movdqu xmm1, [Right]` | `1 2 3 4`     | `10 20 30 40` |
| 3        | `paddd xmm0, xmm1`     | `11 22 33 44` | `10 20 30 40` |

Step 3 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff694d21460 <main+16>:  paddd  xmm0,xmm1
(gdb) print $xmm0.v4_int32
$1 = {1, 2, 3, 4}
(gdb) stepi

(gdb) print $xmm0.v4_int32
$2 = {11, 22, 33, 44}
```

**Look:** Four sums at once: 11, 22, 33 and 44. The names begin with `p` for *packed*, and the last `d` stands for dword.

**In a game:** Moving a whole block of memory, 16 bytes per step.

### `paddusb`: *add packed unsigned bytes, saturated*

Adds 16 bytes at once. And it does something new: if a sum is larger than 255, it stays at 255. That is called *saturated*.

**Flags it changes:** none.

In memory:

```nasm
Pixel:
  db        100, 230, 0, 255, 0, 0, 0, 0                        ; 16 bytes
  db        0, 0, 0, 0, 0, 0, 0, 0                              ; the other half
Light:
  db        50, 50, 50, 50, 0, 0, 0, 0                          ; 16 more
  db        0, 0, 0, 0, 0, 0, 0, 0                              ; the other half
```

**`WEEK061/steps/paddusb.asm`**

```nasm
  movdqu    xmm0, [Pixel]                                       ; load four colors
  movdqu    xmm1, [Light]                                       ; load how much to add
  paddusb   xmm0, xmm1                                          ; add 16 bytes at once
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                          | **What it does**                                             |
| -------- | --------------------------------- | ------------------------------------------------------------ |
| 21       | `Pixel:`                          | A name for the memory that follows. In the code, `Pixel` is the address of its first byte, and `[Pixel]` is what lies there. |
| 22       | `db 100, 230, 0, 255, 0, 0, 0, 0` | It writes 8 numbers into memory. `db` means 1 byte for each number. |
| 23       | `db 0, 0, 0, 0, 0, 0, 0, 0`       | It writes 8 numbers into memory. `db` means 1 byte for each number. |
| 24       | `Light:`                          | A name for the memory that follows. In the code, `Light` is the address of its first byte, and `[Light]` is what lies there. |
| 25       | `db 50, 50, 50, 50, 0, 0, 0, 0`   | It writes 8 numbers into memory. `db` means 1 byte for each number. |
| 26       | `db 0, 0, 0, 0, 0, 0, 0, 0`       | It writes 8 numbers into memory. `db` means 1 byte for each number. |
| 43       | `.main_Steps:`                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 44       | `movdqu xmm0, [Pixel]`            | It copies 16 bytes from the memory at the place that is called `Pixel` into `xmm0`. The address may be any address. No flag changes. |
| 45       | `movdqu xmm1, [Light]`            | It copies 16 bytes from the memory at the place that is called `Light` into `xmm1`. The address may be any address. No flag changes. |
| 46       | `paddusb xmm0, xmm1`              | It adds 16 bytes to the 16 bytes in `xmm0`, all at once. A sum above 255 stays at 255. No flag changes. |
| 47       | `ret`                             | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 61 paddusb
```

| **Step** | **Instruction**        | **`xmm0`**       | **`xmm1`**    |
| -------- | ---------------------- | ---------------- | ------------- |
|          | at `main`              | `?`              | `?`           |
| 1        | `movdqu xmm0, [Pixel]` | `100 230 0 255`  | `?`           |
| 2        | `movdqu xmm1, [Light]` | `100 230 0 255`  | `50 50 50 50` |
| 3        | `paddusb xmm0, xmm1`   | `150 255 50 255` | `50 50 50 50` |

Step 3 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff6b0b51460 <main+16>:  paddusb xmm0,xmm1
(gdb) print $xmm0.v16_int8
$1 = {100, -26, 0, -1, 0 <repeats 12 times>}
(gdb) stepi

(gdb) print $xmm0.v16_int8
$2 = {-106, -1, 50, -1, 0 <repeats 12 times>}
```

**Look:** The table shows the lowest four of the 16 bytes. 100 + 50 = 150, as always. But 230 + 50 gives 255 and not 24. The color gets as bright as possible, and it never jumps back to dark.

**In a game:** Exactly what light needs.

---

## Part 4: The Programs of This Week

All programs of this chapter lie in the folder `WEEK061`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK061
```

| Program | What it does |
| --- | --- |
| [bright.asm](bright.asm) | Makes 16 points of a picture brighter. |
| [broken.asm](broken.asm) | Exercise: this program has a mistake. Find it. |
| [dot.asm](dot.asm) | Solution: multiplies in pairs and adds everything. *(solution of an exercise)* |
| [fixed.asm](fixed.asm) | Solution: the repaired program. *(solution of an exercise)* |
| [four.asm](four.asm) | Adds four pairs of numbers with one instruction. |
| [highest4.asm](highest4.asm) | Solution: the highest of eight numbers. *(solution of an exercise)* |
| [order.asm](order.asm) | Exercise: the lines of this program are mixed in the book. *(solution of an exercise)* |
| [race.asm](race.asm) | Adds a million numbers in two ways and measures. |
| [sparks.asm](sparks.asm) | Solution: moves eight sparks with two additions. *(solution of an exercise)* |

Build a program and run it like this:

```powershell
PS> nasm -f win64 bright.asm
PS> gcc bright.obj -o bright.exe
PS> .\bright.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK061a.md](WEEK061a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [44-sse.pdf](../textbook/steps/44-sse.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. An xmm register holds four floats or sixteen bytes.
2. `addps` adds all four lanes at once.
3. `movaps` wants an address that is divisible by 16.
4. Saturation stops at the end instead of starting again.

---

## Additional Resources

- [Slides of this week](WEEK061-SLIDES.pdf)
- [Every step in GDB](WEEK061a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/44-sse.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 60](../WEEK060/WEEK060.md) | [All weeks](../README.md#syllabus) | [Week 62](../WEEK062/WEEK062.md)
