# Week 48: Text: ASCII, UTF-8, UTF-16 and Numbers as Letters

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

- Explain ASCII, UTF-8 and UTF-16 bit by bit
- Change, compare and search texts
- Turn a number into text with your own function
- Say how long a text is, and why there are two answers

This week belongs to **Chapter 35: Text: ASCII, UTF-8 and UTF-16** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf).

## Review from Week 47

Last week was about *Arrays: One Name for a Thousand Numbers*. You should be able to explain these sentences in your own words:

- address = start + index times size
- The first element has index 0
- Bytes, words, dwords and qwords need the steps 1, 2, 4 and 8
- To insert, move the elements from the end
- index = row times width plus column

---

There is no letter in your computer. Not one. There are only numbers, and an agreement of people about which number means which letter. In this chapter you look at this agreement, and you write your own tools for text.

---

## Part 1: ASCII: the first agreement

In 1963 American engineers made a table with 128 places, numbered from 0 to 127. It is called ASCII. Seven bits are enough for it.

**`WEEK048/codes.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Phrase:
  db        "Hi, Ada!", 0                                       ; text to look at
Text:
  db        "%c  %3d  %02X", 10, 0                              ; line for one letter

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Walks through a text byte by byte.
;
; @details rbx is the address of the letter.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rbx, [Phrase]                                       ; load address of the text
.main_Next:
  movzx     edx, byte [rbx]                                     ; load one letter
  cmp       edx, 0                                              ; is this the end?
  je        .main_Pop_Registers                                 ; yes, stop
  mov       r8d, edx                                            ; the same as a decimal number
  mov       r9d, edx                                            ; and as a hex number
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
  inc       rbx                                                 ; go to the next letter
  jmp       .main_Next                                          ; repeat
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 codes.asm
PS> gcc codes.obj -o codes.exe
PS> .\codes.exe
H   72  48
i  105  69
,   44  2C
    32  20
A   65  41
d  100  64
a   97  61
!   33  21
```

The table was made by clever people. Look at its order:

| **Decimal** | **Hex**      | **Binary** | **What lives there**                                         |
| ----------- | ------------ | ---------- | ------------------------------------------------------------ |
| 0 to 31     | `00` to `1F` | `00x xxxx` | orders and not letters: 10 is a new line, 27 begins an escape code |
| 48 to 57    | `30` to `39` | `011 xxxx` | the digits. The last four bits are the digit itself!         |
| 65 to 90    | `41` to `5A` | `10x xxxx` | the large letters. A is 1, B is 2 in the last five bits      |
| 97 to 122   | `61` to `7A` | `11x xxxx` | the small letters, with the same last five bits              |

So a large and a small letter differ in **one single bit**, bit 5, which has the value 32. To make a text large, you clear this bit. To make it small, you set it:

![Figure](img/WEEK048-FIG01.svg)

*Only bit 5 is different.*

**`WEEK048/upper.asm`**

```nasm
To_Upper:
.To_Upper_Next:
  movzx     eax, byte [rcx]                                     ; load one letter
  cmp       eax, 0                                              ; is this the end?
  je        .To_Upper_Done                                      ; yes, stop
  cmp       eax, 'a'                                            ; is it before a?
  jb        .To_Upper_Skip                                      ; then leave it alone
  cmp       eax, 'z'                                            ; is it behind z?
  ja        .To_Upper_Skip                                      ; then leave it alone
  and       byte [rcx], ~32                                     ; clear bit 5
.To_Upper_Skip:
  inc       rcx                                                 ; go to the next letter
  jmp       .To_Upper_Next                                      ; repeat
.To_Upper_Done:
  ret                                                           ; return to caller
```

**`WEEK048/upper.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Phrase:
  db        "Level 7: the server room", 10, 0                   ; text to change

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Makes all letters of a text large.
;
; @details It changes the text itself. Only a to z are touched.
;
; @param   rcx  address of the text
; @retval  None
;
To_Upper:
.To_Upper_Next:
  movzx     eax, byte [rcx]                                     ; load one letter
  cmp       eax, 0                                              ; is this the end?
  je        .To_Upper_Done                                      ; yes, stop
  cmp       eax, 'a'                                            ; is it before a?
  jb        .To_Upper_Skip                                      ; then leave it alone
  cmp       eax, 'z'                                            ; is it behind z?
  ja        .To_Upper_Skip                                      ; then leave it alone
  and       byte [rcx], ~32                                     ; clear bit 5
.To_Upper_Skip:
  inc       rcx                                                 ; go to the next letter
  jmp       .To_Upper_Next                                      ; repeat
.To_Upper_Done:
  ret                                                           ; return to caller

;
; @brief   Changes a text and shows it.
;
; @details The text lies in .data, so it can be changed.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [Phrase]                                       ; load address of the text
  call      To_Upper                                            ; change it
  lea       rcx, [Phrase]                                       ; load address of the line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 upper.asm
PS> gcc upper.obj -o upper.exe
PS> .\upper.exe
LEVEL 7: THE SERVER ROOM
```

Without the two questions the digits and signs would change as well. `7` is `0011 0111`. It has bit 5 set. Cleared, it would become 23, and that is an order and no letter.

---

## Part 2: Comparing texts

Are two texts equal? The processor can compare two numbers, but no texts. `cmp` with two labels would only compare the **addresses**. So you go through both, letter by letter, until something is different or until both end:

**`WEEK048/compare.asm`**

```nasm
Is_Equal:
.Is_Equal_Next:
  movzx     eax, byte [rcx]                                     ; load a letter of the first one
  cmp       al, [rdx]                                           ; compare with the second one
  jne       .Is_Equal_No                                        ; they are different
  inc       rcx                                                 ; go on in the first text
  inc       rdx                                                 ; go on in the second text
  cmp       al, 0                                               ; was this the end?
  jne       .Is_Equal_Next                                      ; no, go on
  mov       eax, 1                                              ; all letters are equal
  ret                                                           ; return to caller
.Is_Equal_No:
```

The end needs no question of its own. If one text is shorter, its 0 meets a letter of the other one, and they are different. If both reach their 0 together, all letters before were equal.

**`WEEK048/compare.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Word_0:
  db        "take", 0                                           ; command 0
Word_1:
  db        "open", 0                                           ; command 1
Word_2:
  db        "openly", 0                                         ; command 2
Words:
  dq        Word_0, Word_1, Word_2                              ; addresses of all commands
Typed:
  db        "open", 0                                           ; what the player types
Text:
  db        "command %d: %d", 10, 0                             ; line for one command

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Compares two texts letter by letter.
;
; @details Both are equal if they end at the same place.
;
; @param   rcx  address of the first text
; @param   rdx  address of the second text
; @retval  eax  1 if they are equal, else 0
;
Is_Equal:
.Is_Equal_Next:
  movzx     eax, byte [rcx]                                     ; load a letter of the first one
  cmp       al, [rdx]                                           ; compare with the second one
  jne       .Is_Equal_No                                        ; they are different
  inc       rcx                                                 ; go on in the first text
  inc       rdx                                                 ; go on in the second text
  cmp       al, 0                                               ; was this the end?
  jne       .Is_Equal_Next                                      ; no, go on
  mov       eax, 1                                              ; all letters are equal
  ret                                                           ; return to caller
.Is_Equal_No:
  xor       eax, eax                                            ; the answer is no
  ret                                                           ; return to caller

;
; @brief   Compares the typed word with three commands.
;
; @details ebx is the number of the command.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ebx, 0                                              ; begin with command 0
.main_Next:
  lea       rax, [Words]                                        ; load address of the list
  mov       rcx, [rax+rbx*8]                                    ; load address of one command
  lea       rdx, [Typed]                                        ; load address of the typed word
  call      Is_Equal                                            ; are they equal?
  mov       r8d, eax                                            ; load the answer
  mov       edx, ebx                                            ; load the number
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
  inc       ebx                                                 ; go to the next command
  cmp       ebx, 3                                              ; compare with the count
  jl        .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 compare.asm
PS> gcc compare.obj -o compare.exe
PS> .\compare.exe
command 0: 0
command 1: 1
command 2: 0
```

Here you also see an **array of addresses**. Texts have different lengths, so they can’t be the elements of an array. But their addresses all have 8 bytes:

**`WEEK048/compare.asm`**

```nasm
Words:
  dq        Word_0, Word_1, Word_2                              ; addresses of all commands
```

---

## Part 3: From a number to text

In chapter 29 you turned `507` into a number. In chapter 24 you went the other way with the help of the stack. Here is a version that writes directly into memory. The last digit comes out first, so the function begins at the **end** of the room and walks to the front:

**`WEEK048/to_text.asm`**

```nasm
To_Text:
.To_Text_Start:
  mov       eax, ecx                                            ; load the number
  mov       r10, rdx                                            ; begin behind the last place
  mov       r11d, 10                                            ; load the divisor
  dec       r10                                                 ; go one place back
  mov       byte [r10], 0                                       ; the text ends here
.To_Text_Next:
  xor       edx, edx                                            ; clear the upper half
  div       r11d                                                ; take the last digit off
  add       edx, '0'                                            ; make it a letter
  dec       r10                                                 ; go one place back
  mov       [r10], dl                                           ; store the letter
  cmp       eax, 0                                              ; is anything left?
  jne       .To_Text_Next                                       ; yes, go on
  mov       rax, r10                                            ; the text begins here
  ret                                                           ; return to caller
```

![Figure](img/WEEK048-FIG02.svg)

*45,210 is written from right to left.*

The function returns the address of the first digit. It can’t know before how many digits there will be. With this function you no longer need `printf` for numbers. In your 3D engine there won’t be a terminal, and you will draw the digits yourself.

---

## Part 4: The rest of the world

128 places are enough for English. But not for é, not for the euro sign, not for Chinese, and not for a smiling face. So a much larger agreement was made: Unicode. It gives a number to every letter of every language. More than 150,000 numbers are in use. They are written with U+ and hex: A is U+0041, as in ASCII. é is U+00E9, the euro sign is U+20AC, and a smiling face is U+1F600.

Now there is a problem. The largest number has 21 bits. If every letter took 4 bytes, all English texts would become four times as long, and three of four bytes would be 0.

The solution was invented in 1992 by Ken Thompson and Rob Pike, on a paper place mat in a diner. It is called UTF-8. A letter has one, two, three or four bytes, and **the first bits tell you how many**:

| **Numbers**    | **Bits for the number** | **Pattern of the bytes**              |
| -------------- | ----------------------- | ------------------------------------- |
| up to U+007F   | 7                       | `0xxxxxxx`                            |
| up to U+07FF   | 11                      | `110xxxxx 10xxxxxx`                   |
| up to U+FFFF   | 16                      | `1110xxxx 10xxxxxx 10xxxxxx`          |
| up to U+10FFFF | 21                      | `11110xxx 10xxxxxx 10xxxxxx 10xxxxxx` |

Let’s do the euro sign by hand. `20AC` is `0010 0000 1010 1100` in binary. It needs 16 bits, so three bytes. Cut the bits into pieces of 4, 6 and 6: `0010`, `000010`, `101100`. Put them into the pattern: `1110`**`0010`**, `10`**`000010`**, `10`**`101100`**. That is `E2 82 AC`. The program does the same way back:

**`WEEK048/utf8.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Letters:
  db        0x41, 0                                             ; A
  db        0xC3, 0xA9, 0                                       ; e with a small line on top
  db        0xE2, 0x82, 0xAC, 0                                 ; the euro sign
  db        0xF0, 0x9F, 0x98, 0x80, 0                           ; a smiling face
Text_Byte:
  db        "%02X ", 0                                          ; one byte
Text_End:
  db        "is U+%04X", 10, 0                                  ; line for the number of the letter

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Decodes four letters.
;
; @details rbx is the place in the list, r12d counts, r13d is the number of the letter.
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
  lea       rbx, [Letters]                                      ; load address of the letters
  mov       r12d, 4                                             ; four letters
.main_First:
  movzx     r13d, byte [rbx]                                    ; load the first byte
  inc       rbx                                                 ; go to the next one
  lea       rcx, [Text_Byte]                                    ; load address of the line
  mov       edx, r13d                                           ; load the byte
  call      printf                                              ; show it
.main_Mask:
  cmp       r13d, 0x80                                          ; is it a letter of its own?
  jb        .main_Rest                                          ; yes, all its bits count
  mov       eax, 0x1F                                           ; expect two bytes, 5 bits count
  mov       ecx, 0x0F                                           ; for three bytes 4 bits count
  mov       edx, 0x07                                           ; for four bytes 3 bits count
  cmp       r13d, 0xE0                                          ; three bytes or more?
  cmovae    eax, ecx                                            ; then take 4 bits
  cmp       r13d, 0xF0                                          ; four bytes?
  cmovae    eax, edx                                            ; then take 3 bits
  and       r13d, eax                                           ; keep only the bits that count
.main_Rest:
  movzx     eax, byte [rbx]                                     ; load the next byte
  inc       rbx                                                 ; go on
  cmp       eax, 0                                              ; is the letter complete?
  je        .main_Show                                          ; yes, show it
  shl       r13d, 6                                             ; make room for 6 bits
  mov       ecx, eax                                            ; copy the byte
  and       ecx, 0x3F                                           ; keep its lower 6 bits
  or        r13d, ecx                                           ; put them in
  lea       rcx, [Text_Byte]                                    ; load address of the line
  mov       edx, eax                                            ; load the byte
  call      printf                                              ; show it
  jmp       .main_Rest                                          ; look at the next one
.main_Show:
  lea       rcx, [Text_End]                                     ; load address of the line
  mov       edx, r13d                                           ; load the number of the letter
  call      printf                                              ; show it
  dec       r12d                                                ; one letter less
  jnz       .main_First                                         ; repeat for all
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
PS> nasm -f win64 utf8.asm
PS> gcc utf8.obj -o utf8.exe
PS> .\utf8.exe
41 is U+0041
C3 A9 is U+00E9
E2 82 AC is U+20AC
F0 9F 98 80 is U+1F600
```

The heart of it is one step that you know from chapter 21: make room for 6 bits, and put them in.

**`WEEK048/utf8.asm`**

```nasm
  shl       r13d, 6                                             ; make room for 6 bits
  mov       ecx, eax                                            ; copy the byte
  and       ecx, 0x3F                                           ; keep its lower 6 bits
  or        r13d, ecx                                           ; put them in
```

This pattern has beautiful properties. Every old ASCII text is a correct UTF-8 text already. A byte that begins with `10` is never the beginning of a letter, so you can jump into the middle of a text and still find the next letter. And no letter contains the byte 0 by accident.

> **Stop and predict**
>
> How many bytes does the word *café* have in UTF-8? And how many letters?
>
> My answer: \_\_\_\_\_\_\_\_

Five bytes and four letters. So the question “how long is this text?” has two answers. How much **memory** does it need? Count bytes. How many **letters** does the player see? Count only the bytes that don’t begin with `10`.

---

## Part 5: UTF-16: the way of Windows

When Windows was made, Unicode had less than 65,536 numbers. So its engineers took two bytes for each letter, always. That is called UTF-16. Then Unicode grew. Now letters above U+FFFF need two of these words, a pair. So UTF-16 has different lengths, too, and nobody is happy with it.

Inside Windows all texts are UTF-16. That is why many functions exist two times: `CreateFileA` takes bytes, and `CreateFileW` takes words. In NASM you write such a text with `dw __utf16__("Level"), 0`. Our game only needs English texts for its files, so we use the names with an A.

---

## Part 6: The code of this lesson

**`WEEK048/to_text.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern puts                                                     ; writes one line of text

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Number:
  dd        45210                                               ; number to show

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Digits:
  resb      16                                                  ; room for the digits
Digits_End:

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Writes a number as decimal digits.
;
; @details The digits come out in the wrong order, so it writes from the end.
;
; @param   ecx  the number
; @param   rdx  address behind the last place
; @retval  rax  address of the first digit
;
To_Text:
.To_Text_Start:
  mov       eax, ecx                                            ; load the number
  mov       r10, rdx                                            ; begin behind the last place
  mov       r11d, 10                                            ; load the divisor
  dec       r10                                                 ; go one place back
  mov       byte [r10], 0                                       ; the text ends here
.To_Text_Next:
  xor       edx, edx                                            ; clear the upper half
  div       r11d                                                ; take the last digit off
  add       edx, '0'                                            ; make it a letter
  dec       r10                                                 ; go one place back
  mov       [r10], dl                                           ; store the letter
  cmp       eax, 0                                              ; is anything left?
  jne       .To_Text_Next                                       ; yes, go on
  mov       rax, r10                                            ; the text begins here
  ret                                                           ; return to caller

;
; @brief   Shows a number as text.
;
; @details puts knows nothing about numbers.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ecx, [Number]                                       ; load the number
  lea       rdx, [Digits_End]                                   ; load address behind the room
  call      To_Text                                             ; make a text
  mov       rcx, rax                                            ; load address of the text
  call      puts                                                ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

> **Try it**
>
> 1. Let `to_text` show the number 0. Does it work? Why?
> 2. Change the base from 10 to 2. Now the function writes binary. How large must the room be?
> 3. Look up the number of a letter from your language or a friend’s language, and turn it into UTF-8 on paper. Write the bytes with `db` and show them with `puts`. The terminal needs the command `chcp 65001` first.

---

## Part 7: Common mistakes

- **`'7'` and 7.** The digit is 55, the number is 7.
- **`cmp` with two addresses.** Equal texts at different places have different addresses.
- **The 0 has no place.** Five letters need six bytes.
- **Letters are counted as bytes.** That works until the first é.

See every line of the programs of this chapter at work in [WEEK048a.md](WEEK048a.md).

---

## Part 8: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Decode it

A spy sends these bytes: `4D 65 65 74 20 6D 65 20 61 74 20 38`. What do they say? Use the table.

### 2. Bits of letters

| **Task**                          | **Answer** |
| --------------------------------- | ---------- |
| `'G'` in hex                      |            |
| `'g'` in hex                      |            |
| `'g' - 'a'`                       |            |
| `'5' + 3` as a letter             |            |
| the letter after `'Z'` + 6 places |            |

### 3. Put the lines in order

The program counts the letter *a* in *banana*. The label `.main_Next` stands in front of the third line.

```nasm
[  ]  sete      dl
[  ]  movzx     ecx, byte [rbx]
[  ]  cmp       ecx, 0
[  ]  lea       rbx, [Phrase]
[  ]  add       eax, edx
[  ]  cmp       ecx, 'a'
[  ]  jne       .main_Next
[  ]  xor       eax, eax
[  ]  movzx     edx, dl
[  ]  inc       rbx
```

### 4. Be the repair shop

The last line of the screen should be *AB3*. It shows *AB* and something invisible. Which byte was written? Repair one operand.

**`WEEK048/broken.asm`**

```nasm
  mov       byte [Phrase+2], 3                                  ; write the digit 3
```

### 5. By hand

Turn U+00F1, the Spanish ñ, into UTF-8. Then go the other way: which number has the letter `C3 9F`?

### 6. Both sides

Words like *rotator* are the same from both sides. Write `palindrome.asm` with a function that tests a word. First find the end, then let two addresses come together.

### 7. A secret message

More than 2,000 years ago Caesar moved each letter of his messages 3 places on. A became D, and Z became C. Write `secret.asm`, which moves all large letters by a number of places. How do you make the message readable again with the same function?

### 8. How many letters?

Write `length8.asm`, which counts the letters of a text in UTF-8, and not the bytes.

### 9. For the game

Scores in old arcade games always had six digits: `004250`. The display doesn’t jump when the number gets longer. Write a function `Write_Score` that writes a number with exactly six digits into memory. The finished program is `digits6.asm`. You will need this function again in chapter 49.

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 9: Review

1. How do the codes of `A` and `a` differ?
2. Why does `Is_Equal` need no question for the length?
3. Why does `To_Text` begin at the end?
4. How do you see in a byte that it is not the beginning of a letter in UTF-8?
5. How many bytes has U+20AC in UTF-8?
6. Why can texts not be elements of an array, but their addresses can?
7. *Chapter 34:* How do you load address number 3 of a list of addresses?
8. *Chapter 21:* What does `and eax, 0x3F` leave over?
9. *Chapter 28:* What does the byte 27 do in a terminal?

---

## Part 10: The Programs of This Week

All programs of this chapter lie in the folder `WEEK048`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK048
```

| Program | What it does |
| --- | --- |
| [broken.asm](broken.asm) | Exercise: this program has a mistake. Find it. |
| [codes.asm](codes.asm) | Shows the number of every letter of a text. |
| [compare.asm](compare.asm) | Finds a word in a list of words. |
| [digits6.asm](digits6.asm) | Solution: the score of a game, always with six digits. *(solution of an exercise)* |
| [fixed.asm](fixed.asm) | Solution: the repaired program. *(solution of an exercise)* |
| [length8.asm](length8.asm) | Solution: how many letters has a text in UTF-8? *(solution of an exercise)* |
| [order.asm](order.asm) | Exercise: the lines of this program are mixed in the book. *(solution of an exercise)* |
| [palindrome.asm](palindrome.asm) | Solution: is a word the same from both sides? *(solution of an exercise)* |
| [secret.asm](secret.asm) | Solution: a secret message for a friend. *(solution of an exercise)* |
| [to_text.asm](to_text.asm) | Turns a number into text, without printf. |
| [upper.asm](upper.asm) | Makes all letters of a text large. |
| [utf8.asm](utf8.asm) | Shows the bytes of four letters in UTF-8. |

Build a program and run it like this:

```powershell
PS> nasm -f win64 broken.asm
PS> gcc broken.obj -o broken.exe
PS> .\broken.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK048a.md](WEEK048a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [35-text.pdf](../textbook/steps/35-text.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. A letter is a number that people have agreed on.
2. Large and small letters differ in one bit.
3. Dividing by 10 gives the digits from the back.
4. In UTF-8 a character has one to four bytes.
5. Windows uses UTF-16 inside.

---

## Glossary

|             |                                                              |
| ----------- | ------------------------------------------------------------ |
| **ASCII**   | The table with 128 letters and orders.                       |
| **Unicode** | The large table with a number for every letter of the world. |
| **UTF-8**   | A way to write these numbers with one to four bytes.         |
| **UTF-16**  | A way to write them with one or two words.                   |

---

## Additional Resources

- [Slides of this week](WEEK048-SLIDES.pdf)
- [Every step in GDB](WEEK048a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/35-text.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 47](../WEEK047/WEEK047.md) | [All weeks](../README.md#syllabus) | [Week 49](../WEEK049/WEEK049.md)
