# Week 62: SSE: Horizontal Sums, Measuring Speed and Data That Fits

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

- Add four numbers with one instruction
- Put data in memory so that the processor likes it
- Make a picture brighter without a single jump
- Measure how much faster your program became

This week belongs to **Chapter 44: Many numbers at once: SSE** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the second half of the chapter.

## Review from Week 61

Last week was about *SSE: Four Numbers at Once and Alignment*. You should be able to explain these sentences in your own words:

- An xmm register holds four floats or sixteen bytes
- `addps` adds all four lanes at once
- `movaps` wants an address that is divisible by 16
- Saturation stops at the end instead of starting again

---

## Part 1: From four back to one

What if you need the **sum** of the four lanes? Then the lanes must talk to each other. `haddps` adds neighbors. The *h* is for *horizontal*:

![Figure](img/WEEK062-FIG01.svg)

*`haddps xmm0, xmm0`, used two times. Now the sum is in every lane.*

So a long list is added like this: four sums at the same time, and at the end four become one.

**`WEEK062/race.asm`**

```nasm
.Add_Four_Next:
  addps     xmm0, [rax]                                         ; add four numbers
  add       rax, 16                                             ; go to the next group
  dec       r10d                                                ; one group less
  jnz       .Add_Four_Next                                      ; repeat for all
.Add_Four_Collect:
  haddps    xmm0, xmm0                                          ; four sums become two
  haddps    xmm0, xmm0                                          ; two sums become one
  ret                                                           ; return to caller
```

---

## Part 2: Is it really faster?

A programmer doesn’t believe, a programmer measures. The program `race` adds a million numbers 200 times, first one by one, then four at once. The function `clock` tells how much time the program has used. We read it before and after.

**`WEEK062/race.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern clock                                                    ; gives the time that was used
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

COUNT                         equ 1024*1024                     ; how many numbers
ROUNDS                        equ 200                           ; how often

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "one by one %.0f, four at once %.0f", 10, 0         ; both sums
Text_Time:
  db        "clock ticks: %d and %d", 10, 0                     ; both times

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
  alignb    16                                                  ; begin at a multiple of 16
Numbers:
  resd      COUNT                                               ; a million numbers
Sum_1:
  resd      1                                                   ; first sum
Sum_2:
  resd      1                                                   ; second sum

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Adds all numbers one by one.
;
; @details Each addition waits for the one before.
;
; @param   None
; @retval  xmm0  the sum
;
Add_Single:
.Add_Single_Start:
  lea       rax, [Numbers]                                      ; load address of the list
  xorps     xmm0, xmm0                                          ; nothing is added yet
  mov       r10d, COUNT                                         ; load the count
.Add_Single_Next:
  addss     xmm0, [rax]                                         ; add one number
  add       rax, 4                                              ; go to the next one
  dec       r10d                                                ; one number less
  jnz       .Add_Single_Next                                    ; repeat for all
  ret                                                           ; return to caller

;
; @brief   Adds always four numbers at once.
;
; @details At the end the four sums become one.
;
; @param   None
; @retval  xmm0  the sum
;
Add_Four:
.Add_Four_Start:
  lea       rax, [Numbers]                                      ; load address of the list
  xorps     xmm0, xmm0                                          ; four sums, all 0
  mov       r10d, COUNT/4                                       ; load the count of the groups
.Add_Four_Next:
  addps     xmm0, [rax]                                         ; add four numbers
  add       rax, 16                                             ; go to the next group
  dec       r10d                                                ; one group less
  jnz       .Add_Four_Next                                      ; repeat for all
.Add_Four_Collect:
  haddps    xmm0, xmm0                                          ; four sums become two
  haddps    xmm0, xmm0                                          ; two sums become one
  ret                                                           ; return to caller

;
; @brief   Compares both ways 200 times.
;
; @details The time is different on every computer, so only the sums are tested.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rax, [Numbers]                                      ; load address of the list
  xor       ecx, ecx                                            ; begin with number 0
.main_Fill:
  mov       dword [rax+rcx*4], __?float32?__(1.0)               ; store 1.0
  inc       ecx                                                 ; go to the next one
  cmp       ecx, COUNT                                          ; compare with the count
  jl        .main_Fill                                          ; repeat for all
.main_Single:
  call      clock                                               ; read the clock
  mov       ebx, eax                                            ; keep it
  mov       r12d, ROUNDS                                        ; load the rounds
.main_Single_Round:
  call      Add_Single                                          ; one by one
  dec       r12d                                                ; one round less
  jnz       .main_Single_Round                                  ; repeat for all
  movss     [Sum_1], xmm0                                       ; keep the sum
  call      clock                                               ; read the clock
  sub       eax, ebx                                            ; the time that has passed
  mov       r13d, eax                                           ; keep it
.main_Four:
  call      clock                                               ; read the clock
  mov       ebx, eax                                            ; keep it
  mov       r12d, ROUNDS                                        ; load the rounds
.main_Four_Round:
  call      Add_Four                                            ; four at once
  dec       r12d                                                ; one round less
  jnz       .main_Four_Round                                    ; repeat for all
  movss     [Sum_2], xmm0                                       ; keep the sum
  call      clock                                               ; read the clock
  sub       eax, ebx                                            ; the time that has passed
  mov       ebx, eax                                            ; keep it
.main_Show:
  cvtss2sd  xmm1, [Sum_1]                                       ; load the first sum
  movq      rdx, xmm1                                           ; Windows wants a copy
  cvtss2sd  xmm2, [Sum_2]                                       ; load the second sum
  movq      r8, xmm2                                            ; Windows wants a copy
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
  lea       rcx, [Text_Time]                                    ; load address of the line
  mov       edx, r13d                                           ; load the first time
  mov       r8d, ebx                                            ; load the second time
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 race.asm
PS> gcc race.obj -o race.exe
PS> .\race.exe
one by one 1048576, four at once 1048576
clock ticks: 176 and 47
```

Your times will be different, and they change a little with each run. A tick is one thousandth of a second here. So 176 became 47, nearly four times faster.

Three rules for measuring:

1. **Measure for long enough.** One round is over in a moment, and the clock is too coarse for that. So we do 200.
2. **Measure several times.** Other programs run, too. The smallest time is the most honest one.
3. **Check the result.** A fast wrong program is worthless. That’s why both sums are shown.

> **Look deeper**
>
> Why does this program add only the number 1.0? Because the sum must be exact. With numbers like 0.1 both ways would give slightly different results, since they add in a different order, and each addition rounds. Newer processors also have *AVX*: registers with 256 bits, and eight floats at once. They are called `ymm0` to `ymm15`. Your graphics card does the same with thousands of lanes. It gets a chapter of its own in chapter 59.

---

## Part 3: Data that fits

Four enemies should move. In chapter 36 every enemy was a struct: x, y, speed, health, and then the next one. To load four x into one register, you would have to collect them from four places. It is much better if **all x lie next to each other**, then all speeds:

|                     |                                                            |
| ------------------- | ---------------------------------------------------------- |
| **list of structs** | `x y speed health \| x y speed health \| x y speed health` |
| **struct of lists** | `x x x x \| y y y y \| speed speed speed speed`            |

For few things that differ a lot, take structs. They are easy to read. For thousands of equal things, such as sparks, rain or points of a picture, take lists. SSE likes them, and so does the cache.

---

## Part 4: The code of this lesson

**`WEEK062/four.asm`**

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

> **Try it**
>
> 1. Take `mulps` and then `maxps` in place of `addps` in `four`. Calculate the results before you run it.
> 2. Take `paddb` in place of `paddusb` in `bright`. What happens to the brightest points?
> 3. Which instruction makes the picture **darker** and stops at 0? Look at the names in the table and guess. Then try it.

---

## Part 5: Common mistakes

- **The address isn’t a multiple of 16.** The program crashes at `movaps`. Write `align 16` directly in front of the name.
- **The number of elements isn’t a multiple of 4.** The last round reads behind the list. Do the rest one by one, or make the list a little longer.
- **`paddd` with floats.** It adds the bits like whole numbers. For floats it is `addps`.
- **The lanes are expected in the wrong order.** The first number in memory is in the **lowest** lane.

See every line of the programs of this chapter at work in [WEEK062a.md](WEEK062a.md).

---

## Part 6: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Which lane, which number

`xmm0` holds 5, 6, 7, 8, and `xmm1` holds 1, 2, 3, 4 (lowest lane first). What is in `xmm0` after each of these, if you always begin with the same numbers? `addps`, `subps`, `mulps`, `minps`, always `xmm0, xmm1`

### 2. Does the address fit?

Which of these addresses may you use with `movaps`? `0x3000`, `0x3008`, `0x3010`, `0x3124`, `0x31F0`

### 3. How many instructions?

A picture has 320 × 200 points with one byte each. How many times must `paddusb` run to make the whole picture brighter? How often would the normal loop run?

### 4. Put the lines in order

Four enemies stand at 10, 20, 30 and 40. Their speeds are 1, 2, 3 and 4. Which number is in the third place of `Places` after that?

```nasm
[  ]  paddd     xmm0, [Steps]
[  ]  movdqa    [Places], xmm0
[  ]  movdqa    xmm0, [Places]
```

### 5. Be the repair shop

The program should copy four numbers, but it crashes. In `.data` there is first `align 16`, then a dword `Count`, and directly behind it `Numbers`. There are two ways to repair it. Find both.

**`WEEK062/broken.asm`**

```nasm
  movaps    xmm0, [Numbers]                                     ; load four numbers
  movups    [Copy], xmm0                                        ; store them
```

### 6. The dot product

Multiply in pairs and add everything: 1×5 + 2×6 + 3×7 + 4×8. Write `dot.asm` with one `mulps` and two `haddps`. You will meet this calculation again in chapter 52, where it decides if an enemy is in front of you or behind you.

### 7. The highest of eight

Find the highest of 3, 9, 4, 1, 7, 2, 8, 5 in `highest4.asm` with `maxps`. Eight numbers become four, four become two, and two become one. Look up `movhlps` and `shufps` in the instruction reference of the processor.

### 8. For the game

An explosion throws sparks. Eight of them stand at 10, 20, 30 … 80, and their speeds are 1.5, −2, 0.5, 4, 0, 1, −1 and 2.5. Move all of them for ten steps in `sparks.asm`. Two additions per step are enough. How many are needed for 4,000 sparks?

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 7: Review

1. What does SIMD mean?
2. How many floats fit into an xmm register, and how many bytes?
3. What does the *a* in `movaps` demand?
4. What is saturation?
5. Which instruction adds neighbors?
6. Name two rules for measuring time.
7. *Chapter 43:* What does `addss` do with the three upper lanes?
8. *Chapter 10:* Why does the cache like lists of equal things?
9. *Chapter 36:* What does `alignb` do in a struct?

---

## Part 8: The Programs of This Week

All programs of this chapter lie in the folder `WEEK062`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK062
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

Go to [WEEK062a.md](WEEK062a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [44-sse.pdf](../textbook/steps/44-sse.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. `shufps` and `movhlps` bring lanes together.
2. Measure before you say that something is faster.
3. Often memory is the limit and not the calculation.
4. Put data next to each other that is used together.

---

## Glossary

|                |                                                         |
| -------------- | ------------------------------------------------------- |
| **SIMD**       | One instruction calculates with several numbers.        |
| **SSE**        | The SIMD instructions for the xmm registers.            |
| **lane**       | The part of a register that holds one of the numbers.   |
| **aligned**    | The address is a multiple of a certain number, here 16. |
| **saturation** | A result stops at the highest number that fits.         |

---

## Additional Resources

- [Slides of this week](WEEK062-SLIDES.pdf)
- [Every step in GDB](WEEK062a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/44-sse.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 61](../WEEK061/WEEK061.md) | [All weeks](../README.md#syllabus) | [Week 63](../WEEK063/WEEK063.md)
