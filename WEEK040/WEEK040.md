# Week 40: Text on the Screen: printf, the Windows API and Color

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

- Use the holes in the text of `printf`
- Write text without any library, straight to the system
- Find the length of a text
- Write in color and draw with letters

This week belongs to **Chapter 28: Text on the screen** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf).

## Review from Week 39

Last week was about *The Windows x64 Calling Convention: Alignment, Shadow Space and the C Library*. You should be able to explain these sentences in your own words:

- `rsp` must be divisible by 16 before a `call`
- The caller leaves 32 bytes of shadow space
- sub `rsp`, 40 does both
- Parameter five and more lie on the stack

---

You have used `printf` in almost every program. It is time to look at both of its sides: what you can ask it to do, and what happens behind it until a letter shines on your screen.

---

## Part 1: The holes in the text

`printf` gets a text and writes it. But when it finds the sign `%`, it stops copying. The percent sign marks a hole, and the letters behind it say how to fill it. The first hole takes parameter 2, the next one parameter 3, and so on. The whole text is called the format.

| **Hole**       | **It writes**                    | **The parameter is**        |
| -------------- | -------------------------------- | --------------------------- |
| `%d`           | a decimal number with a sign     | a dword                     |
| `%u`           | a decimal number without a sign  | a dword                     |
| `%lld`, `%llu` | the same with 64 bits            | a qword                     |
| `%x`, `%X`     | hex, with small or large letters | a dword                     |
| `%c`           | one letter                       | the number of the letter    |
| `%s`           | a whole text                     | the **address** of the text |
| `%%`           | a percent sign                   | none                        |

Between the percent sign and the letter you can put a width. This program shows the number 65 in six ways:

**`WEEK040/formats.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

NUMBER                        equ 65                            ; number to show

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Decimal:
  db        "%%d    [%d]", 10, 0                                ; decimal
Text_Wide:
  db        "%%6d   [%6d]", 10, 0                               ; six places
Text_Left:
  db        "%%-6d  [%-6d]", 10, 0                              ; six places, at the left
Text_Zeros:
  db        "%%06d  [%06d]", 10, 0                              ; six places with zeros
Text_Hex:
  db        "%%X    [%X]", 10, 0                                ; hex
Text_Letter:
  db        "%%c    [%c]", 10, 0                                ; letter

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Hands the same number to printf six times.
;
; @details Only the text decides what appears.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [Text_Decimal]                                 ; load address of the line
  mov       edx, NUMBER                                         ; load the number
  call      printf                                              ; show it
  lea       rcx, [Text_Wide]                                    ; load address of the line
  mov       edx, NUMBER                                         ; load the number
  call      printf                                              ; show it
  lea       rcx, [Text_Left]                                    ; load address of the line
  mov       edx, NUMBER                                         ; load the number
  call      printf                                              ; show it
  lea       rcx, [Text_Zeros]                                   ; load address of the line
  mov       edx, NUMBER                                         ; load the number
  call      printf                                              ; show it
  lea       rcx, [Text_Hex]                                     ; load address of the line
  mov       edx, NUMBER                                         ; load the number
  call      printf                                              ; show it
  lea       rcx, [Text_Letter]                                  ; load address of the line
  mov       edx, NUMBER                                         ; load the number
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 formats.asm
PS> gcc formats.obj -o formats.exe
PS> .\formats.exe
%d    [65]
%6d   [    65]
%-6d  [65    ]
%06d  [000065]
%X    [41]
%c    [A]
```

A width of 6 makes columns that stand straight below each other. A minus moves the text to the left side of its place, and a zero fills the empty places with zeros. You will need that for every table of scores.

Look at the last line. 65 is also a letter. **The number in the register is the same in all six lines.** Only the format decides what it means. You have seen this idea since chapter 3: bits have no meaning until somebody reads them in a certain way.

> **Watch out**
>
> `printf` believes everything you say. If the format has three holes but you give two numbers, it takes whatever lies in the third place. If you write `%s` and hand over the number 7, it looks for a text at address 7, and the program crashes. Nobody checks this for you.

---

## Part 2: The end of a line, and the end of a text

Two invisible bytes stand at the end of nearly every text in this book: `10, 0`.

- **10** is the letter new line. The terminal moves to the beginning of the next line.
- **0** says: here the text ends. It is not the letter `'0'`, which has the number 48, but the number zero.

Why is an end necessary? Because the function only gets the address of the first letter. Memory has no borders between things. Without the 0, `printf` would go on and write everything that lies behind, until it finds a 0 by chance.

So how long is a text? You have to walk to the end and count:

**`WEEK040/length.asm`**

```nasm
Length:
.Length_Start:
  xor       eax, eax                                            ; no letter is counted yet
.Length_Next:
  cmp       byte [rcx+rax], 0                                   ; is this the end?
  je        .Length_Done                                        ; yes, stop
  inc       eax                                                 ; count the letter
  jmp       .Length_Next                                        ; look at the next one
.Length_Done:
  ret                                                           ; return to caller
```

This is a loop with the question at the beginning, because a text can be empty. The C library has the same function under the name `strlen`. You could have written it.

**`WEEK040/length.asm`**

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
Title:
  db        "ASSEMBLER FROM ZERO", 0                            ; title to show
Text:
  db        "%s", 10, 0                                         ; line for a text

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Counts the letters of a text.
;
; @details It walks until it finds the 0 at the end.
;
; @param   rcx  address of the text
; @retval  eax  how many letters
;
Length:
.Length_Start:
  xor       eax, eax                                            ; no letter is counted yet
.Length_Next:
  cmp       byte [rcx+rax], 0                                   ; is this the end?
  je        .Length_Done                                        ; yes, stop
  inc       eax                                                 ; count the letter
  jmp       .Length_Next                                        ; look at the next one
.Length_Done:
  ret                                                           ; return to caller

;
; @brief   Shows a title with a line below it.
;
; @details The line always fits, even if you change the title.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
.main_Title:
  lea       rcx, [Text]                                         ; load address of the line
  lea       rdx, [Title]                                        ; load address of the title
  call      printf                                              ; show it
.main_Count:
  lea       rcx, [Title]                                        ; load address of the title
  call      Length                                              ; count its letters
  mov       ebx, eax                                            ; keep the count
.main_Line:
  mov       ecx, '='                                            ; load the letter
  call      putchar                                             ; draw one piece
  dec       ebx                                                 ; one piece less
  jnz       .main_Line                                          ; repeat for the whole length
.main_End:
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
PS> nasm -f win64 length.asm
PS> gcc length.obj -o length.exe
PS> .\length.exe
ASSEMBLER FROM ZERO
===================
```

The line below the title always has the right length, because the program counts. Change the title and build again.

---

## Part 3: Without a library

What does `printf` do with the finished text? It can’t touch the screen. In chapter 11 you learned that your program runs in ring 3 and may not talk to any device. It must ask the kernel. And you can ask the kernel yourself:

**`WEEK040/direct.asm`**

```nasm
main:
.main_Push_Registers:
  sub       rsp, 56                                             ; 32 bytes, place 5, a number, 8
.main_Write:
  mov       ecx, SCREEN                                         ; load the name of the screen
  call      GetStdHandle                                        ; get its number
  mov       rcx, rax                                            ; place 1: where to
  lea       rdx, [Text]                                         ; place 2: address of the text
  mov       r8d, Text_End-Text                                  ; place 3: how many bytes
  lea       r9, [rsp+40]                                        ; place 4: how many were written
  mov       qword [rsp+32], 0                                   ; place 5: nothing special
  call      WriteFile                                           ; write them
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to Windows
```

**`WEEK040/direct.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern GetStdHandle                                             ; gives the number of the screen
extern WriteFile                                                ; writes bytes

global main                                                     ; let the linker see main

SCREEN                        equ -11                           ; name of the screen

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "Straight to the system.", 10                       ; no 0 at the end
Text_End:

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Asks Windows itself to write.
;
; @details The system wants to know how many bytes there are.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 56                                             ; 32 bytes, place 5, a number, 8
.main_Write:
  mov       ecx, SCREEN                                         ; load the name of the screen
  call      GetStdHandle                                        ; get its number
  mov       rcx, rax                                            ; place 1: where to
  lea       rdx, [Text]                                         ; place 2: address of the text
  mov       r8d, Text_End-Text                                  ; place 3: how many bytes
  lea       r9, [rsp+40]                                        ; place 4: how many were written
  mov       qword [rsp+32], 0                                   ; place 5: nothing special
  call      WriteFile                                           ; write them
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 direct.asm
PS> gcc direct.obj -o direct.exe
PS> .\direct.exe
Straight to the system.
```

On Windows the way leads through a file of the system, `kernel32.dll`. `GetStdHandle` gives you a handle, a number that stands for an open device or file. The name −11 means “the screen of this program”. Then `WriteFile` writes bytes to this handle. The same function writes to files, too. For Windows the screen is just another place to put bytes.

`WriteFile` has five parameters. The fourth one is an address: there it stores how many bytes were really written. The fifth one lies on the stack at `[rsp+32]`, as you learned in the last chapter.

And inside `WriteFile`, some functions deeper, stands the instruction `syscall`. It changes to ring 0. Windows does not promise which number means “write”, and it has changed from version to version. So on Windows programs use the functions, and never `syscall` itself.

Notice that this text has no 0 at its end. The system does not look for one. It wants the number of bytes. NASM calculates it: `Text_End-Text` is the distance between two labels.

---

## Part 4: From the kernel to the light

The bytes are not visible yet. The kernel hands them to the terminal, the program that owns the window. The terminal keeps a grid of places in memory, for example 120 columns and 30 rows. Each byte that comes in changes this grid. Here is the rest of the way:

![Figure](img/WEEK040-FIG01.svg)

*The way of one letter.*

The shape of the letter comes from a font, a file with drawings of all letters. The terminal draws it with colored points into a picture. The graphics card holds this picture in its memory and sends it to the screen again and again, 60 times per second or more. In each point of the screen three small lights get their brightness: red, green and blue. When you make your own window in chapter 47, you will do the work of the terminal yourself.

> **Look deeper**
>
> The way through the kernel is slow compared with normal instructions. So `printf` doesn’t ask the kernel for each letter. It collects bytes in a piece of memory, a buffer, and sends them together. When the program ends normally, everything that is left is sent. If your program crashes, the last lines can be missing on the screen, although `printf` was called. Remember that when you look for a mistake.

---

## Part 5: Color

The terminal knows more than letters. If it finds the byte 27, it expects an order. Behind it comes `[`, a number, and a letter that ends the order. These rows are called escape codes.

**`WEEK040/colors.asm`**

```nasm
  db        27, "[31mred ", 27, "[32mgreen ", 27, "[34mblue"    ; three colors
  db        27, "[0m normal", 10, 0                             ; back to normal
```

![Figure](img/WEEK040-FIG02.svg)

| **Behind the 27** | **What happens** | **Behind the 27** | **What happens**        |
| ----------------- | ---------------- | ----------------- | ----------------------- |
| `[31m`            | red              | `[0m`             | back to normal          |
| `[32m`            | green            | `[1m`             | bold                    |
| `[33m`            | yellow           | `[2J`             | clears the window       |
| `[34m`            | blue             | `[5;9H`           | goes to row 5, column 9 |

With the last one you can write at any place of the window. Whole games were made with nothing else.

---

## Part 6: The code of this lesson

**`WEEK040/length.asm`**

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
Title:
  db        "ASSEMBLER FROM ZERO", 0                            ; title to show
Text:
  db        "%s", 10, 0                                         ; line for a text

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Counts the letters of a text.
;
; @details It walks until it finds the 0 at the end.
;
; @param   rcx  address of the text
; @retval  eax  how many letters
;
Length:
.Length_Start:
  xor       eax, eax                                            ; no letter is counted yet
.Length_Next:
  cmp       byte [rcx+rax], 0                                   ; is this the end?
  je        .Length_Done                                        ; yes, stop
  inc       eax                                                 ; count the letter
  jmp       .Length_Next                                        ; look at the next one
.Length_Done:
  ret                                                           ; return to caller

;
; @brief   Shows a title with a line below it.
;
; @details The line always fits, even if you change the title.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
.main_Title:
  lea       rcx, [Text]                                         ; load address of the line
  lea       rdx, [Title]                                        ; load address of the title
  call      printf                                              ; show it
.main_Count:
  lea       rcx, [Title]                                        ; load address of the title
  call      Length                                              ; count its letters
  mov       ebx, eax                                            ; keep the count
.main_Line:
  mov       ecx, '='                                            ; load the letter
  call      putchar                                             ; draw one piece
  dec       ebx                                                 ; one piece less
  jnz       .main_Line                                          ; repeat for the whole length
.main_End:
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
> 1. Change the title to your own name.
> 2. Remove the 0 behind the title. What appears? Why is it different on another computer?
> 3. Take the program `room` from chapter 23 and make the walls green. You need the escape code before the first letter only.

---

## Part 7: Common mistakes

- **The 0 at the end is missing.** Strange letters appear behind your text.
- **`%s` with a number, or `%d` with an address.**
- **A single percent sign in the text.** `100% sure` starts a hole. Write `100%% sure`.
- **`'0'` and `0`.** The first one is the digit on the screen, with the number 48.

See every line of the programs of this chapter at work in [WEEK040a.md](WEEK040a.md).

---

## Part 8: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Be printf

Write what appears. Use a small box for each space, so that you can count them.

| **Format**               | **Output** |
| ------------------------ | ---------- |
| `[%d]` with −5           |            |
| `[%5d]` with 42          |            |
| `[%-5d]` with 42         |            |
| `[%05d]` with 42         |            |
| `[%X]` with 255          |            |
| `[%c%c]` with 72 and 105 |            |
| `[%d%%]` with 50         |            |

### 2. Put the lines in order

The program shows *Ada has 3 keys*. Three of the lines may change their places.

```nasm
[  ]  call      printf
[  ]  lea       rdx, [Name]
[  ]  ret
[  ]  sub       rsp, 40
[  ]  mov       r8d, 3
[  ]  xor       eax, eax
[  ]  add       rsp, 40
[  ]  lea       rcx, [Text]
```

### 3. Be the repair shop

The program should show *level 7*. It crashes inside `printf`. Which single letter is wrong? And why does it crash, and not just show nonsense?

**`WEEK040/broken.asm`**

```nasm
Text:
  db        "level %s", 10, 0                                   ; line with one hole
```

```nasm
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, 7                                              ; load the number of the level
  call      printf                                              ; show it
```

### 4. How many bytes?

How many bytes does each text need in memory? What would `Length` give?

| **Text**         | **Bytes** | **Length** |
| ---------------- | --------- | ---------- |
| `db "Hi", 0`     |           |            |
| `db "Hi", 10, 0` |           |            |
| `db 0`           |           |            |
| `db "100", 0`    |           |            |

### 5. A table of scores

Write `scores.asm`. Ada has 12,500 points, Grace has 980 and Alan has 42. The names stand at the left side in a column with 8 places, the points at the right side in a column with 6 places.

### 6. A chessboard

Write `checker.asm`, which draws 8 rows with 8 places. A place is dark, `#`, if row plus column is an odd number. Else it is a `.`. Which instruction tells you if a number is odd?

### 7. For the game

Every game shows the health as a bar. Write a function `Show_Bar` that gets a number from 0 to 100 and draws ten places between `[` and `]`. 65 becomes `[######----]`. First calculate how many places are full. Then one loop is enough: in each round it decides between `#` and `-`.

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 9: Review

1. What does `printf` do when it finds `%d`?
2. What is the difference between the bytes 0, 10 and 48?
3. How does `Length` know where a text ends?
4. What is a handle?
5. Why can the last lines be missing if a program crashes?
6. Which byte begins an escape code?
7. *Chapter 27:* Which register holds the address of the format, and which one the first number?
8. *Chapter 23:* Why does the loop in `Length` ask before it counts?
9. *Chapter 11:* What is the difference between ring 0 and ring 3?

---

## Part 10: The Programs of This Week

All programs of this chapter lie in the folder `WEEK040`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK040
```

| Program | What it does |
| --- | --- |
| [broken.asm](broken.asm) | Exercise: this program has a mistake. Find it. |
| [checker.asm](checker.asm) | Solution: draws a small chessboard. *(solution of an exercise)* |
| [colors.asm](colors.asm) | Writes in red, green and blue. |
| [direct.asm](direct.asm) | Writes text without any library. |
| [fixed.asm](fixed.asm) | Solution: the repaired program. *(solution of an exercise)* |
| [formats.asm](formats.asm) | Shows one number in many ways. |
| [healthbar.asm](healthbar.asm) | Solution: a bar that shows the health. *(solution of an exercise)* |
| [length.asm](length.asm) | Counts letters and draws a line of the same length. |
| [order.asm](order.asm) | Exercise: the lines of this program are mixed in the book. *(solution of an exercise)* |
| [scores.asm](scores.asm) | Solution: a table of scores in straight columns. *(solution of an exercise)* |

Build a program and run it like this:

```powershell
PS> nasm -f win64 broken.asm
PS> gcc broken.obj -o broken.exe
PS> .\broken.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK040a.md](WEEK040a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [28-output.pdf](../textbook/steps/28-output.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. `printf` fills the holes in a text.
2. 10 is the code that begins a new line.
3. A text for C ends with a zero.
4. `WriteFile` needs to know the length.
5. Escape codes change the color of the terminal.

---

## Glossary

|                 |                                                        |
| --------------- | ------------------------------------------------------ |
| **format**      | The text for `printf`, with holes for the numbers.     |
| **new line**    | The byte 10. It begins a new line.                     |
| **handle**      | A number that stands for an open device or file.       |
| **terminal**    | The program that owns the window with your text.       |
| **font**        | A file with drawings of all letters.                   |
| **buffer**      | Memory in which data waits until it is used.           |
| **escape code** | An order to the terminal that begins with the byte 27. |

---

## Additional Resources

- [Slides of this week](WEEK040-SLIDES.pdf)
- [Every step in GDB](WEEK040a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/28-output.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 39](../WEEK039/WEEK039.md) | [All weeks](../README.md#syllabus) | [Week 41](../WEEK041/WEEK041.md)
