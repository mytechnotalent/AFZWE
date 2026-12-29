# Week 31: Comparing and Jumping: If, Else, And, Or and Jumps That Cost Nothing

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

- Jump to another line, always or only sometimes
- Compare numbers with a sign and without one
- Write “if”, “else”, “and” and “or”
- Keep a number between two limits

This week belongs to **Chapter 22: Comparing and jumping** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the second half of the chapter.

## Review from Week 30

Last week was about *Comparing and Jumping: cmp and the Conditional Jumps*. You should be able to explain these sentences in your own words:

- `cmp` subtracts and keeps only the flags
- A conditional jump reads the flags
- `jl` and `jg` are for numbers with a sign
- `jb` and `ja` are for numbers without a sign

---

## Part 1: If and else

Here is the pattern for a choice between two things. In words: *if the health is less than 30, show a warning, else show a good line.*

![Figure](img/WEEK031-FIG01.svg)

*Two ways that meet again.*

In memory there is no “beside”. One part must lie after the other. So the first part has to jump over the second one, or both would run. That is the job of the `jmp` in the middle. Forgetting it is the most common mistake with choices. We call it falling through.

**`WEEK031/health.asm`**

```nasm
.main_Ask:
  cmp       eax, 0                                              ; compare with 0
  jle       .main_Defeated                                      ; branch if nothing is left
  cmp       eax, LOW                                            ; compare with the limit
  jl        .main_Careful                                       ; branch if it is less
.main_Fine:
  lea       rcx, [Text_Fine]                                    ; load address of the good line
  jmp       .main_Show                                          ; skip the other parts
.main_Careful:
  lea       rcx, [Text_Careful]                                 ; load address of the warning
  jmp       .main_Show                                          ; skip the last part
.main_Defeated:
  lea       rcx, [Text_Defeated]                                ; load address of the bad line
.main_Show:
  call      printf                                              ; show the chosen line
```

> **Not explained yet**
>
> - `call`: goes to a function (chapter 25)

This is a choice between three things. The questions are asked from top to bottom, and the first “yes” wins. If the health is 0, the second question is never asked.

A trick that saves a jump: **ask for the opposite**. For “if the result is below 0, make it 0” you jump over one line when the result is **not** below 0:

**`WEEK031/shield.asm`**

```nasm
  mov       eax, 20                                             ; load the health
  sub       eax, 35                                             ; subtract the damage
  jns       .main_Done                                          ; branch if it is not below 0
  mov       eax, 0                                              ; stop at 0
.main_Done:
  ret                                                           ; return to Windows
```

`jns` looks at the sign flag of the `sub`. No `cmp` is needed, because the subtraction has set the flags already. Remember this little pattern. With it no health in your game will ever go below zero.

---

## Part 2: And, or

A door opens if the player has the key **and** stands near. In chapter 5 you would have taken an AND gate. With jumps you ask one question after the other:

- **and**: every question can end it with “no”. Jump to the “no” part as soon as one answer is no.
- **or**: every question can end it with “yes”. Jump to the “yes” part as soon as one answer is yes.

The door in this program has a lever too. It opens if the lever was pulled, **or** if there is a key **and** the player is near:

**`WEEK031/door.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

HAS_KEY                       equ 1                             ; 1 if the player has the key
IS_NEAR                       equ 0                             ; 1 if the player is near
LEVER                         equ 1                             ; 1 if the lever was pulled

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Open:
  db        "The door opens.", 10, 0                            ; line for yes
Text_Closed:
  db        "The door stays closed.", 10, 0                     ; line for no

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Opens if (key and near) or lever.
;
; @details Each question can end the search at once.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
.main_Lever:
  mov       eax, LEVER                                          ; load the first bit
  cmp       eax, 0                                              ; was the lever pulled?
  jne       .main_Open                                          ; yes, that is enough
.main_Key:
  mov       eax, HAS_KEY                                        ; load the second bit
  cmp       eax, 0                                              ; is there a key?
  je        .main_Closed                                        ; no, it can't open
.main_Near:
  mov       eax, IS_NEAR                                        ; load the third bit
  cmp       eax, 0                                              ; is the player near?
  je        .main_Closed                                        ; no, it can't open
.main_Open:
  lea       rcx, [Text_Open]                                    ; load address of the good line
  jmp       .main_Show                                          ; skip the other part
.main_Closed:
  lea       rcx, [Text_Closed]                                  ; load address of the bad line
.main_Show:
  call      printf                                              ; show the chosen line
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

> **Not explained yet**
>
> - `call`: goes to a function (chapter 25)

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 door.asm
PS> gcc door.obj -o door.exe
PS> .\door.exe
The door opens.
```

**`WEEK031/door.asm`**

```nasm
.main_Lever:
  mov       eax, LEVER                                          ; load the first bit
  cmp       eax, 0                                              ; was the lever pulled?
  jne       .main_Open                                          ; yes, that is enough
.main_Key:
  mov       eax, HAS_KEY                                        ; load the second bit
  cmp       eax, 0                                              ; is there a key?
  je        .main_Closed                                        ; no, it can't open
.main_Near:
  mov       eax, IS_NEAR                                        ; load the third bit
  cmp       eax, 0                                              ; is the player near?
  je        .main_Closed                                        ; no, it can't open
.main_Open:
  lea       rcx, [Text_Open]                                    ; load address of the good line
  jmp       .main_Show                                          ; skip the other part
.main_Closed:
  lea       rcx, [Text_Closed]                                  ; load address of the bad line
.main_Show:
```

Look how early it can stop. If the lever was pulled, nobody asks for the key. That is called short-circuit, and it is more than a small gain in speed. Sometimes the second question is only **allowed** if the first one was answered with yes: “is there an enemy, and is it alive?” If there is no enemy, there is no memory to look at.

---

## Part 3: The price of a jump

You learned in chapter 10 that the processor works on many instructions at once. At a conditional jump it doesn’t know the way yet, so it guesses. A right guess costs nothing. A wrong one costs about fifteen to twenty beats, because the work that was begun must be thrown away.

Most jumps are easy to guess. But a jump that depends on something like chance is guessed wrong half of the time. For small choices there is an instruction without a jump, the conditional move:

**`WEEK031/nojump.asm`**

```nasm
  mov       eax, 12                                             ; load the first number
  mov       ecx, 30                                             ; load the second number
  cmp       eax, ecx                                            ; compare both numbers
  cmovl     eax, ecx                                            ; copy the second one if larger
  ret                                                           ; return to Windows
```

`cmovl` means: move if less. Both numbers are ready, and the instruction only decides if it copies. There is one for each condition: `cmove`, `cmovg`, `cmovb` and so on. For most code a jump is easier to read, and that matters more. Remember the conditional move for the inner part of the engine, which runs a million times per picture.

### `cmove and cmovz`: *move if equal*

A `mov` with a question: it copies only if ZF is 1. `cmovz` is the same instruction. There is one such `mov` for every condition that you know from the jumps.

**Flags it changes:** none.

**`WEEK031/steps/cmove.asm`**

```nasm
  mov       eax, 7                                              ; load a number
  mov       ecx, 100                                            ; the old value
  mov       edx, 200                                            ; the value to copy
  cmp       eax, 5                                              ; compare
  cmove     ecx, edx                                            ; not true, nothing happens
  cmp       eax, 7                                              ; compare with another number
  cmove     ecx, edx                                            ; true, so it copies
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**         | **What it does**                                             |
| -------- | ---------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:`   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov eax, 7`     | It puts the number 7 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `mov ecx, 100`   | It puts the number 100 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 32       | `mov edx, 200`   | It puts the number 200 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 33       | `cmp eax, 5`     | It compares the number in `eax` (4 bytes) with the number 5. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 34       | `cmove ecx, edx` | It copies the number in `edx` into `ecx`, but only if both numbers were equal (ZF is 1). If not, `ecx` keeps its number. There is no jump. No flag changes. |
| 35       | `cmp eax, 7`     | It compares the number in `eax` (4 bytes) with the number 7. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 36       | `cmove ecx, edx` | It copies the number in `edx` into `ecx`, but only if both numbers were equal (ZF is 1). If not, `ecx` keeps its number. There is no jump. No flag changes. |
| 37       | `ret`            | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 31 cmove
```

| **Step** | **Instruction**  | **`eax`** | **`ZF`** | **`ecx`** | **`edx`** |
| -------- | ---------------- | --------- | -------- | --------- | --------- |
|          | at `main`        | `?`       | `?`      | `?`       | `?`       |
| 1        | `mov eax, 7`     | `7`       | `?`      | `?`       | `?`       |
| 2        | `mov ecx, 100`   | `7`       | `?`      | `100`     | `?`       |
| 3        | `mov edx, 200`   | `7`       | `?`      | `100`     | `200`     |
| 4        | `cmp eax, 5`     | `7`       | `0`      | `100`     | `200`     |
| 5        | `cmove ecx, edx` | `7`       | `0`      | `100`     | `200`     |
| 6        | `cmp eax, 7`     | `7`       | `1`      | `100`     | `200`     |
| 7        | `cmove ecx, edx` | `7`       | `1`      | `200`     | `200`     |

Step 7 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff663d91468 <main+24>:  cmove  ecx,edx
(gdb) info registers eax ecx edx eflags
eax            0x7                 7
ecx            0x64                100
edx            0xc8                200
eflags         0x246               [ PF ZF IF ]
(gdb) stepi

(gdb) info registers eax ecx edx eflags
eax            0x7                 7
ecx            0xc8                200
edx            0xc8                200
eflags         0x246               [ PF ZF IF ]
```

**Look:** In step 5 `ecx` keeps its 100. In step 7 it gets the 200. There was no jump, so there is nothing to guess for the processor.

**In a game:** Choosing one of two pictures.

### `cmovne and cmovnz`: *move if not equal*

Copies only if ZF is 0. `cmovnz` is the same instruction.

**Flags it changes:** none.

**`WEEK031/steps/cmovne.asm`**

```nasm
  mov       eax, 7                                              ; load a number
  mov       ecx, 100                                            ; the old value
  mov       edx, 200                                            ; the value to copy
  cmp       eax, 7                                              ; compare
  cmovne    ecx, edx                                            ; not true, nothing happens
  cmp       eax, 5                                              ; compare with another number
  cmovne    ecx, edx                                            ; true, so it copies
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**          | **What it does**                                             |
| -------- | ----------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:`    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov eax, 7`      | It puts the number 7 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `mov ecx, 100`    | It puts the number 100 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 32       | `mov edx, 200`    | It puts the number 200 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 33       | `cmp eax, 7`      | It compares the number in `eax` (4 bytes) with the number 7. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 34       | `cmovne ecx, edx` | It copies the number in `edx` into `ecx`, but only if the two numbers were different (ZF is 0). If not, `ecx` keeps its number. There is no jump. No flag changes. |
| 35       | `cmp eax, 5`      | It compares the number in `eax` (4 bytes) with the number 5. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 36       | `cmovne ecx, edx` | It copies the number in `edx` into `ecx`, but only if the two numbers were different (ZF is 0). If not, `ecx` keeps its number. There is no jump. No flag changes. |
| 37       | `ret`             | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 31 cmovne
```

| **Step** | **Instruction**   | **`eax`** | **`ZF`** | **`ecx`** | **`edx`** |
| -------- | ----------------- | --------- | -------- | --------- | --------- |
|          | at `main`         | `?`       | `?`      | `?`       | `?`       |
| 1        | `mov eax, 7`      | `7`       | `?`      | `?`       | `?`       |
| 2        | `mov ecx, 100`    | `7`       | `?`      | `100`     | `?`       |
| 3        | `mov edx, 200`    | `7`       | `?`      | `100`     | `200`     |
| 4        | `cmp eax, 7`      | `7`       | `1`      | `100`     | `200`     |
| 5        | `cmovne ecx, edx` | `7`       | `1`      | `100`     | `200`     |
| 6        | `cmp eax, 5`      | `7`       | `0`      | `100`     | `200`     |
| 7        | `cmovne ecx, edx` | `7`       | `0`      | `200`     | `200`     |

Step 7 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff7c6371468 <main+24>:  cmovne ecx,edx
(gdb) info registers eax ecx edx eflags
eax            0x7                 7
ecx            0x64                100
edx            0xc8                200
eflags         0x202               [ IF ]
(gdb) stepi

(gdb) info registers eax ecx edx eflags
eax            0x7                 7
ecx            0xc8                200
edx            0xc8                200
eflags         0x202               [ IF ]
```

**Look:** Equal, so nothing. Different, so it copies.

**In a game:** “If there is a next one, take it.”

### `cmovl`: *move if less*

Copies if the first number was smaller, with a sign.

**Flags it changes:** none.

**`WEEK031/steps/cmovl.asm`**

```nasm
  mov       eax, 3                                              ; load a number
  mov       ecx, 100                                            ; the old value
  mov       edx, 200                                            ; the value to copy
  cmp       eax, 1                                              ; compare
  cmovl     ecx, edx                                            ; not true, nothing happens
  cmp       eax, 8                                              ; compare with another number
  cmovl     ecx, edx                                            ; true, so it copies
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**         | **What it does**                                             |
| -------- | ---------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:`   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov eax, 3`     | It puts the number 3 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `mov ecx, 100`   | It puts the number 100 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 32       | `mov edx, 200`   | It puts the number 200 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 33       | `cmp eax, 1`     | It compares the number in `eax` (4 bytes) with the number 1. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 34       | `cmovl ecx, edx` | It copies the number in `edx` into `ecx`, but only if the first number was less than the second, with a sign (SF and OF are different). If not, `ecx` keeps its number. There is no jump. No flag changes. |
| 35       | `cmp eax, 8`     | It compares the number in `eax` (4 bytes) with the number 8. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 36       | `cmovl ecx, edx` | It copies the number in `edx` into `ecx`, but only if the first number was less than the second, with a sign (SF and OF are different). If not, `ecx` keeps its number. There is no jump. No flag changes. |
| 37       | `ret`            | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 31 cmovl
```

| **Step** | **Instruction**  | **`eax`** | **`SF`** | **`OF`** | **`ecx`** | **`edx`** |
| -------- | ---------------- | --------- | -------- | -------- | --------- | --------- |
|          | at `main`        | `?`       | `?`      | `?`      | `?`       | `?`       |
| 1        | `mov eax, 3`     | `3`       | `?`      | `?`      | `?`       | `?`       |
| 2        | `mov ecx, 100`   | `3`       | `?`      | `?`      | `100`     | `?`       |
| 3        | `mov edx, 200`   | `3`       | `?`      | `?`      | `100`     | `200`     |
| 4        | `cmp eax, 1`     | `3`       | `0`      | `0`      | `100`     | `200`     |
| 5        | `cmovl ecx, edx` | `3`       | `0`      | `0`      | `100`     | `200`     |
| 6        | `cmp eax, 8`     | `3`       | `1`      | `0`      | `100`     | `200`     |
| 7        | `cmovl ecx, edx` | `3`       | `1`      | `0`      | `200`     | `200`     |

Step 7 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff612671468 <main+24>:  cmovl  ecx,edx
(gdb) info registers eax ecx edx eflags
eax            0x3                 3
ecx            0x64                100
edx            0xc8                200
eflags         0x293               [ CF AF SF IF ]
(gdb) stepi

(gdb) info registers eax ecx edx eflags
eax            0x3                 3
ecx            0xc8                200
edx            0xc8                200
eflags         0x293               [ CF AF SF IF ]
```

**Look:** 3 is not less than 1, but it is less than 8.

**In a game:** Keeping a number inside its borders without a jump.

### `cmovg`: *move if greater*

Copies if the first number was larger, with a sign.

**Flags it changes:** none.

**`WEEK031/steps/cmovg.asm`**

```nasm
  mov       eax, 9                                              ; load a number
  mov       ecx, 100                                            ; the old value
  mov       edx, 200                                            ; the value to copy
  cmp       eax, 20                                             ; compare
  cmovg     ecx, edx                                            ; not true, nothing happens
  cmp       eax, 4                                              ; compare with another number
  cmovg     ecx, edx                                            ; true, so it copies
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**         | **What it does**                                             |
| -------- | ---------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:`   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov eax, 9`     | It puts the number 9 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `mov ecx, 100`   | It puts the number 100 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 32       | `mov edx, 200`   | It puts the number 200 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 33       | `cmp eax, 20`    | It compares the number in `eax` (4 bytes) with the number 20. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 34       | `cmovg ecx, edx` | It copies the number in `edx` into `ecx`, but only if the first number was greater, with a sign (ZF is 0, and SF and OF are the same). If not, `ecx` keeps its number. There is no jump. No flag changes. |
| 35       | `cmp eax, 4`     | It compares the number in `eax` (4 bytes) with the number 4. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 36       | `cmovg ecx, edx` | It copies the number in `edx` into `ecx`, but only if the first number was greater, with a sign (ZF is 0, and SF and OF are the same). If not, `ecx` keeps its number. There is no jump. No flag changes. |
| 37       | `ret`            | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 31 cmovg
```

| **Step** | **Instruction**  | **`eax`** | **`ZF`** | **`SF`** | **`OF`** | **`ecx`** | **`edx`** |
| -------- | ---------------- | --------- | -------- | -------- | -------- | --------- | --------- |
|          | at `main`        | `?`       | `?`      | `?`      | `?`      | `?`       | `?`       |
| 1        | `mov eax, 9`     | `9`       | `?`      | `?`      | `?`      | `?`       | `?`       |
| 2        | `mov ecx, 100`   | `9`       | `?`      | `?`      | `?`      | `100`     | `?`       |
| 3        | `mov edx, 200`   | `9`       | `?`      | `?`      | `?`      | `100`     | `200`     |
| 4        | `cmp eax, 20`    | `9`       | `0`      | `1`      | `0`      | `100`     | `200`     |
| 5        | `cmovg ecx, edx` | `9`       | `0`      | `1`      | `0`      | `100`     | `200`     |
| 6        | `cmp eax, 4`     | `9`       | `0`      | `0`      | `0`      | `100`     | `200`     |
| 7        | `cmovg ecx, edx` | `9`       | `0`      | `0`      | `0`      | `200`     | `200`     |

Step 7 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff712141468 <main+24>:  cmovg  ecx,edx
(gdb) info registers eax ecx edx eflags
eax            0x9                 9
ecx            0x64                100
edx            0xc8                200
eflags         0x206               [ PF IF ]
(gdb) stepi

(gdb) info registers eax ecx edx eflags
eax            0x9                 9
ecx            0xc8                200
edx            0xc8                200
eflags         0x206               [ PF IF ]
```

**Look:** 9 is not larger than 20, but it is larger than 4.

**In a game:** “Never more than 100 health.”

### `cmovb`: *move if below*

Copies if the first number was smaller, without a sign.

**Flags it changes:** none.

**`WEEK031/steps/cmovb.asm`**

```nasm
  mov       eax, 3                                              ; load a number
  mov       ecx, 100                                            ; the old value
  mov       edx, 200                                            ; the value to copy
  cmp       eax, 1                                              ; compare
  cmovb     ecx, edx                                            ; not true, nothing happens
  cmp       eax, -1                                             ; compare with another number
  cmovb     ecx, edx                                            ; true, so it copies
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**         | **What it does**                                             |
| -------- | ---------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:`   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov eax, 3`     | It puts the number 3 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `mov ecx, 100`   | It puts the number 100 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 32       | `mov edx, 200`   | It puts the number 200 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 33       | `cmp eax, 1`     | It compares the number in `eax` (4 bytes) with the number 1. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 34       | `cmovb ecx, edx` | It copies the number in `edx` into `ecx`, but only if the first number was below the second, without a sign (CF is 1). If not, `ecx` keeps its number. There is no jump. No flag changes. |
| 35       | `cmp eax, -1`    | It compares the number in `eax` (4 bytes) with the number -1. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 36       | `cmovb ecx, edx` | It copies the number in `edx` into `ecx`, but only if the first number was below the second, without a sign (CF is 1). If not, `ecx` keeps its number. There is no jump. No flag changes. |
| 37       | `ret`            | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 31 cmovb
```

| **Step** | **Instruction**  | **`eax`** | **`CF`** | **`ecx`** | **`edx`** |
| -------- | ---------------- | --------- | -------- | --------- | --------- |
|          | at `main`        | `?`       | `?`      | `?`       | `?`       |
| 1        | `mov eax, 3`     | `3`       | `?`      | `?`       | `?`       |
| 2        | `mov ecx, 100`   | `3`       | `?`      | `100`     | `?`       |
| 3        | `mov edx, 200`   | `3`       | `?`      | `100`     | `200`     |
| 4        | `cmp eax, 1`     | `3`       | `0`      | `100`     | `200`     |
| 5        | `cmovb ecx, edx` | `3`       | `0`      | `100`     | `200`     |
| 6        | `cmp eax, -1`    | `3`       | `1`      | `100`     | `200`     |
| 7        | `cmovb ecx, edx` | `3`       | `1`      | `200`     | `200`     |

Step 7 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff671fe1468 <main+24>:  cmovb  ecx,edx
(gdb) info registers eax ecx edx eflags
eax            0x3                 3
ecx            0x64                100
edx            0xc8                200
eflags         0x213               [ CF AF IF ]
(gdb) stepi

(gdb) info registers eax ecx edx eflags
eax            0x3                 3
ecx            0xc8                200
edx            0xc8                200
eflags         0x213               [ CF AF IF ]
```

**Look:** 3 is not below 1. But it is below −1, because that is a huge number without a sign.

**In a game:** Sizes in memory: take the smaller one.

### `cmova`: *move if above*

Copies if the first number was larger, without a sign.

**Flags it changes:** none.

**`WEEK031/steps/cmova.asm`**

```nasm
  mov       eax, 9                                              ; load a number
  mov       ecx, 100                                            ; the old value
  mov       edx, 200                                            ; the value to copy
  cmp       eax, 20                                             ; compare
  cmova     ecx, edx                                            ; not true, nothing happens
  cmp       eax, 4                                              ; compare with another number
  cmova     ecx, edx                                            ; true, so it copies
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**         | **What it does**                                             |
| -------- | ---------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:`   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov eax, 9`     | It puts the number 9 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `mov ecx, 100`   | It puts the number 100 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 32       | `mov edx, 200`   | It puts the number 200 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 33       | `cmp eax, 20`    | It compares the number in `eax` (4 bytes) with the number 20. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 34       | `cmova ecx, edx` | It copies the number in `edx` into `ecx`, but only if the first number was above the second, without a sign (CF is 0 and ZF is 0). If not, `ecx` keeps its number. There is no jump. No flag changes. |
| 35       | `cmp eax, 4`     | It compares the number in `eax` (4 bytes) with the number 4. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 36       | `cmova ecx, edx` | It copies the number in `edx` into `ecx`, but only if the first number was above the second, without a sign (CF is 0 and ZF is 0). If not, `ecx` keeps its number. There is no jump. No flag changes. |
| 37       | `ret`            | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 31 cmova
```

| **Step** | **Instruction**  | **`eax`** | **`CF`** | **`ZF`** | **`ecx`** | **`edx`** |
| -------- | ---------------- | --------- | -------- | -------- | --------- | --------- |
|          | at `main`        | `?`       | `?`      | `?`      | `?`       | `?`       |
| 1        | `mov eax, 9`     | `9`       | `?`      | `?`      | `?`       | `?`       |
| 2        | `mov ecx, 100`   | `9`       | `?`      | `?`      | `100`     | `?`       |
| 3        | `mov edx, 200`   | `9`       | `?`      | `?`      | `100`     | `200`     |
| 4        | `cmp eax, 20`    | `9`       | `1`      | `0`      | `100`     | `200`     |
| 5        | `cmova ecx, edx` | `9`       | `1`      | `0`      | `100`     | `200`     |
| 6        | `cmp eax, 4`     | `9`       | `0`      | `0`      | `100`     | `200`     |
| 7        | `cmova ecx, edx` | `9`       | `0`      | `0`      | `200`     | `200`     |

Step 7 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff79d6a1468 <main+24>:  cmova  ecx,edx
(gdb) info registers eax ecx edx eflags
eax            0x9                 9
ecx            0x64                100
edx            0xc8                200
eflags         0x206               [ PF IF ]
(gdb) stepi

(gdb) info registers eax ecx edx eflags
eax            0x9                 9
ecx            0xc8                200
edx            0xc8                200
eflags         0x206               [ PF IF ]
```

**Look:** 9 is not above 20, but it is above 4.

**In a game:** Colors that must not get brighter than 255. It also works after a comparison of floats.

### `cmovae`: *move if above or equal*

Copies if the first number was larger or equal, without a sign.

**Flags it changes:** none.

**`WEEK031/steps/cmovae.asm`**

```nasm
  mov       eax, 9                                              ; load a number
  mov       ecx, 100                                            ; the old value
  mov       edx, 200                                            ; the value to copy
  cmp       eax, 20                                             ; compare
  cmovae    ecx, edx                                            ; not true, nothing happens
  cmp       eax, 9                                              ; compare with another number
  cmovae    ecx, edx                                            ; true, so it copies
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**          | **What it does**                                             |
| -------- | ----------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:`    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov eax, 9`      | It puts the number 9 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `mov ecx, 100`    | It puts the number 100 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 32       | `mov edx, 200`    | It puts the number 200 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 33       | `cmp eax, 20`     | It compares the number in `eax` (4 bytes) with the number 20. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 34       | `cmovae ecx, edx` | It copies the number in `edx` into `ecx`, but only if the first number was above or equal, without a sign (CF is 0). If not, `ecx` keeps its number. There is no jump. No flag changes. |
| 35       | `cmp eax, 9`      | It compares the number in `eax` (4 bytes) with the number 9. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 36       | `cmovae ecx, edx` | It copies the number in `edx` into `ecx`, but only if the first number was above or equal, without a sign (CF is 0). If not, `ecx` keeps its number. There is no jump. No flag changes. |
| 37       | `ret`             | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 31 cmovae
```

| **Step** | **Instruction**   | **`eax`** | **`CF`** | **`ecx`** | **`edx`** |
| -------- | ----------------- | --------- | -------- | --------- | --------- |
|          | at `main`         | `?`       | `?`      | `?`       | `?`       |
| 1        | `mov eax, 9`      | `9`       | `?`      | `?`       | `?`       |
| 2        | `mov ecx, 100`    | `9`       | `?`      | `100`     | `?`       |
| 3        | `mov edx, 200`    | `9`       | `?`      | `100`     | `200`     |
| 4        | `cmp eax, 20`     | `9`       | `1`      | `100`     | `200`     |
| 5        | `cmovae ecx, edx` | `9`       | `1`      | `100`     | `200`     |
| 6        | `cmp eax, 9`      | `9`       | `0`      | `100`     | `200`     |
| 7        | `cmovae ecx, edx` | `9`       | `0`      | `200`     | `200`     |

Step 7 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff6686f1468 <main+24>:  cmovae ecx,edx
(gdb) info registers eax ecx edx eflags
eax            0x9                 9
ecx            0x64                100
edx            0xc8                200
eflags         0x246               [ PF ZF IF ]
(gdb) stepi

(gdb) info registers eax ecx edx eflags
eax            0x9                 9
ecx            0xc8                200
edx            0xc8                200
eflags         0x246               [ PF ZF IF ]
```

**Look:** In step 6 both are 9. “Or equal” is enough.

**In a game:** Starting a list again at its beginning when the end is reached.

### `cmovns`: *move if not sign*

Copies if SF is 0. This little program makes every number positive. In mathematics that is called the absolute value.

**Flags it changes:** none.

**`WEEK031/steps/cmovns.asm`**

```nasm
  mov       eax, 4                                              ; load a number
  mov       ecx, eax                                            ; keep a copy
  neg       ecx                                                 ; turn its sign around
  cmovns    eax, ecx                                            ; below 0, nothing happens
  mov       eax, -4                                             ; load a number below 0
  mov       ecx, eax                                            ; keep a copy
  neg       ecx                                                 ; turn its sign around
  cmovns    eax, ecx                                            ; not below 0, so it copies
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**          | **What it does**                                             |
| -------- | ----------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:`    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov eax, 4`      | It puts the number 4 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `mov ecx, eax`    | It copies the number in `eax` into `ecx`. `eax` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 32       | `neg ecx`         | It turns the sign of `ecx` around: 5 becomes -5, and -5 becomes 5. Writing to `ecx` sets the upper half of `rcx` to 0. CF becomes 1 if the number was not 0, ZF if the result is 0, and SF if it is below 0. |
| 33       | `cmovns eax, ecx` | It copies the number in `ecx` into `eax`, but only if the result was not below 0 (SF is 0). If not, `eax` keeps its number. There is no jump. No flag changes. |
| 34       | `mov eax, -4`     | It puts the number -4 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 35       | `mov ecx, eax`    | It copies the number in `eax` into `ecx`. `eax` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 36       | `neg ecx`         | It turns the sign of `ecx` around: 5 becomes -5, and -5 becomes 5. Writing to `ecx` sets the upper half of `rcx` to 0. CF becomes 1 if the number was not 0, ZF if the result is 0, and SF if it is below 0. |
| 37       | `cmovns eax, ecx` | It copies the number in `ecx` into `eax`, but only if the result was not below 0 (SF is 0). If not, `eax` keeps its number. There is no jump. No flag changes. |
| 38       | `ret`             | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 31 cmovns
```

| **Step** | **Instruction**   | **`eax`** | **`ecx`** | **`SF`** |
| -------- | ----------------- | --------- | --------- | -------- |
|          | at `main`         | `?`       | `?`       | `?`      |
| 1        | `mov eax, 4`      | `4`       | `?`       | `?`      |
| 2        | `mov ecx, eax`    | `4`       | `4`       | `?`      |
| 3        | `neg ecx`         | `4`       | `-4`      | `1`      |
| 4        | `cmovns eax, ecx` | `4`       | `-4`      | `1`      |
| 5        | `mov eax, -4`     | `-4`      | `-4`      | `1`      |
| 6        | `mov ecx, eax`    | `-4`      | `-4`      | `1`      |
| 7        | `neg ecx`         | `-4`      | `4`       | `0`      |
| 8        | `cmovns eax, ecx` | `4`       | `4`       | `0`      |

Step 8 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff65be51465 <main+21>:  cmovns eax,ecx
(gdb) info registers eax ecx eflags
eax            0xfffffffc          -4
ecx            0x4                 4
eflags         0x213               [ CF AF IF ]
(gdb) stepi

(gdb) info registers eax ecx eflags
eax            0x4                 4
ecx            0x4                 4
eflags         0x213               [ CF AF IF ]
```

**Look:** For 4 the copy becomes −4. SF is 1, and `eax` keeps its 4. For −4 the copy becomes 4. SF is 0, and `eax` gets it. The result is 4 both times.

**In a game:** How far are two things apart, no matter on which side?

---

## Part 4: The code of this lesson

**`WEEK031/health.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

HEALTH                        equ 25                            ; health of the player
LOW                           equ 30                            ; below this it gets dangerous

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Defeated:
  db        "You are defeated.", 10, 0                          ; line for no health
Text_Careful:
  db        "Be careful!", 10, 0                                ; line for little health
Text_Fine:
  db        "You are fine.", 10, 0                              ; line for much health

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Compares the health and shows one line.
;
; @details Only one of the three parts runs. All of them meet again at .main_Show.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       eax, HEALTH                                         ; load the health
.main_Ask:
  cmp       eax, 0                                              ; compare with 0
  jle       .main_Defeated                                      ; branch if nothing is left
  cmp       eax, LOW                                            ; compare with the limit
  jl        .main_Careful                                       ; branch if it is less
.main_Fine:
  lea       rcx, [Text_Fine]                                    ; load address of the good line
  jmp       .main_Show                                          ; skip the other parts
.main_Careful:
  lea       rcx, [Text_Careful]                                 ; load address of the warning
  jmp       .main_Show                                          ; skip the last part
.main_Defeated:
  lea       rcx, [Text_Defeated]                                ; load address of the bad line
.main_Show:
  call      printf                                              ; show the chosen line
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

> **Not explained yet**
>
> - `call`: goes to a function (chapter 25)

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 health.asm
PS> gcc health.obj -o health.exe
PS> .\health.exe
Be careful!
```

> **Try it**
>
> 1. Change `HEALTH` to 0, to −5, to 30 and to 100. Predict the line each time. Is 30 dangerous or not?
> 2. Follow the program with `gdb`. After each `stepi` look at `rip`. At a jump that is taken it makes a leap.
> 3. Write `largest.asm`, which gives the largest of three numbers.

---

## Part 5: Common mistakes

- **Falling through.** The first part has no `jmp` at its end, so the second one runs too.
- **The wrong family.** `jb` for a number that can be below zero, or `jl` for an address.
- **Something between `cmp` and the jump changes the flags.** A `mov` is harmless, an `add` or `xor` is not.
- **The operands of `cmp` are read backwards.** `cmp eax, 30` with `jl` asks: is `eax` less than 30?

See every line of the programs of this chapter at work in [WEEK031a.md](WEEK031a.md).

---

## Part 6: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Choose the jump

Which jump do you write after the `cmp`? Decide first if the numbers can be below zero.

| **Jump if**                                               | **Instruction** |
| --------------------------------------------------------- | --------------- |
| `cmp eax, 5`: the temperature is above 5                  |                 |
| `cmp rax, rbx`: the address is below another one          |                 |
| `cmp eax, ecx`: both places are different                 |                 |
| `cmp eax, 100`: the speed, also backwards, is at most 100 |                 |
| `cmp eax, 200`: the size in bytes is at least 200         |                 |

### 2. Put the lines in order

The program gives the smaller one of 9 and 4. The label `.main_Done` stands in front of the last `ret`.

```nasm
[  ]  jle       .main_Done
[  ]  mov       eax, ecx
[  ]  cmp       eax, ecx
[  ]  mov       eax, 9
[  ]  mov       ecx, 4
```

### 3. Fill the gaps

The program gives 1 if the number is odd, else 0.

```nasm
mov       ecx, 37                   ; load the number
mov       eax, 1                    ; expect that it is odd
_____      ecx, 1                   ; look at the lowest bit
_____       .main_Done              ; branch if the bit is set
mov       eax, _____                ; it is even
ret                                 ; return to Windows
```

### 4. Follow the path

Change the first number and follow the program on paper. Which number comes out each time?

**`WEEK031/path.asm`**

```nasm
  mov       eax, 7                                              ; load the number
  cmp       eax, 10                                             ; compare it with 10
  jge       .main_Large                                         ; branch if greater or equal
  add       eax, 10                                             ; make it larger
  jmp       .main_Done                                          ; skip the other part
.main_Large:
  cmp       eax, 20                                             ; compare it with 20
  je        .main_Done                                          ; branch if equal
  sub       eax, 5                                              ; make it smaller
.main_Done:
  ret                                                           ; return to Windows
```

| **First number** | **Lines that run** | **Result** |
| ---------------- | ------------------ | ---------- |
| `7`              |                    |            |
| `10`             |                    |            |
| `20`             |                    |            |
| `26`             |                    |            |

### 5. Be the repair shop: the cold day

It is −3 degrees. The program should give 1, because that is colder than 5. It gives 0.

**`WEEK031/broken.asm`**

```nasm
  mov       ecx, -3                                             ; load the temperature
  mov       eax, 1                                              ; expect that it is cold
  cmp       ecx, 5                                              ; compare with the limit
  jb        .main_Done                                          ; branch if it is less
  mov       eax, 0                                              ; it is not cold
.main_Done:
  ret                                                           ; return to Windows
```

### 6. Be the repair shop: the wrong part

30 is below 50, so the program should give 10. It gives 20, for every number. One line is missing. Where?

**`WEEK031/fall.asm`**

```nasm
  mov       ecx, 30                                             ; load the number
  cmp       ecx, 50                                             ; compare with the limit
  jge       .main_Large                                         ; branch if greater or equal
.main_Small:
  mov       eax, 10                                             ; answer for a small number
.main_Large:
  mov       eax, 20                                             ; answer for a large number
  ret                                                           ; return to Windows
```

### 7. Between

Write `between.asm`. It gives 1 if a number lies between 10 and 20, both included, else 0. Test it with 9, 10, 15, 20 and 21. The edges are where mistakes live.

### 8. A leap year

A year has 366 days if it can be divided by 4. But not if it can be divided by 100. But again yes if it can be divided by 400. Write `leap.asm` and test it with 2027, 2028, 2100 and 2000.

### 9. For the game

A 2D game must keep the player on the screen. The screen has the places 0 to 99. The player stands at 95 and moves by 8. Write `screen.asm`: add the speed, and then stop at the side if the new place is too small or too large. Test it with the speed −8 and the place 3, too. You will write these six lines again for every game of your life.

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 7: Review

1. What does a jump change?
2. Which two instructions make an “if”?
3. What is the difference between `jl` and `jb`?
4. Why must the first part of an “if and else” end with `jmp`?
5. `eax` is 7. Does `cmp eax, 7` with `jge` jump? And with `jg`?
6. What does `cmovg eax, ecx` do?
7. *Chapter 17:* Which flags are 1 after `cmp` with two equal numbers?
8. *Chapter 21:* How do you ask if bit 3 of `eax` is set?
9. *Chapter 10:* Why does a wrong guess at a jump cost time?

---

## Part 8: The Programs of This Week

All programs of this chapter lie in the folder `WEEK031`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK031
```

| Program | What it does |
| --- | --- |
| [between.asm](between.asm) | Solution: is a number between 10 and 20? *(solution of an exercise)* |
| [broken.asm](broken.asm) | Exercise: this program has a mistake. Find it. |
| [door.asm](door.asm) | A door that asks three questions. |
| [fall.asm](fall.asm) | Exercise: this program has a mistake. Find it. *(solution of an exercise)* |
| [fixed.asm](fixed.asm) | Solution: the repaired program. *(solution of an exercise)* |
| [gaps.asm](gaps.asm) | Exercise: this program has gaps in the book. *(solution of an exercise)* |
| [health.asm](health.asm) | Chooses one of three messages. |
| [largest.asm](largest.asm) | Solution: finds the largest of three numbers. *(solution of an exercise)* |
| [leap.asm](leap.asm) | Solution: has a year 366 days? *(solution of an exercise)* |
| [nojump.asm](nojump.asm) | Chooses the larger number without a jump. |
| [order.asm](order.asm) | Exercise: the lines of this program are mixed in the book. *(solution of an exercise)* |
| [path.asm](path.asm) | Exercise: follow the path through this program. *(solution of an exercise)* |
| [screen.asm](screen.asm) | Solution: keeps the player on the screen. *(solution of an exercise)* |
| [shield.asm](shield.asm) | Subtracts damage, but never goes below 0. |
| [twoways.asm](twoways.asm) | Compares the same bits in two ways. |

Build a program and run it like this:

```powershell
PS> nasm -f win64 between.asm
PS> gcc between.obj -o between.exe
PS> .\between.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK031a.md](WEEK031a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [22-jumps.pdf](../textbook/steps/22-jumps.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. if in assembly jumps over the code that should not run.
2. else needs a second jump.
3. and needs two jumps that `leave`, or needs one that enters.
4. cmov chooses without a jump.

---

## Glossary

|                      |                                                              |
| -------------------- | ------------------------------------------------------------ |
| **jump**             | An instruction that writes another address into `rip`.       |
| **label**            | A name for the address of the next line.                     |
| **conditional jump** | A jump that happens only if certain flags are set.           |
| **falling through**  | Running into the next part because no jump ends the first one. |
| **short-circuit**    | Not asking the other questions when the answer is already known. |
| **conditional move** | An instruction that copies only if a condition is true.      |

---

## Additional Resources

- [Slides of this week](WEEK031-SLIDES.pdf)
- [Every step in GDB](WEEK031a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/22-jumps.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 30](../WEEK030/WEEK030.md) | [All weeks](../README.md#syllabus) | [Week 32](../WEEK032/WEEK032.md)
