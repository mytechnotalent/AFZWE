# Week 41: Input from the Keyboard: scanf, Lines of Text and Checking the Player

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

- Tell the way of a key from your finger to your program
- Read numbers with `scanf`, and check if it worked
- Read a line of text without ever writing too much
- Turn digits into a number by hand

This week belongs to **Chapter 29: Input from the keyboard** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf).

## Review from Week 40

Last week was about *Text on the Screen: printf, the Windows API and Color*. You should be able to explain these sentences in your own words:

- `printf` fills the holes in a text
- 10 is the code that begins a new line
- A text for C ends with a zero
- `WriteFile` needs to know the length
- Escape codes change the color of the terminal

---

A program that only talks is a film. A program that listens is a game. In this chapter your programs begin to listen.

---

## Part 1: The way of a key

You press the key *A*. What happens?

1. Below the key two pieces of metal touch, and a current flows. A tiny processor in the keyboard looks at all keys about a thousand times per second. It notices the change.
2. It sends a message through the cable or through the air: *key number 4 is down*. It doesn’t know which letter is printed on the key.
3. In the computer the message causes an interrupt. The processor finishes its current instruction, puts its place aside and jumps into the kernel. That is like somebody tapping on your shoulder while you read.
4. The kernel looks up which letter belongs to this key in your language, and if `Shift` is held down. Then it gives the letter to the program whose window is in front. That is your terminal.
5. The terminal shows the letter and **collects** it. Only when you press `Enter` does your program get the whole line.

![Figure](img/WEEK041-FIG01.svg)

*From the finger to the program.*

The last step is important. The waiting line has a good side: the player can correct mistakes with the backspace key. But a real game can’t wait for `Enter`. In chapter 48 you will ask directly if a key is down.

And what does your program do while nobody types? Nothing at all. The kernel lets it sleep and gives the processor to others. It wakes up when the line is there.

---

## Part 2: scanf: the mirror of printf

`scanf` reads what `printf` writes. It uses the same holes. But it has to **put** the number somewhere. So it doesn’t want the number, it wants an **address**, as you know from chapter 26:

**`WEEK041/double.asm`**

```nasm
.main_Ask:
  lea       rcx, [Text_Ask]                                     ; load address of the line
  call      printf                                              ; show it
  lea       rcx, [Format]                                       ; load address of the format
  lea       rdx, [Number]                                       ; load address of the number
  call      scanf                                               ; wait for the number
.main_Check:
  cmp       eax, 1                                              ; was one number understood?
  jne       .main_Wrong                                         ; no, complain
```

**`WEEK041/double.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen
extern scanf                                                    ; reads and understands input

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Ask:
  db        "A number, please: ", 0                             ; question
Format:
  db        "%d", 0                                             ; what scanf should look for
Text_Answer:
  db        "Twice as much is %d", 10, 0                        ; answer
Text_Wrong:
  db        "That is not a number.", 10, 0                      ; line for nonsense

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Number:
  resd      1                                                   ; the number that was typed

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Asks for a number and shows its double.
;
; @details scanf gives back how many numbers it understood.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
.main_Ask:
  lea       rcx, [Text_Ask]                                     ; load address of the line
  call      printf                                              ; show it
  lea       rcx, [Format]                                       ; load address of the format
  lea       rdx, [Number]                                       ; load address of the number
  call      scanf                                               ; wait for the number
.main_Check:
  cmp       eax, 1                                              ; was one number understood?
  jne       .main_Wrong                                         ; no, complain
.main_Answer:
  mov       edx, [Number]                                       ; load the number
  add       edx, edx                                            ; double it
  lea       rcx, [Text_Answer]                                  ; load address of the answer
  jmp       .main_Show                                          ; skip the other part
.main_Wrong:
  lea       rcx, [Text_Wrong]                                   ; load address of the bad line
.main_Show:
  call      printf                                              ; show the chosen line
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 double.asm
PS> gcc double.obj -o double.exe
PS> .\double.exe
A number, please: 21
Twice as much is 42
```

`scanf` waits for the line, skips spaces, reads digits as long as there are any, and stores the number. Then it returns **how many holes it could fill**. We had one hole, so 1 is good. If somebody types *hello*, it gives back 0 and stores nothing:

```powershell
PS> .\double.exe
A number, please: hello
That is not a number.
```

**Never trust input.** Not because players are evil, but because they are people. They press the wrong key, they leave the line empty, the cat walks over the keyboard. A good program expects that.

> **Stop and predict**
>
> Somebody types `12 34` and presses `Enter`. Which number does the program double? And where is the rest?
>
> My answer: \_\_\_\_\_\_\_\_

It doubles 12. The rest, a space, `34` and the new line, is still waiting. The next `scanf` would take 34 without asking anybody. That explains many strange effects: the input is one long row of letters, and every function only takes what it needs from its front.

---

## Part 3: Letter by letter

`getchar` takes a single letter from this row and gives its number in `eax`. The `Enter` key gives 10. If there is no more input, it gives −1. That happens when the input comes from a file, or if you press `Ctrl` and `Z` and then `Enter`.

With it we build a function that reads a whole line of text:

**`WEEK041/name.asm`**

```nasm
Read_Line:
.Read_Line_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the address
  lea       r13d, [rdx-1]                                       ; keep the size, without the 0
  mov       r12d, 0                                             ; no letter is read yet
.Read_Line_Next:
  call      getchar                                             ; read one letter
  cmp       eax, NEW_LINE                                       ; was it the Enter key?
  je        .Read_Line_Done                                     ; yes, the line is complete
  cmp       eax, NO_MORE                                        ; is there no more input?
  je        .Read_Line_Done                                     ; yes, stop
  cmp       r12d, r13d                                          ; is the room full?
  jge       .Read_Line_Next                                     ; yes, forget the letter
  mov       [rbx+r12], al                                       ; store the letter
  inc       r12d                                                ; count it
  jmp       .Read_Line_Next                                     ; go on
.Read_Line_Done:
  mov       byte [rbx+r12], 0                                   ; end the text
  mov       eax, r12d                                           ; load the count
.Read_Line_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller
```

**`WEEK041/name.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern getchar                                                  ; reads one letter
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

NEW_LINE                      equ 10                            ; code of the Enter key
NO_MORE                       equ -1                            ; what getchar gives at the end
SIZE                          equ 16                            ; room for 15 letters and a 0

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Ask:
  db        "What is your name? ", 0                            ; question
Text_Hello:
  db        "Hello, %s! Your name has %d letters.", 10, 0       ; answer

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Name:
  resb      SIZE                                                ; the name that was typed

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Reads one line from the keyboard.
;
; @details It never writes more than fits, and it always ends with a 0.
;
; @param   rcx  address of the room
; @param   edx  size of the room in bytes
; @retval  eax  how many letters
;
Read_Line:
.Read_Line_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the address
  lea       r13d, [rdx-1]                                       ; keep the size, without the 0
  mov       r12d, 0                                             ; no letter is read yet
.Read_Line_Next:
  call      getchar                                             ; read one letter
  cmp       eax, NEW_LINE                                       ; was it the Enter key?
  je        .Read_Line_Done                                     ; yes, the line is complete
  cmp       eax, NO_MORE                                        ; is there no more input?
  je        .Read_Line_Done                                     ; yes, stop
  cmp       r12d, r13d                                          ; is the room full?
  jge       .Read_Line_Next                                     ; yes, forget the letter
  mov       [rbx+r12], al                                       ; store the letter
  inc       r12d                                                ; count it
  jmp       .Read_Line_Next                                     ; go on
.Read_Line_Done:
  mov       byte [rbx+r12], 0                                   ; end the text
  mov       eax, r12d                                           ; load the count
.Read_Line_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Reads a name and shows it.
;
; @details A name that is too long is cut off.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
.main_Ask:
  lea       rcx, [Text_Ask]                                     ; load address of the line
  call      printf                                              ; show it
  lea       rcx, [Name]                                         ; load address of the room
  mov       edx, SIZE                                           ; load its size
  call      Read_Line                                           ; read the name
  mov       ebx, eax                                            ; keep the count
.main_Answer:
  lea       rcx, [Text_Hello]                                   ; load address of the line
  lea       rdx, [Name]                                         ; load address of the name
  mov       r8d, ebx                                            ; load the count
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 name.asm
PS> gcc name.obj -o name.exe
PS> .\name.exe
What is your name? Ada
Hello, Ada! Your name has 3 letters.
```

Now read the two lines behind the comment “is the room full?”. `Name` has room for 16 bytes. If somebody types 500 letters, the function goes on reading but stores nothing more. Without this question the letters would run over everything that lies behind `Name`. You saw in chapter 26 what that means.

The function gets the size of the room from its caller, because it can’t know it. **Whoever writes into memory must know how much of it there is.** The C library once had a function `gets` that read a line without knowing the size. It caused so much damage that it was removed from the language.

---

## Part 4: From digits to a number

The row of letters `507` is not the number 507. It is three bytes: `35 30 37` in hex. In chapter 24 you turned a number into letters. Here is the way back:

Begin with 0. For each digit: multiply what you have by 10, and add the digit.

| **Letter** | **minus `'0'`** | **old number × 10 + digit** | **new number** |
| ---------- | --------------- | --------------------------- | -------------- |
| `'5'` = 53 | 5               | 0 × 10 + 5                  | 5              |
| `'0'` = 48 | 0               | 5 × 10 + 0                  | 50             |
| `'7'` = 55 | 7               | 50 × 10 + 7                 | 507            |

**`WEEK041/digits.asm`**

```nasm
To_Number:
.To_Number_Start:
  xor       eax, eax                                            ; begin with 0
.To_Number_Next:
  movzx     r10d, byte [rcx]                                    ; load one letter
  sub       r10d, '0'                                           ; turn it into a digit
  cmp       r10d, 9                                             ; is it a digit?
  ja        .To_Number_Done                                     ; no, stop
  imul      eax, eax, 10                                        ; move all digits to the left
  add       eax, r10d                                           ; add the new one
  inc       rcx                                                 ; go to the next letter
  jmp       .To_Number_Next                                     ; go on
.To_Number_Done:
  ret                                                           ; return to caller
```

There is a beautiful trick in it. Is a letter a digit? That needs two questions: is it at least `'0'`, and is it at most `'9'`? But after subtracting `'0'` one is enough. Letters **before** `'0'` become numbers below zero. Seen without a sign these are gigantic numbers. So `ja` with 9 catches both sides at once.

---

## Part 5: The code of this lesson

**`WEEK041/name.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern getchar                                                  ; reads one letter
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

NEW_LINE                      equ 10                            ; code of the Enter key
NO_MORE                       equ -1                            ; what getchar gives at the end
SIZE                          equ 16                            ; room for 15 letters and a 0

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Ask:
  db        "What is your name? ", 0                            ; question
Text_Hello:
  db        "Hello, %s! Your name has %d letters.", 10, 0       ; answer

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Name:
  resb      SIZE                                                ; the name that was typed

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Reads one line from the keyboard.
;
; @details It never writes more than fits, and it always ends with a 0.
;
; @param   rcx  address of the room
; @param   edx  size of the room in bytes
; @retval  eax  how many letters
;
Read_Line:
.Read_Line_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the address
  lea       r13d, [rdx-1]                                       ; keep the size, without the 0
  mov       r12d, 0                                             ; no letter is read yet
.Read_Line_Next:
  call      getchar                                             ; read one letter
  cmp       eax, NEW_LINE                                       ; was it the Enter key?
  je        .Read_Line_Done                                     ; yes, the line is complete
  cmp       eax, NO_MORE                                        ; is there no more input?
  je        .Read_Line_Done                                     ; yes, stop
  cmp       r12d, r13d                                          ; is the room full?
  jge       .Read_Line_Next                                     ; yes, forget the letter
  mov       [rbx+r12], al                                       ; store the letter
  inc       r12d                                                ; count it
  jmp       .Read_Line_Next                                     ; go on
.Read_Line_Done:
  mov       byte [rbx+r12], 0                                   ; end the text
  mov       eax, r12d                                           ; load the count
.Read_Line_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Reads a name and shows it.
;
; @details A name that is too long is cut off.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
.main_Ask:
  lea       rcx, [Text_Ask]                                     ; load address of the line
  call      printf                                              ; show it
  lea       rcx, [Name]                                         ; load address of the room
  mov       edx, SIZE                                           ; load its size
  call      Read_Line                                           ; read the name
  mov       ebx, eax                                            ; keep the count
.main_Answer:
  lea       rcx, [Text_Hello]                                   ; load address of the line
  lea       rdx, [Name]                                         ; load address of the name
  mov       r8d, ebx                                            ; load the count
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

> **Try it**
>
> 1. Type a name with 40 letters. How many are shown?
> 2. Change the greeting: if the name has no letters, the program should say *Hello, stranger!*
> 3. `digits` works with a fixed text. Take `Read_Line` and `To_Number` together, and read a real number with your own code.

---

## Part 6: Common mistakes

- **The number and not its address goes to `scanf`.** The program crashes as soon as you press `Enter`.
- **The answer of `scanf` is not checked.** The program goes on with an old number.
- **An endless loop after wrong input.** `scanf` doesn’t take the wrong letters away. The next call finds them again. You have to remove them yourself.
- **Room for 16 letters and 16 letters stored.** The 0 at the end needs a place, too.

See every line of the programs of this chapter at work in [WEEK041a.md](WEEK041a.md).

---

## Part 7: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Which one is it?

| **You want to read**     | **Function** |
| ------------------------ | ------------ |
| one whole number         |              |
| one single letter        |              |
| a line with spaces in it |              |

### 2. Put the lines in order

The program reads a number and gives it to Windows.

```nasm
[  ]  call      scanf
[  ]  ret
[  ]  lea       rcx, [Format]
[  ]  mov       eax, [Number]
[  ]  sub       rsp, 40
[  ]  add       rsp, 40
[  ]  lea       rdx, [Number]
```

### 3. Be the repair shop

You type 42, press `Enter`, and the program crashes. The number is 7 at the start. To which address does `scanf` try to write? One instruction must be changed.

**`WEEK041/broken.asm`**

```nasm
  lea       rcx, [Format]                                       ; load address of the format
  mov       edx, [Number]                                       ; load the number
  call      scanf                                               ; wait for the number
  mov       eax, [Number]                                       ; load the number
```

### 4. Trace it

The text is `"209"`. Follow the function `To_Number`.

| **Round** | **Letter** | **`r10d` after `sub`** | **`eax` at the end** |
| --------- | ---------- | ---------------------- | -------------------- |
| 1         |            |                        |                      |
| 2         |            |                        |                      |
| 3         |            |                        |                      |
| 4         |            |                        |                      |

### 5. What is left?

The player types `7 up` and `Enter`. The program calls `scanf` with `%d`, and then `getchar` three times. What does each call give?

### 6. Adding

Write `adding.asm`. It reads numbers until you type 0, and then shows the sum. It should also end if the input is not a number.

### 7. Yes or no

Write `yesno.asm`. It asks *Play again? (y/n)* and waits until the player types `y` or `n`. All other letters are ignored. Then it says *Here we go!* or *Goodbye!*

### 8. For the game

Your first moving player! Write `walk.asm`. The room has 10 columns and 4 rows. The player is an `@` in column 4 and row 1. The keys `w`, `a`, `s` and `d` move it, and `q` ends the program. After each move the room is drawn again. The player can never leave the room. You have everything already: the nested loops of chapter 23, the function `Clamp` of chapter 25, and `getchar`. Draw a plan first: which functions do you need?

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 8: Review

1. What is an interrupt?
2. Why does `scanf` need an address?
3. What does `scanf` give back?
4. Who guarantees that `Read_Line` doesn’t write too much?
5. How do you turn the letter `'8'` into the number 8?
6. What does `getchar` give at the end of the input?
7. *Chapter 28:* Which byte ends a text?
8. *Chapter 22:* Why does `ja` catch numbers below zero here?
9. *Chapter 26:* What is a buffer overflow?

---

## Part 9: The Programs of This Week

All programs of this chapter lie in the folder `WEEK041`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK041
```

| Program | What it does |
| --- | --- |
| [adding.asm](adding.asm) | Solution: adds numbers until you type 0. *(solution of an exercise)* |
| [broken.asm](broken.asm) | Exercise: this program has a mistake. Find it. |
| [digits.asm](digits.asm) | Turns text into a number by hand. |
| [double.asm](double.asm) | Reads a number and doubles it. |
| [name.asm](name.asm) | Asks for a name and greets. |
| [order.asm](order.asm) | Exercise: the lines of this program are mixed in the book. *(solution of an exercise)* |
| [walk.asm](walk.asm) | Solution: walks through a room with four keys. *(solution of an exercise)* |
| [yesno.asm](yesno.asm) | Solution: asks until the answer is y or n. *(solution of an exercise)* |

Build a program and run it like this:

```powershell
PS> nasm -f win64 adding.asm
PS> gcc adding.obj -o adding.exe
PS> .\adding.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK041a.md](WEEK041a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [29-input.pdf](../textbook/steps/29-input.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. `scanf` needs the address of a variable.
2. Its result says how many numbers it could read.
3. Never trust what comes from outside.
4. Give every read a limit.
5. A digit minus the code of 0 is a number.

---

## Glossary

|                  |                                                              |
| ---------------- | ------------------------------------------------------------ |
| **interrupt**    | A signal that makes the processor stop its work and jump into the kernel. |
| **input**        | Everything that comes into a program from outside.           |
| **end of input** | `getchar` gives −1, because nothing more will come.          |

---

## Additional Resources

- [Slides of this week](WEEK041-SLIDES.pdf)
- [Every step in GDB](WEEK041a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/29-input.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 40](../WEEK040/WEEK040.md) | [All weeks](../README.md#syllabus) | [Week 42](../WEEK042/WEEK042.md)
