# Week 28: Bits: and, or, xor, not and Masks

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

- Take single bits out of a number and put them in
- Use masks
- Multiply and divide with shifts
- Store several small things in one number

This week belongs to **Chapter 21: Bits: and, or, xor, not and shifts** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the first half of the chapter.

## Review from Week 27

Last week was about *Dividing: div, idiv, Remainders and Division by Zero*. You should be able to explain these sentences in your own words:

- `div` gives a quotient in `eax` and a remainder in `edx`
- Clear `edx` before `div`, use cdq before `idiv`
- Division by zero stops the program
- The remainder is good for digits, for circles and for even numbers
- Division is slow

---

A number can be more than a number. It can be a row of 32 switches, and each of them says something different. Files, colors, keys and flags are stored that way. In this chapter you learn to work with single bits.

---

## Part 1: Four gates, 32 times

You know AND, OR, XOR and NOT from chapter 5. The processor has instructions with the same names. Each one works on all bits at once. There are 32 gates side by side, and none of them knows its neighbor. There is no carry.

![Figure](img/WEEK028-FIG01.svg)

Read each column from top to bottom, and compare it with the truth tables.

---

## Part 2: Masks

Look at the first three tables again. The number b is `00001111`. Where b has a 0 and where it has a 1, something different happens to a. Such a number is called a mask, because it covers some bits and leaves others free:

| **Instruction** | **Mask bit is 0** | **Mask bit is 1**    | **So you use it to**             |
| --------------- | ----------------- | -------------------- | -------------------------------- |
| `and`           | the bit becomes 0 | the bit stays        | **clear** bits, or **keep** some |
| `or`            | the bit stays     | the bit becomes 1    | **set** bits                     |
| `xor`           | the bit stays     | the bit turns around | **change** bits                  |

This table is all you need. For everything that follows you only choose the right mask.

> **Stop and predict**
>
> `eax` holds `0xCA`. Which instruction do you need, and which mask?
>
> |                                |     |
> | ------------------------------ | --- |
> | keep only the lowest four bits |     |
> | set bit 0                      |     |
> | clear bit 7                    |     |
> | turn bit 1 around              |     |

- `and eax, 0x0F` keeps the lowest four bits.
- `or eax, 0x01` sets bit 0.
- `and eax, 0x7F` clears bit 7. The mask has a 0 at bit 7 and ones everywhere else in the byte.
- `xor eax, 0x02` turns bit 1 around.

To clear a bit you need a mask with one 0 and many ones. That is hard to write. NASM can turn a mask around for you: `and eax, ~0x80`. The `~` means *not*. NASM calculates it before it makes the bytes.

### `and`: *and*

Compares both operands bit by bit. A bit of the result is 1 only if it is 1 in both.

**Flags it changes:** ZF and SF. CF and OF become 0.

**`WEEK028/steps/and.asm`**

```nasm
  mov       eax, 0b11001010                                     ; load eight bits
  and       eax, 0b00001111                                     ; keep the lower four
  and       eax, 0b00000101                                     ; keep bits 0 and 2
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**              | **What it does**                                             |
| -------- | --------------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:`        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov eax, 0b11001010` | It puts the number `0b11001010` into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `and eax, 0b00001111` | It keeps the bits of `eax` where the number `0b00001111` also has a 1, and sets all others to 0. Writing to `eax` sets the upper half of `rax` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 32       | `and eax, 0b00000101` | It keeps the bits of `eax` where the number `0b00000101` also has a 1, and sets all others to 0. Writing to `eax` sets the upper half of `rax` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 33       | `ret`                 | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 28 and
```

|          |                       |                     |           |          |          |          |
| -------- | --------------------- | ------------------- | --------- | -------- | -------- | -------- |
| **Step** | **Instruction**       | **`eax`**<br>binary | **`eax`** | **`ZF`** | **`SF`** | **`CF`** |
|          | at `main`             | `?`                 | `?`       | `?`      | `?`      | `?`      |
| 1        | `mov eax, 0b11001010` | `11001010`          | `202`     | `?`      | `?`      | `?`      |
| 2        | `and eax, 0b00001111` | `00001010`          | `10`      | `0`      | `0`      | `0`      |
| 3        | `and eax, 0b00000101` | `00000000`          | `0`       | `1`      | `0`      | `0`      |

Step 2 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff738c21455 <main+5>:  and    eax,0xf
(gdb) info registers eax eflags
eax            0xca                202
eflags         0x206               [ PF IF ]
(gdb) stepi

(gdb) info registers eax eflags
eax            0xa                 10
eflags         0x206               [ PF IF ]
```

**Look:** Write the mask below the number in step 2. Where the mask has a 0, a 0 comes out. In step 3 no bit is left, the result is 0, and ZF is 1. CF is always 0 after `and`.

**In a game:** The remainder of a division by 64 is `and eax, 63`. The engine finds the right column of a texture this way.

### `or`: *or*

A bit of the result is 1 if it is 1 in at least one of them.

**Flags it changes:** ZF and SF. CF and OF become 0.

**`WEEK028/steps/or.asm`**

```nasm
  mov       eax, 0b00000001                                     ; bit 0 is on
  or        eax, 0b00000100                                     ; turn bit 2 on
  or        eax, 0b00000100                                     ; turn it on again
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**              | **What it does**                                             |
| -------- | --------------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:`        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov eax, 0b00000001` | It puts the number `0b00000001` into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `or eax, 0b00000100`  | It sets every bit of `eax` to 1 where the number `0b00000100` has a 1, and leaves the others alone. Writing to `eax` sets the upper half of `rax` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 32       | `or eax, 0b00000100`  | It sets every bit of `eax` to 1 where the number `0b00000100` has a 1, and leaves the others alone. Writing to `eax` sets the upper half of `rax` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 33       | `ret`                 | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 28 or
```

|          |                       |                     |           |          |
| -------- | --------------------- | ------------------- | --------- | -------- |
| **Step** | **Instruction**       | **`eax`**<br>binary | **`eax`** | **`ZF`** |
|          | at `main`             | `?`                 | `?`       | `?`      |
| 1        | `mov eax, 0b00000001` | `00000001`          | `1`       | `?`      |
| 2        | `or eax, 0b00000100`  | `00000101`          | `5`       | `0`      |
| 3        | `or eax, 0b00000100`  | `00000101`          | `5`       | `0`      |

Step 2 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff6deb61455 <main+5>:  or     eax,0x4
(gdb) info registers eax eflags
eax            0x1                 1
eflags         0x206               [ PF IF ]
(gdb) stepi

(gdb) info registers eax eflags
eax            0x5                 5
eflags         0x206               [ PF IF ]
```

**Look:** Step 2 turns bit 2 on, and bit 0 stays. Step 3 does it again, and nothing happens. That is why `or` is right here, and `add` is not.

**In a game:** The player finds the red key.

### `xor`: *exclusive or*

A bit of the result is 1 if the two bits are **different**. So a 1 in the mask turns the bit around.

**Flags it changes:** ZF and SF. CF and OF become 0.

**`WEEK028/steps/xor.asm`**

```nasm
  mov       eax, 0b00000101                                     ; bits 0 and 2 are on
  xor       eax, 0b00000001                                     ; turn bit 0 around
  xor       eax, 0b00000001                                     ; and around again
  xor       eax, eax                                            ; equal bits always give 0
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**              | **What it does**                                             |
| -------- | --------------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:`        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov eax, 0b00000101` | It puts the number `0b00000101` into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `xor eax, 0b00000001` | It turns every bit of `eax` around where the number `0b00000001` has a 1, and leaves the others alone. Writing to `eax` sets the upper half of `rax` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 32       | `xor eax, 0b00000001` | It turns every bit of `eax` around where the number `0b00000001` has a 1, and leaves the others alone. Writing to `eax` sets the upper half of `rax` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 33       | `xor eax, eax`        | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 34       | `ret`                 | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 28 xor
```

|          |                       |                     |           |          |
| -------- | --------------------- | ------------------- | --------- | -------- |
| **Step** | **Instruction**       | **`eax`**<br>binary | **`eax`** | **`ZF`** |
|          | at `main`             | `?`                 | `?`       | `?`      |
| 1        | `mov eax, 0b00000101` | `00000101`          | `5`       | `?`      |
| 2        | `xor eax, 0b00000001` | `00000100`          | `4`       | `0`      |
| 3        | `xor eax, 0b00000001` | `00000101`          | `5`       | `0`      |
| 4        | `xor eax, eax`        | `00000000`          | `0`       | `1`      |

Step 4 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff6be6c145b <main+11>:  xor    eax,eax
(gdb) info registers eax eflags
eax            0x5                 5
eflags         0x206               [ PF IF ]
(gdb) stepi

(gdb) info registers eax eflags
eax            0x0                 0
eflags         0x246               [ PF ZF IF ]
```

**Look:** Steps 2 and 3 switch bit 0 off and on. In step 4 both operands are the same, so no bit is different. The result is 0. That is the short way to write 0 that you see in nearly every program.

**In a game:** A light that is switched on and off. And at the end of `main`: exit code 0.

### `not`: *not*

Turns every bit around. It has one operand and changes no flag.

**Flags it changes:** none.

**`WEEK028/steps/not.asm`**

```nasm
  mov       eax, 0                                              ; all bits are 0
  not       eax                                                 ; turn all around
  mov       eax, 5                                              ; bits 0 and 2
  not       eax                                                 ; turn all around
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**       | **What it does**                                             |
| -------- | -------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:` | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov eax, 0`   | It puts the number 0 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `not eax`      | It turns every bit of `eax` around: each 0 becomes 1 and each 1 becomes 0. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 32       | `mov eax, 5`   | It puts the number 5 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 33       | `not eax`      | It turns every bit of `eax` around: each 0 becomes 1 and each 1 becomes 0. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 34       | `ret`          | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 28 not
```

|          |                 |                  |           |          |
| -------- | --------------- | ---------------- | --------- | -------- |
| **Step** | **Instruction** | **`eax`**<br>hex | **`eax`** | **`ZF`** |
|          | at `main`       | `?`              | `?`       | `?`      |
| 1        | `mov eax, 0`    | `0x00000000`     | `0`       | `?`      |
| 2        | `not eax`       | `0xFFFFFFFF`     | `-1`      | `?`      |
| 3        | `mov eax, 5`    | `0x00000005`     | `5`       | `?`      |
| 4        | `not eax`       | `0xFFFFFFFA`     | `-6`      | `?`      |

Step 2 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff69f931455 <main+5>:  not    eax
(gdb) info registers eax
eax            0x0                 0
(gdb) stepi

(gdb) info registers eax
eax            0xffffffff          -1
```

**Look:** 0 becomes `0xFFFFFFFF`, which is −1 with a sign. And 5 becomes −6. Add 1, and you have −5. That is exactly how chapter 16 turned a number around: `neg` is `not` plus 1.

**In a game:** Making a mask that clears a bit.

---

## Part 3: A row of switches

Doom has keys in three colors. Does the player have the blue one, the yellow one, the red one? We could use three numbers in memory. Or three bits in one number:

```nasm
KEY_BLUE                      equ 1                             ; bit 0
KEY_YELLOW                    equ 2                             ; bit 1
KEY_RED                       equ 4                             ; bit 2
```

| **What you want**        | **Instruction**               |
| ------------------------ | ----------------------------- |
| take the red key         | `or ebx, KEY_RED`             |
| lose the red key         | `and ebx, ~KEY_RED`           |
| does the player have it? | `test ebx, KEY_RED`           |
| take two keys at once    | `or ebx, KEY_RED \| KEY_BLUE` |

`test` is to `and` what `cmp` is to `sub`. It calculates the AND, sets the flags and throws the result away. If the bit is 0, the result is 0, and ZF becomes 1. If the bit is set, ZF is 0. The register does not change.

The `|` in the last line is an OR that NASM calculates.

Why `or` and not `add`? If the player already has the red key, `add` would turn 4 into 8, and that is another bit. `or` can be done twice without damage.

**`WEEK028/keys.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

KEY_BLUE                      equ 1                             ; bit 0
KEY_YELLOW                    equ 2                             ; bit 1
KEY_RED                       equ 4                             ; bit 2

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "keys %d  red %d", 10, 0                            ; line for the bits

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Sets, tests and clears bits.
;
; @details One number holds all keys.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  xor       ebx, ebx                                            ; no keys at the start
.main_Take:
  or        ebx, KEY_BLUE                                       ; take the blue key
  or        ebx, KEY_RED                                        ; take the red key
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, ebx                                            ; load all keys
  xor       r8d, r8d                                            ; begin with no
  test      ebx, KEY_RED                                        ; is the red bit set?
  setnz     r8b                                                 ; yes, make it 1
  call      printf                                              ; show it
.main_Lose:
  and       ebx, ~KEY_RED                                       ; lose the red key
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, ebx                                            ; load all keys
  xor       r8d, r8d                                            ; begin with no
  test      ebx, KEY_RED                                        ; is the red bit set?
  setnz     r8b                                                 ; yes, make it 1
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
> - `call`: goes to a function (chapter 25)
> - `pop`: takes a number from the stack (chapter 24)

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 keys.asm
PS> gcc keys.obj -o keys.exe
PS> .\keys.exe
keys 5  red 1
keys 1  red 0
```

5 is `101`: red and blue. After the red one is lost, 1 is left.

This is really used. A door in a FighterVex map is a line with a number, and each bit of it has a meaning: does it block the player, does it have two sides, may monsters pass? You will read these bits yourself in chapter 55.

### `test`: *and, but only for the flags*

Calculates `and`, sets the flags and throws the result away. No register changes.

**Flags it changes:** ZF and SF. CF and OF become 0.

**`WEEK028/steps/test.asm`**

```nasm
  mov       eax, 0b00000101                                     ; blue and red
  test      eax, 0b00000100                                     ; is bit 2 on?
  test      eax, 0b00000010                                     ; is bit 1 on?
  mov       ecx, 0                                              ; nothing
  test      ecx, ecx                                            ; is it 0?
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**               | **What it does**                                             |
| -------- | ---------------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:`         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov eax, 0b00000101`  | It puts the number `0b00000101` into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `test eax, 0b00000100` | It looks at the bits of `eax` where the number `0b00000100` has a 1, and changes nothing but the flags. ZF becomes 1 if all of these bits are 0. |
| 32       | `test eax, 0b00000010` | It looks at the bits of `eax` where the number `0b00000010` has a 1, and changes nothing but the flags. ZF becomes 1 if all of these bits are 0. |
| 33       | `mov ecx, 0`           | It puts the number 0 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 34       | `test ecx, ecx`        | It looks at `ecx` without changing it. ZF becomes 1 if `ecx` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 35       | `ret`                  | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 28 test
```

|          |                        |                     |           |          |          |
| -------- | ---------------------- | ------------------- | --------- | -------- | -------- |
| **Step** | **Instruction**        | **`eax`**<br>binary | **`ecx`** | **`ZF`** | **`SF`** |
|          | at `main`              | `?`                 | `?`       | `?`      | `?`      |
| 1        | `mov eax, 0b00000101`  | `00000101`          | `?`       | `?`      | `?`      |
| 2        | `test eax, 0b00000100` | `00000101`          | `?`       | `0`      | `0`      |
| 3        | `test eax, 0b00000010` | `00000101`          | `?`       | `1`      | `0`      |
| 4        | `mov ecx, 0`           | `00000101`          | `0`       | `1`      | `0`      |
| 5        | `test ecx, ecx`        | `00000101`          | `0`       | `1`      | `0`      |

Step 2 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff73ee31455 <main+5>:  test   eax,0x4
(gdb) info registers eax eflags
eax            0x5                 5
eflags         0x206               [ PF IF ]
(gdb) stepi

(gdb) info registers eax eflags
eax            0x5                 5
eflags         0x202               [ IF ]
```

**Look:** In step 2 bit 2 is on, so the result is not 0, and ZF is 0. In step 3 the bit is off, and ZF is 1. The last line is the usual way to ask if a register is 0. A number `and` itself is the number itself.

**In a game:** “Does the player have the red key?”

---

## Part 4: The Programs of This Week

All programs of this chapter lie in the folder `WEEK028`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK028
```

| Program | What it does |
| --- | --- |
| [broken.asm](broken.asm) | Exercise: this program has a mistake. Find it. |
| [color.asm](color.asm) | Puts a color together and takes it apart again. |
| [fixed.asm](fixed.asm) | Solution: the repaired program. *(solution of an exercise)* |
| [gaps.asm](gaps.asm) | Exercise: this program has gaps in the book. *(solution of an exercise)* |
| [keys.asm](keys.asm) | Keeps the keys of a player in single bits. |
| [order.asm](order.asm) | Exercise: the lines of this program are mixed in the book. *(solution of an exercise)* |
| [pack.asm](pack.asm) | Solution: puts a day, a month and a year into 16 bits. *(solution of an exercise)* |
| [passable.asm](passable.asm) | Solution: may a player walk through this line of a map? *(solution of an exercise)* |
| [switches.asm](switches.asm) | Solution: sets, turns and clears single bits. *(solution of an exercise)* |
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

Go to [WEEK028a.md](WEEK028a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [21-bits.pdf](../textbook/steps/21-bits.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. and keeps bits, or sets bits, xor turns bits around.
2. A mask says which bits you mean.
3. xor of a register with itself makes 0.
4. One byte can hold eight switches.

---

## Additional Resources

- [Slides of this week](WEEK028-SLIDES.pdf)
- [Every step in GDB](WEEK028a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/21-bits.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 27](../WEEK027/WEEK027.md) | [All weeks](../README.md#syllabus) | [Week 29](../WEEK029/WEEK029.md)
