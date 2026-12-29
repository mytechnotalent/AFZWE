# Week 18: Encoding: How an Instruction Becomes Bytes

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

- Take the bytes of an instruction apart
- Read a ModRM byte and a REX byte
- Write a small program without NASM’s help
- Explain why some instructions are shorter than others

This week belongs to **Chapter 14: How an instruction becomes bytes** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf).

## Review from Week 17

Last week was about *Registers: One Box, Many Names from rax down to al*. You should be able to explain these sentences in your own words:

- `rax`, `eax`, `ax` and `al` are windows onto the same register
- Writing `eax` clears the upper half of `rax`
- Writing `ax` or `al` leaves the other bits alone
- Both operands must have the same size
- Take 32 bits unless you need more or less

---

NASM turns `mov eax, 5` into `B8 05 00 00 00`. In chapter 9 you decoded these bytes. In this chapter you go the other way: from the instruction to the bytes. You will not need this every day. But after it there is no magic left between your text and the machine.

---

## Part 1: Four parts

An instruction is built from up to four parts, always in this order:

![Figure](img/WEEK018-FIG01.svg)

*The parts of an instruction. Some rare ones have more.*

- The opcode says what to do. It has one to three bytes.
- ModRM says which registers or which place in memory.
- REX adds what is needed for 64 bits and for `r8` to `r15`.
- Numbers come last, with the lowest byte first. There are two kinds. A number that belongs to an address is a displacement. A number to calculate with is an immediate.

---

## Part 2: Register numbers

The processor knows no names, only numbers. You saw them in chapter 9:

|            |       |       |       |       |       |       |       |       |
| ---------- | ----- | ----- | ----- | ----- | ----- | ----- | ----- | ----- |
| **number** | 0     | 1     | 2     | 3     | 4     | 5     | 6     | 7     |
| **bits**   | `000` | `001` | `010` | `011` | `100` | `101` | `110` | `111` |
| **name**   | `eax` | `ecx` | `edx` | `ebx` | `esp` | `ebp` | `esi` | `edi` |

The order is `a`, `c`, `d`, `b`, and not the alphabet. Nobody has to like it, but it has been this way since 1978.

---

## Part 3: A register and a number

The easiest instruction is `mov` with a number. Its opcode is `B8` **plus** the number of the register:

| **Instruction** | **Opcode** | **All bytes**    |
| --------------- | ---------- | ---------------- |
| `mov eax, 5`    | `B8` + 0   | `B8 05 00 00 00` |
| `mov ecx, 5`    | `B8` + 1   | `B9 05 00 00 00` |
| `mov edx, 5`    | `B8` + 2   | `BA 05 00 00 00` |

The number always takes four bytes here, even if it is small.

> **Stop and predict**
>
> Which bytes does NASM make for `mov ebx, 258`? Write 258 in hex first.
>
> My answer: \_\_\_\_\_\_\_\_

`ebx` has number 3, so the opcode is `BB`. 258 is `0x102`, and as four bytes with the lowest one first that is `02 01 00 00`. Together: `BB 02 01 00 00`.

---

## Part 4: Two registers

`mov eax, ecx` needs two register numbers. They stand together in the ModRM byte. It is always divided in this way:

![Figure](img/WEEK018-FIG02.svg)

*The ModRM byte `C8`, which is `1100 1000`.*

The opcode is `89`. It means *copy from reg to rm*. So:

| **Instruction** | **ModRM**           | **All bytes** |
| --------------- | ------------------- | ------------- |
| `mov eax, ecx`  | `11 001 000` = `C8` | `89 C8`       |
| `mov ecx, eax`  | `11 000 001` = `C1` | `89 C1`       |
| `add eax, ecx`  | `11 001 000` = `C8` | `01 C8`       |
| `xor eax, eax`  | `11 000 000` = `C0` | `31 C0`       |

Look at the first and the third line. Only the opcode is different. `89` copies, `01` adds. The ModRM byte is the same, because the registers are the same. This is why the inside of a processor can be simple: one small circuit reads ModRM for hundreds of instructions.

> **Look deeper**
>
> There is also an opcode `8B`, which copies the other way, from *rm* to *reg*. So `mov eax, ecx` could be `8B C1` too. Both are right, and both do the same. NASM always takes `89`. The second form is needed to read from memory, because memory can only stand in *rm*.

---

## Part 5: When there is only one register

`add eax, 3` has one register and a number. So the field *reg* would be empty. It is used for something else: it says which calculation is meant. This is the byte that you took apart in chapter 9:

|       |       |       |       |       |       |       |       |
| ----- | ----- | ----- | ----- | ----- | ----- | ----- | ----- |
| `000` | `001` | `010` | `011` | `100` | `101` | `110` | `111` |
| add   | or    | adc   | sbb   | and   | sub   | xor   | cmp   |

The opcode is `83` for a number that fits into one byte, and `81` for four bytes:

| **Instruction** | **ModRM**           | **All bytes**       |
| --------------- | ------------------- | ------------------- |
| `add ecx, 3`    | `11 000 001` = `C1` | `83 C1 03`          |
| `sub ecx, 3`    | `11 101 001` = `E9` | `83 E9 03`          |
| `add ecx, 300`  | `11 000 001` = `C1` | `81 C1 2C 01 00 00` |

NASM looks at your number and takes the shorter form by itself. “Fits into one byte” means here from −128 to 127. You will understand that after chapter 16.

---

## Part 6: The REX byte

Three bits can name eight registers. For `r8` to `r15` a fourth bit is needed. And something must say if you mean 32 or 64 bits. For both there is one extra byte in front. Its upper half is always `0100`:

![Figure](img/WEEK018-FIG03.svg)

*The REX byte. It is always between `40` and `4F`.*

| **Instruction** | **REX**                     | **All bytes**       |
| --------------- | --------------------------- | ------------------- |
| `mov eax, ecx`  | none                        | `89 C8`             |
| `mov rax, rcx`  | `0100 1000` = `48`, W is on | `48 89 C8`          |
| `mov r8d, eax`  | `0100 0001` = `41`, B is on | `41 89 C0`          |
| `mov eax, r8d`  | `0100 0100` = `44`, R is on | `44 89 C0`          |
| `mov r8d, 5`    | `0100 0001` = `41`, B is on | `41 B8 05 00 00 00` |

`r8` has number 8, which is `1000`. The lower three bits, `000`, go where they always go. The 1 in front goes into the REX byte.

Now you can see why 32-bit instructions are shorter: they often need no REX. If you ever look at the bytes of a 64-bit program, you will see `48` everywhere.

---

## Part 7: An address in memory

If something lies in memory, *mod* is not `11`:

| **Instruction**      | **mod** | **Meaning**                          | **All bytes**       |
| -------------------- | ------- | ------------------------------------ | ------------------- |
| `mov eax, [rbx]`     | `00`    | the address is in the register       | `8B 03`             |
| `mov eax, [rbx+8]`   | `01`    | a displacement of one byte follows   | `8B 43 08`          |
| `mov eax, [rbx+800]` | `10`    | a displacement of four bytes follows | `8B 83 20 03 00 00` |

Take the second one apart yourself. `43` is `01 000 011`: a displacement of one byte, `eax`, `ebx`. Then follows the `08`.

For an address made of two registers there is one more byte, called SIB. It names the second register and a factor. `mov eax, [rbx+rcx*4+8]` becomes `8B 44 8B 08`. You will use such addresses in chapter 34.

And how is a name such as `[Health]` stored? The address isn’t known when NASM works. It wouldn’t even help, because Windows loads the program at a different place each time. So the instruction stores a **distance**: how far is it from the next instruction to the number? That distance never changes, wherever the program lies. This is called rip-relative, and the line `default rel` in our programs asks NASM for it.

---

## Part 8: Choosing the shorter one

Both of these put 0 into `eax`:

| **Instruction** | **Bytes**        | **Length** |
| --------------- | ---------------- | ---------- |
| `mov eax, 0`    | `B8 00 00 00 00` | 5          |
| `xor eax, eax`  | `31 C0`          | 2          |

A number that is XORed with itself is always 0, because no bit is different. Remember the truth table from chapter 5. That is why programs clear a register with `xor`. Three bytes less seem to be nothing. But short code needs fewer cache lines, and modern processors know this instruction and don’t even send it to the ALU.

There is one difference: `xor` changes the flags, and `mov` does not. In chapter 17 you will see when that matters.

NASM also saves bytes for you. If you write `mov rax, 5`, it makes `B8 05 00 00 00`. That is really `mov eax, 5`. It is allowed, because writing `eax` clears the upper half.

---

## Part 9: A program without mnemonics

Words like `mov` and `add` are called mnemonics, which means “help for the memory”. You don’t need them. `db` puts single bytes into the file, and nothing stops you from putting them where the code is:

**`WEEK018/byhand.asm`**

```nasm
  db        0xB8, 0x28, 0x00, 0x00, 0x00                        ; mov eax, 40
  db        0x83, 0xC0, 0x02                                    ; add eax, 2
  db        0xC3                                                ; ret
```

**`WEEK018/byhand.asm`**

```nasm
global main                                                     ; let the linker see main

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Gives 42 to Windows.
;
; @details NASM only copies these bytes into the file. The processor does the rest.
;
; @param   None
; @retval  eax  the number 42
;
main:
.main_Start:
  db        0xB8, 0x28, 0x00, 0x00, 0x00                        ; mov eax, 40
  db        0x83, 0xC0, 0x02                                    ; add eax, 2
  db        0xC3                                                ; ret
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 byhand.asm
PS> gcc byhand.obj -o byhand.exe
PS> .\byhand.exe
PS> $LASTEXITCODE
42
```

It runs. The processor never knew that there was no `mov` in your text. **There is no difference between code and data, except for who reads them.**

---

## Part 10: The code of this lesson

The second program goes the other way. It reads its own instructions as bytes and shows them:

**`WEEK018/inside.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Byte:
  db        "%02X ", 0                                          ; one byte
Text_End:
  db        10, 0                                               ; new line

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Four instructions that never run.
;
; @details They are only here to be looked at.
;
; @param   None
; @retval  None
;
Sample:
.Sample_Start:
  mov       eax, 5                                              ; put 5 into eax
  mov       ecx, 5                                              ; put 5 into ecx
  add       eax, ecx                                            ; add ecx to eax
  ret                                                           ; return to caller
.Sample_End:

;
; @brief   Shows every byte of Sample.
;
; @details Code is only memory. So a program can read it like any other bytes.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rbx, [Sample]                                       ; load address of the first byte
  lea       r12, [Sample.Sample_End]                            ; load address behind the last byte
.main_Next:
  lea       rcx, [Text_Byte]                                    ; load address of the text
  movzx     edx, byte [rbx]                                     ; load one byte of code
  call      printf                                              ; show it
  inc       rbx                                                 ; go to the next byte
  cmp       rbx, r12                                            ; compare with the end
  jne       .main_Next                                          ; repeat for all bytes
  lea       rcx, [Text_End]                                     ; load address of the new line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

> **Not explained yet**
>
> - `add`: adds (chapter 15)
> - `push`: puts a number on the stack (chapter 24)
> - `sub`: subtracts (chapter 15)
> - `lea`: calculates an address (chapter 19)
> - `call`: goes to a function (chapter 25)
> - `inc`: adds 1 (chapter 15)
> - `cmp`: compares two numbers (chapter 22)
> - `jne`: jumps if they were different (chapter 22)
> - `xor`: turns bits around, or makes a register 0 (chapter 21)
> - `pop`: takes a number from the stack (chapter 24)

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 inside.asm
PS> gcc inside.obj -o inside.exe
PS> .\inside.exe
B8 05 00 00 00 B9 05 00 00 00 01 C8 C3 
```

You can take the line apart now: `B8 05 00 00 00`, `B9 05 00 00 00`, `01 C8`, `C3`. The function `Sample` is never called. It is only read.

> **Try it**
>
> 1. Write other instructions into `Sample`. Write down their bytes on paper before you run the program.
> 2. Let a program give 7 to Windows, and use only `db`.

> **Watch out**
>
> A program may read its code, but it can’t write to it. The pages of `.text` are protected. You learned that in chapter 11. If you try, your program is ended.

---

## Part 11: Common mistakes

- **Forgetting the order.** Numbers always have the lowest byte first.
- **Changing reg and rm.** With opcode `89` the source is in *reg*, the middle field.
- **Thinking that a longer instruction is slower.** Length costs space in the cache. The time of the work itself is something else.

See every line of the programs of this chapter at work in [WEEK018a.md](WEEK018a.md).

---

## Part 12: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Be the assembler

Write the bytes. The tables of this chapter are all you need.

| **Instruction** | **Bytes** |
| --------------- | --------- |
| `mov ecx, 7`    |           |
| `mov edi, 1`    |           |
| `add edx, 10`   |           |
| `sub ebx, 1`    |           |
| `mov ecx, edx`  |           |
| `ret`           |           |

### 2. Be the processor

Which instructions are these? Write them down. What is the exit code? Then run the program and check yourself.

**`WEEK018/decode.asm`**

```nasm
  db        0xBB, 0x0A, 0x00, 0x00, 0x00                        ; first instruction
  db        0x83, 0xC3, 0x05                                    ; second instruction
  db        0x89, 0xD8                                          ; third instruction
  db        0xC3                                                ; fourth instruction
```

### 3. Cut the byte

Divide each ModRM byte into its three fields.

| **Byte** | **mod** | **reg** | **rm** |
| -------- | ------- | ------- | ------ |
| `C8`     |         |         |        |
| `D9`     |         |         |        |
| `EB`     |         |         |        |
| `43`     |         |         |        |

### 4. Be the repair shop

This program should calculate 12 − 2. It gives 14. The comments are right, but one byte is not. Which one?

**`WEEK018/broken.asm`**

```nasm
  db        0xB8, 0x0C, 0x00, 0x00, 0x00                        ; mov eax, 12
  db        0x83, 0xC0, 0x02                                    ; sub eax, 2
  db        0xC3                                                ; ret
```

### 5. Make it shorter

Write an instruction that does the same with fewer bytes. How many bytes do you save?

| **Instruction**                                 | **Shorter** |
| ----------------------------------------------- | ----------- |
| `mov ecx, 0`                                    |             |
| `mov rcx, rax`, if the upper half of `rax` is 0 |             |

### 6. Write it by hand

Write a program `handmade.asm` that calculates 20 + 30 − 8. Use only `db`.

### 7. Be the linker

An instruction lies at `0x1010` and has 6 bytes. It reads a number that lies at `0x3000`. Which distance must the linker write into the instruction? Remember from where it counts.

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 13: Review

1. Which bytes does `mov edx, 1` have?
2. What do the three fields of ModRM say?
3. Take `01 D9` apart. `01` is *add reg to rm*. Which instruction is it?
4. What does the bit W in REX do?
5. Why does `mov r9d, eax` need a REX byte?
6. Why does a name such as `[Health]` store a distance and not an address?
7. *Chapter 13:* What is the upper half of `rax` after `mov eax, 5`?
8. *Chapter 5:* Why is `xor eax, eax` always 0?
9. *Chapter 4:* Write `11101001` in hex.

---

## Part 14: The Programs of This Week

All programs of this chapter lie in the folder `WEEK018`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK018
```

| Program | What it does |
| --- | --- |
| [broken.asm](broken.asm) | Exercise: this program has a mistake. Find it. |
| [byhand.asm](byhand.asm) | A program without a single mnemonic. The bytes were made by hand. |
| [decode.asm](decode.asm) | Exercise: which instructions are these bytes? *(solution of an exercise)* |
| [fixed.asm](fixed.asm) | Solution: the repaired program. *(solution of an exercise)* |
| [handmade.asm](handmade.asm) | Solution: 20 + 30 - 8, written in bytes. *(solution of an exercise)* |
| [inside.asm](inside.asm) | A program that shows the bytes of its own instructions. |

Build a program and run it like this:

```powershell
PS> nasm -f win64 broken.asm
PS> gcc broken.obj -o broken.exe
PS> .\broken.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK018a.md](WEEK018a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [14-encoding.pdf](../textbook/steps/14-encoding.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. An instruction has up to four parts: prefix, opcode, ModRM and numbers.
2. ModRM names the registers.
3. REX opens the way to 64 bits and to `r8` to `r15`.
4. Numbers inside instructions are little-endian too.
5. Shorter instructions need less room in the cache.

---

## Glossary

|                  |                                                              |
| ---------------- | ------------------------------------------------------------ |
| **opcode**       | The bytes that say what to do.                               |
| **ModRM**        | The byte that names registers or a place in memory.          |
| **REX**          | A byte in front for 64 bits and for `r8` to `r15`.           |
| **immediate**    | A number that stands in the instruction itself.              |
| **displacement** | A number in the instruction that belongs to an address.      |
| **rip-relative** | An address that is stored as a distance from the next instruction. |
| **mnemonic**     | The word for an instruction, such as `mov`.                  |

---

## Additional Resources

- [Slides of this week](WEEK018-SLIDES.pdf)
- [Every step in GDB](WEEK018a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/14-encoding.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 17](../WEEK017/WEEK017.md) | [All weeks](../README.md#syllabus) | [Week 19](../WEEK019/WEEK019.md)
