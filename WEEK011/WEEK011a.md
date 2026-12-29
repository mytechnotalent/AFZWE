# Week 11a: Every Line and Every Step in GDB

This is the second notebook of [Week 11](WEEK011.md), *The Processor: Jumping Another Way and the Sixteen Registers*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 10a](../WEEK010/WEEK010a.md) has stopped. There you also find the source code of `tiny`, and the way into `gdb`.

#### Step 31 of 64, line 72: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6b1221483 <main.main_Show>:    lea    rcx,[rip+0x1b7e]        # 0x7ff6b1223008 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b1223000     140697510490112        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b122148a     <main.main_Show+7>
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff6b1223008     140697510490120        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x8                8                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6b1227048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76de50           7790160                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b1227040    0x0000000000000000
0x5ffe60:    0x0000000000000001    0x0000000000000005
0x5ffe70:    0x000000000076ded0    0x0000000000000001
0x5ffe80:    0x00007ff6b1227040    0x00007ff6b12210c9
(gdb) x/42xb 0x7ff6b1223000
0x7ff6b1223000 <__data_start__>:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x7ff6b1223008 <Text>:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x7ff6b1223010 <Text+8>:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x7ff6b1223018 <Text+16>:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x7ff6b1223020 <Text+24>:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x7ff6b1223028 <Text+32>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6b1223008` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x3` and is now `0x7ff6b1223008`. `rip` was `0x7ff6b1221483` and is now `0x7ff6b122148a`. The instruction is 7 bytes long (`48 8d 0d 7e 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 64, line 73: `mov edx, ebx`

*load the place*

```text
(gdb) x/i $rip
=> 0x7ff6b122148a <main.main_Show+7>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b1223000     140697510490112        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b122148c     <main.main_Show+9>
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6b1223008     140697510490120        r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x2                2                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x8                8                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6b1227048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76de50           7790160                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b1227040    0x0000000000000000
0x5ffe60:    0x0000000000000001    0x0000000000000005
0x5ffe70:    0x000000000076ded0    0x0000000000000001
0x5ffe80:    0x00007ff6b1227040    0x00007ff6b12210c9
(gdb) x/42xb 0x7ff6b1223000
0x7ff6b1223000 <__data_start__>:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x7ff6b1223008 <Text>:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x7ff6b1223010 <Text+8>:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x7ff6b1223018 <Text+16>:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x7ff6b1223020 <Text+24>:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x7ff6b1223028 <Text+32>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is `2`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x2`. `rip` was `0x7ff6b122148a` and is now `0x7ff6b122148c`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 64, line 74: `mov r8d, r13d`

*load the instruction*

```text
(gdb) x/i $rip
=> 0x7ff6b122148c <main.main_Show+9>:    mov    r8d,r13d
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b1223000     140697510490112      * r8  0x2                2                    * rip    0x7ff6b122148f     <main.main_Show+12>
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6b1223008     140697510490120        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x2                2                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x8                8                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6b1227048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76de50           7790160                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b1227040    0x0000000000000000
0x5ffe60:    0x0000000000000001    0x0000000000000005
0x5ffe70:    0x000000000076ded0    0x0000000000000001
0x5ffe80:    0x00007ff6b1227040    0x00007ff6b12210c9
(gdb) x/42xb 0x7ff6b1223000
0x7ff6b1223000 <__data_start__>:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x7ff6b1223008 <Text>:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x7ff6b1223010 <Text+8>:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x7ff6b1223018 <Text+16>:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x7ff6b1223020 <Text+24>:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x7ff6b1223028 <Text+32>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `r8d`. The number is `2`. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `r13d` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x2`. `rip` was `0x7ff6b122148c` and is now `0x7ff6b122148f`. The instruction is 3 bytes long (`45 89 e8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 64, line 75: `mov r9d, r12d`

*load the box*

```text
(gdb) x/i $rip
=> 0x7ff6b122148f <main.main_Show+12>:    mov    r9d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b1223000     140697510490112        r8  0x2                2                    * rip    0x7ff6b1221492     <main.main_Show+15>
  rbx 0x2                2                    * r9  0x8                8                      eflags 0x202              [ IF ]
  rcx 0x7ff6b1223008     140697510490120        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x2                2                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x8                8                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6b1227048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76de50           7790160                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b1227040    0x0000000000000000
0x5ffe60:    0x0000000000000001    0x0000000000000005
0x5ffe70:    0x000000000076ded0    0x0000000000000001
0x5ffe80:    0x00007ff6b1227040    0x00007ff6b12210c9
(gdb) x/42xb 0x7ff6b1223000
0x7ff6b1223000 <__data_start__>:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x7ff6b1223008 <Text>:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x7ff6b1223010 <Text+8>:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x7ff6b1223018 <Text+16>:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x7ff6b1223020 <Text+24>:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x7ff6b1223028 <Text+32>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `r12d` into `r9d`. The number is `8`. Before, `r9d` held 8258 (in hex `0x2042`). That old number is gone now. `r12d` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x2042` and is now `0x8`. `rip` was `0x7ff6b122148f` and is now `0x7ff6b1221492`. The instruction is 3 bytes long (`45 89 e1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 64, line 76: `call printf`

*show them*

```text
(gdb) x/i $rip
=> 0x7ff6b1221492 <main.main_Show+15>:    call   0x7ff6b1222600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x1e               30                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b1221497     <main.main_Show+20>
  rbx 0x2                2                    * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x8                8                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6b1227048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76de50           7790160                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b1227040    0x0000000000000002
0x5ffe60:    0x0000000000000002    0x0000000000000008
0x5ffe70:    0x000000000076ded0    0x0000000000000001
0x5ffe80:    0x00007ff6b1227040    0x00007ff6b12210c9
(gdb) x/42xb 0x7ff6b1223000
0x7ff6b1223000 <__data_start__>:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x7ff6b1223008 <Text>:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x7ff6b1223010 <Text+8>:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x7ff6b1223018 <Text+16>:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x7ff6b1223020 <Text+24>:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x7ff6b1223028 <Text+32>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 30 (in hex `0x1e`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff6b1223000` and is now `0x1e`. `rcx` was `0x7ff6b1223008` and is now `0x5ffda0`. `rdx` was `0x2` and is now `0x10000`. `r8` was `0x2` and is now `0x7ffffffffffffffc`. `r9` was `0x8` and is now `0x2042`. `rip` was `0x7ff6b1221492` and is now `0x7ff6b1221497`. The instruction is 5 bytes long (`e8 69 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 36 of 64, line 77: `add ebx, 2`

*go to the next instruction*

```text
(gdb) x/i $rip
=> 0x7ff6b1221497 <main.main_Show+20>:    add    ebx,0x2
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b122149a     <main.main_Show+23>
* rbx 0x4                4                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x8                8                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6b1227048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76de50           7790160                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b1227040    0x0000000000000002
0x5ffe60:    0x0000000000000002    0x0000000000000008
0x5ffe70:    0x000000000076ded0    0x0000000000000001
0x5ffe80:    0x00007ff6b1227040    0x00007ff6b12210c9
(gdb) x/42xb 0x7ff6b1223000
0x7ff6b1223000 <__data_start__>:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x7ff6b1223008 <Text>:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x7ff6b1223010 <Text+8>:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x7ff6b1223018 <Text+16>:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x7ff6b1223020 <Text+24>:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x7ff6b1223028 <Text+32>:    0x0a    0x00
```

- **What:** `ebx` held `2`. The processor calculates 2 + 2 = 4 and puts the result into `ebx`.
- **Registers:**  `rbx` was `0x2` and is now `0x4`. `rip` was `0x7ff6b1221497` and is now `0x7ff6b122149a`. The instruction is 3 bytes long (`83 c3 02`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 64, line 78: `jmp .main_Fetch`

*repeat*

```text
(gdb) x/i $rip
=> 0x7ff6b122149a <main.main_Show+23>:    jmp    0x7ff6b122145e <main.main_Fetch>
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b122145e     <main.main_Fetch>
  rbx 0x4                4                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x8                8                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6b1227048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76de50           7790160                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b1227040    0x0000000000000002
0x5ffe60:    0x0000000000000002    0x0000000000000008
0x5ffe70:    0x000000000076ded0    0x0000000000000001
0x5ffe80:    0x00007ff6b1227040    0x00007ff6b12210c9
(gdb) x/42xb 0x7ff6b1223000
0x7ff6b1223000 <__data_start__>:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x7ff6b1223008 <Text>:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x7ff6b1223010 <Text+8>:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x7ff6b1223018 <Text+16>:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x7ff6b1223020 <Text+24>:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x7ff6b1223028 <Text+32>:    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.main_Fetch`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff6b122149a` and is now `0x7ff6b122145e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 64, line 58: `lea rax, [Program]`

*load address of the program*

```text
(gdb) x/i $rip
=> 0x7ff6b122145e <main.main_Fetch>:    lea    rax,[rip+0x1b9b]        # 0x7ff6b1223000 <__data_start__>
(gdb) stepi
(gdb) info registers
* rax 0x7ff6b1223000     140697510490112        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b1221465     <main.main_Fetch+7>
  rbx 0x4                4                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x8                8                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6b1227048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76de50           7790160                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b1227040    0x0000000000000002
0x5ffe60:    0x0000000000000002    0x0000000000000008
0x5ffe70:    0x000000000076ded0    0x0000000000000001
0x5ffe80:    0x00007ff6b1227040    0x00007ff6b12210c9
(gdb) x/42xb 0x7ff6b1223000
0x7ff6b1223000 <__data_start__>:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x7ff6b1223008 <Text>:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x7ff6b1223010 <Text+8>:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x7ff6b1223018 <Text+16>:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x7ff6b1223020 <Text+24>:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x7ff6b1223028 <Text+32>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6b1223000` goes into `rax`. This is the address of `Program`.
- **Registers:**  `rax` was `0x1e` and is now `0x7ff6b1223000`. `rip` was `0x7ff6b122145e` and is now `0x7ff6b1221465`. The instruction is 7 bytes long (`48 8d 05 9b 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 64, line 59: `movzx r13d, byte [rax+rbx]`

*fetch the instruction*

```text
(gdb) x/i $rip
=> 0x7ff6b1221465 <main.main_Fetch+7>:    movzx  r13d,BYTE PTR [rax+rbx*1]
(gdb) x/1xb 0x7ff6b1223004
0x7ff6b1223004 <__data_start__+4>:    0x02
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b1223000     140697510490112        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b122146a     <main.main_Fetch+12>
  rbx 0x4                4                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x8                8                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6b1227048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76de50           7790160                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b1227040    0x0000000000000002
0x5ffe60:    0x0000000000000002    0x0000000000000008
0x5ffe70:    0x000000000076ded0    0x0000000000000001
0x5ffe80:    0x00007ff6b1227040    0x00007ff6b12210c9
(gdb) x/1xb 0x7ff6b1223004
0x7ff6b1223004 <__data_start__+4>:    0x02
(gdb) x/42xb 0x7ff6b1223000
0x7ff6b1223000 <__data_start__>:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x7ff6b1223008 <Text>:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x7ff6b1223010 <Text+8>:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x7ff6b1223018 <Text+16>:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x7ff6b1223020 <Text+24>:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x7ff6b1223028 <Text+32>:    0x0a    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff6b1223000` and `rbx` holds `4`. It calculates `rax+rbx` and gets `0x7ff6b1223004`. That is the place that we call `Program+4`. It takes the small number `2` from the memory at `[rax+rbx]` (1 byte) and puts it into the larger `r13d` (4 bytes). The new upper bits are filled with 0. The result is `2`.
- **Registers:**  `rip` was `0x7ff6b1221465` and is now `0x7ff6b122146a`. The instruction is 5 bytes long (`44 0f b6 2c 18`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6b1223004` (`Program+4`): `02`. The lowest byte stands first. Reading does not change them.

#### Step 40 of 64, line 60: `movzx ecx, byte [rax+rbx+1]`

*fetch its number*

```text
(gdb) x/i $rip
=> 0x7ff6b122146a <main.main_Fetch+12>:    movzx  ecx,BYTE PTR [rax+rbx*1+0x1]
(gdb) x/1xb 0x7ff6b1223005
0x7ff6b1223005 <__data_start__+5>:    0x22
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b1223000     140697510490112        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b122146f     <main.main_Decode>
  rbx 0x4                4                      r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x22               34                     r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x8                8                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6b1227048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76de50           7790160                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b1227040    0x0000000000000002
0x5ffe60:    0x0000000000000002    0x0000000000000008
0x5ffe70:    0x000000000076ded0    0x0000000000000001
0x5ffe80:    0x00007ff6b1227040    0x00007ff6b12210c9
(gdb) x/1xb 0x7ff6b1223005
0x7ff6b1223005 <__data_start__+5>:    0x22
(gdb) x/42xb 0x7ff6b1223000
0x7ff6b1223000 <__data_start__>:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x7ff6b1223008 <Text>:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x7ff6b1223010 <Text+8>:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x7ff6b1223018 <Text+16>:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x7ff6b1223020 <Text+24>:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x7ff6b1223028 <Text+32>:    0x0a    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff6b1223000` and `rbx` holds `4`. It calculates `rax+rbx+0x1` and gets `0x7ff6b1223005`. That is the place that we call `Program+5`. It takes the small number 34 (in hex `0x22`) from the memory at `[rax+rbx+1]` (1 byte) and puts it into the larger `ecx` (4 bytes). The new upper bits are filled with 0. The result is 34 (in hex `0x22`).
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x22`. `rip` was `0x7ff6b122146a` and is now `0x7ff6b122146f`. The instruction is 5 bytes long (`0f b6 4c 18 01`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6b1223005` (`Program+5`): `22`. The lowest byte stands first. Reading does not change them.

#### Step 41 of 64, line 62: `cmp r13d, STOP`

*is it STOP?*

```text
(gdb) x/i $rip
=> 0x7ff6b122146f <main.main_Decode>:    cmp    r13d,0x0
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b1223000     140697510490112        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b1221473     <main.main_Decode+4>
  rbx 0x4                4                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x22               34                     r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x8                8                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6b1227048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76de50           7790160                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b1227040    0x0000000000000002
0x5ffe60:    0x0000000000000002    0x0000000000000008
0x5ffe70:    0x000000000076ded0    0x0000000000000001
0x5ffe80:    0x00007ff6b1227040    0x00007ff6b12210c9
(gdb) x/42xb 0x7ff6b1223000
0x7ff6b1223000 <__data_start__>:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x7ff6b1223008 <Text>:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x7ff6b1223010 <Text+8>:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x7ff6b1223018 <Text+16>:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x7ff6b1223020 <Text+24>:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x7ff6b1223028 <Text+32>:    0x0a    0x00
```

- **What:** `cmp` compares `r13d`, which holds `2`, with the number `0`. Secretly it subtracts: 2 − 0 = 2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6b122146f` and is now `0x7ff6b1221473`. The instruction is 4 bytes long (`41 83 fd 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 64, line 63: `je .main_Pop_Registers`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff6b1221473 <main.main_Decode+4>:    je     0x7ff6b122149c <main.main_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b1223000     140697510490112        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b1221475     <main.main_Decode+6>
  rbx 0x4                4                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x22               34                     r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x8                8                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6b1227048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76de50           7790160                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b1227040    0x0000000000000002
0x5ffe60:    0x0000000000000002    0x0000000000000008
0x5ffe70:    0x000000000076ded0    0x0000000000000001
0x5ffe80:    0x00007ff6b1227040    0x00007ff6b12210c9
(gdb) x/42xb 0x7ff6b1223000
0x7ff6b1223000 <__data_start__>:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x7ff6b1223008 <Text>:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x7ff6b1223010 <Text+8>:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x7ff6b1223018 <Text+16>:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x7ff6b1223020 <Text+24>:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x7ff6b1223028 <Text+32>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6b1221473` and is now `0x7ff6b1221475`. The instruction is 2 bytes long (`74 27`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 64, line 64: `cmp r13d, LOAD`

*is it LOAD?*

```text
(gdb) x/i $rip
=> 0x7ff6b1221475 <main.main_Decode+6>:    cmp    r13d,0x1
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b1223000     140697510490112        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b1221479     <main.main_Decode+1…
  rbx 0x4                4                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x22               34                     r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x8                8                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6b1227048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76de50           7790160                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b1227040    0x0000000000000002
0x5ffe60:    0x0000000000000002    0x0000000000000008
0x5ffe70:    0x000000000076ded0    0x0000000000000001
0x5ffe80:    0x00007ff6b1227040    0x00007ff6b12210c9
(gdb) x/42xb 0x7ff6b1223000
0x7ff6b1223000 <__data_start__>:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x7ff6b1223008 <Text>:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x7ff6b1223010 <Text+8>:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x7ff6b1223018 <Text+16>:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x7ff6b1223020 <Text+24>:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x7ff6b1223028 <Text+32>:    0x0a    0x00
```

- **What:** `cmp` compares `r13d`, which holds `2`, with the number `1`. Secretly it subtracts: 2 − 1 = 1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6b1221475` and is now `0x7ff6b1221479`. The instruction is 4 bytes long (`41 83 fd 01`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 64, line 65: `je .main_Load`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff6b1221479 <main.main_Decode+10>:    je     0x7ff6b1221480 <main.main_Load>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b1223000     140697510490112        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b122147b     <main.main_Plus>
  rbx 0x4                4                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x22               34                     r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x8                8                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6b1227048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76de50           7790160                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b1227040    0x0000000000000002
0x5ffe60:    0x0000000000000002    0x0000000000000008
0x5ffe70:    0x000000000076ded0    0x0000000000000001
0x5ffe80:    0x00007ff6b1227040    0x00007ff6b12210c9
(gdb) x/42xb 0x7ff6b1223000
0x7ff6b1223000 <__data_start__>:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x7ff6b1223008 <Text>:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x7ff6b1223010 <Text+8>:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x7ff6b1223018 <Text+16>:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x7ff6b1223020 <Text+24>:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x7ff6b1223028 <Text+32>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6b1221479` and is now `0x7ff6b122147b`. The instruction is 2 bytes long (`74 05`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 64, line 67: `add r12d, ecx`

*execute PLUS*

```text
(gdb) x/i $rip
=> 0x7ff6b122147b <main.main_Plus>:    add    r12d,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b1223000     140697510490112        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b122147e     <main.main_Plus+3>
  rbx 0x4                4                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x22               34                     r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x2a               42                     ds     0x2b               43
  rdi 0x3d               61                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6b1227048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76de50           7790160                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b1227040    0x0000000000000002
0x5ffe60:    0x0000000000000002    0x0000000000000008
0x5ffe70:    0x000000000076ded0    0x0000000000000001
0x5ffe80:    0x00007ff6b1227040    0x00007ff6b12210c9
(gdb) x/42xb 0x7ff6b1223000
0x7ff6b1223000 <__data_start__>:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x7ff6b1223008 <Text>:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x7ff6b1223010 <Text+8>:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x7ff6b1223018 <Text+16>:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x7ff6b1223020 <Text+24>:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x7ff6b1223028 <Text+32>:    0x0a    0x00
```

- **What:** `r12d` held `8`. `ecx` holds 34 (in hex `0x22`). The processor calculates 8 + 34 = 42 and puts the result into `r12d`.
- **Registers:**  `r12` was `0x8` and is now `0x2a`. `rip` was `0x7ff6b122147b` and is now `0x7ff6b122147e`. The instruction is 3 bytes long (`41 01 cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 64, line 68: `jmp .main_Show`

*go on*

```text
(gdb) x/i $rip
=> 0x7ff6b122147e <main.main_Plus+3>:    jmp    0x7ff6b1221483 <main.main_Show>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b1223000     140697510490112        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b1221483     <main.main_Show>
  rbx 0x4                4                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x22               34                     r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2a               42                     ds     0x2b               43
  rdi 0x3d               61                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6b1227048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76de50           7790160                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b1227040    0x0000000000000002
0x5ffe60:    0x0000000000000002    0x0000000000000008
0x5ffe70:    0x000000000076ded0    0x0000000000000001
0x5ffe80:    0x00007ff6b1227040    0x00007ff6b12210c9
(gdb) x/42xb 0x7ff6b1223000
0x7ff6b1223000 <__data_start__>:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x7ff6b1223008 <Text>:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x7ff6b1223010 <Text+8>:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x7ff6b1223018 <Text+16>:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x7ff6b1223020 <Text+24>:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x7ff6b1223028 <Text+32>:    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.main_Show`. That stands further down, so the lines in between are skipped. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff6b122147e` and is now `0x7ff6b1221483`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 64, line 72: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6b1221483 <main.main_Show>:    lea    rcx,[rip+0x1b7e]        # 0x7ff6b1223008 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b1223000     140697510490112        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b122148a     <main.main_Show+7>
  rbx 0x4                4                      r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff6b1223008     140697510490120        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2a               42                     ds     0x2b               43
  rdi 0x3d               61                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6b1227048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76de50           7790160                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b1227040    0x0000000000000002
0x5ffe60:    0x0000000000000002    0x0000000000000008
0x5ffe70:    0x000000000076ded0    0x0000000000000001
0x5ffe80:    0x00007ff6b1227040    0x00007ff6b12210c9
(gdb) x/42xb 0x7ff6b1223000
0x7ff6b1223000 <__data_start__>:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x7ff6b1223008 <Text>:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x7ff6b1223010 <Text+8>:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x7ff6b1223018 <Text+16>:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x7ff6b1223020 <Text+24>:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x7ff6b1223028 <Text+32>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6b1223008` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x22` and is now `0x7ff6b1223008`. `rip` was `0x7ff6b1221483` and is now `0x7ff6b122148a`. The instruction is 7 bytes long (`48 8d 0d 7e 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 64, line 73: `mov edx, ebx`

*load the place*

```text
(gdb) x/i $rip
=> 0x7ff6b122148a <main.main_Show+7>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b1223000     140697510490112        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b122148c     <main.main_Show+9>
  rbx 0x4                4                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6b1223008     140697510490120        r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x4                4                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2a               42                     ds     0x2b               43
  rdi 0x3d               61                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6b1227048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76de50           7790160                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b1227040    0x0000000000000002
0x5ffe60:    0x0000000000000002    0x0000000000000008
0x5ffe70:    0x000000000076ded0    0x0000000000000001
0x5ffe80:    0x00007ff6b1227040    0x00007ff6b12210c9
(gdb) x/42xb 0x7ff6b1223000
0x7ff6b1223000 <__data_start__>:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x7ff6b1223008 <Text>:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x7ff6b1223010 <Text+8>:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x7ff6b1223018 <Text+16>:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x7ff6b1223020 <Text+24>:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x7ff6b1223028 <Text+32>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is `4`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x4`. `rip` was `0x7ff6b122148a` and is now `0x7ff6b122148c`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 64, line 74: `mov r8d, r13d`

*load the instruction*

```text
(gdb) x/i $rip
=> 0x7ff6b122148c <main.main_Show+9>:    mov    r8d,r13d
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b1223000     140697510490112      * r8  0x2                2                    * rip    0x7ff6b122148f     <main.main_Show+12>
  rbx 0x4                4                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6b1223008     140697510490120        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x4                4                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2a               42                     ds     0x2b               43
  rdi 0x3d               61                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6b1227048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76de50           7790160                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b1227040    0x0000000000000002
0x5ffe60:    0x0000000000000002    0x0000000000000008
0x5ffe70:    0x000000000076ded0    0x0000000000000001
0x5ffe80:    0x00007ff6b1227040    0x00007ff6b12210c9
(gdb) x/42xb 0x7ff6b1223000
0x7ff6b1223000 <__data_start__>:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x7ff6b1223008 <Text>:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x7ff6b1223010 <Text+8>:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x7ff6b1223018 <Text+16>:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x7ff6b1223020 <Text+24>:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x7ff6b1223028 <Text+32>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `r8d`. The number is `2`. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `r13d` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x2`. `rip` was `0x7ff6b122148c` and is now `0x7ff6b122148f`. The instruction is 3 bytes long (`45 89 e8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 64, line 75: `mov r9d, r12d`

*load the box*

```text
(gdb) x/i $rip
=> 0x7ff6b122148f <main.main_Show+12>:    mov    r9d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b1223000     140697510490112        r8  0x2                2                    * rip    0x7ff6b1221492     <main.main_Show+15>
  rbx 0x4                4                    * r9  0x2a               42                     eflags 0x202              [ IF ]
  rcx 0x7ff6b1223008     140697510490120        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x4                4                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2a               42                     ds     0x2b               43
  rdi 0x3d               61                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6b1227048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76de50           7790160                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b1227040    0x0000000000000002
0x5ffe60:    0x0000000000000002    0x0000000000000008
0x5ffe70:    0x000000000076ded0    0x0000000000000001
0x5ffe80:    0x00007ff6b1227040    0x00007ff6b12210c9
(gdb) x/42xb 0x7ff6b1223000
0x7ff6b1223000 <__data_start__>:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x7ff6b1223008 <Text>:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x7ff6b1223010 <Text+8>:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x7ff6b1223018 <Text+16>:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x7ff6b1223020 <Text+24>:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x7ff6b1223028 <Text+32>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `r12d` into `r9d`. The number is 42 (in hex `0x2a`). Before, `r9d` held 8258 (in hex `0x2042`). That old number is gone now. `r12d` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x2042` and is now `0x2a`. `rip` was `0x7ff6b122148f` and is now `0x7ff6b1221492`. The instruction is 3 bytes long (`45 89 e1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 64, line 76: `call printf`

*show them*

```text
(gdb) x/i $rip
=> 0x7ff6b1221492 <main.main_Show+15>:    call   0x7ff6b1222600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x1f               31                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b1221497     <main.main_Show+20>
  rbx 0x4                4                    * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6e           6290030                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2a               42                     ds     0x2b               43
  rdi 0x3d               61                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6b1227048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76de50           7790160                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b1227040    0x0000000000000004
0x5ffe60:    0x0000000000000002    0x000000000000002a
0x5ffe70:    0x000000000076ded0    0x0000000000000001
0x5ffe80:    0x00007ff6b1227040    0x00007ff6b12210c9
(gdb) x/42xb 0x7ff6b1223000
0x7ff6b1223000 <__data_start__>:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x7ff6b1223008 <Text>:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x7ff6b1223010 <Text+8>:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x7ff6b1223018 <Text+16>:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x7ff6b1223020 <Text+24>:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x7ff6b1223028 <Text+32>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 31 (in hex `0x1f`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff6b1223000` and is now `0x1f`. `rcx` was `0x7ff6b1223008` and is now `0x5ffda0`. `rdx` was `0x4` and is now `0x10000`. `r8` was `0x2` and is now `0x7ffffffffffffffc`. `r9` was `0x2a` and is now `0x2042`. `r10` was `0x5ffa6f` and is now `0x5ffa6e`. `rip` was `0x7ff6b1221492` and is now `0x7ff6b1221497`. The instruction is 5 bytes long (`e8 69 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 52 of 64, line 77: `add ebx, 2`

*go to the next instruction*

```text
(gdb) x/i $rip
=> 0x7ff6b1221497 <main.main_Show+20>:    add    ebx,0x2
(gdb) stepi
(gdb) info registers
  rax 0x1f               31                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b122149a     <main.main_Show+23>
* rbx 0x6                6                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2a               42                     ds     0x2b               43
  rdi 0x3d               61                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6b1227048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76de50           7790160                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b1227040    0x0000000000000004
0x5ffe60:    0x0000000000000002    0x000000000000002a
0x5ffe70:    0x000000000076ded0    0x0000000000000001
0x5ffe80:    0x00007ff6b1227040    0x00007ff6b12210c9
(gdb) x/42xb 0x7ff6b1223000
0x7ff6b1223000 <__data_start__>:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x7ff6b1223008 <Text>:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x7ff6b1223010 <Text+8>:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x7ff6b1223018 <Text+16>:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x7ff6b1223020 <Text+24>:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x7ff6b1223028 <Text+32>:    0x0a    0x00
```

- **What:** `ebx` held `4`. The processor calculates 4 + 2 = 6 and puts the result into `ebx`.
- **Registers:**  `rbx` was `0x4` and is now `0x6`. `rip` was `0x7ff6b1221497` and is now `0x7ff6b122149a`. The instruction is 3 bytes long (`83 c3 02`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 64, line 78: `jmp .main_Fetch`

*repeat*

```text
(gdb) x/i $rip
=> 0x7ff6b122149a <main.main_Show+23>:    jmp    0x7ff6b122145e <main.main_Fetch>
(gdb) stepi
(gdb) info registers
  rax 0x1f               31                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b122145e     <main.main_Fetch>
  rbx 0x6                6                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2a               42                     ds     0x2b               43
  rdi 0x3d               61                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6b1227048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76de50           7790160                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b1227040    0x0000000000000004
0x5ffe60:    0x0000000000000002    0x000000000000002a
0x5ffe70:    0x000000000076ded0    0x0000000000000001
0x5ffe80:    0x00007ff6b1227040    0x00007ff6b12210c9
(gdb) x/42xb 0x7ff6b1223000
0x7ff6b1223000 <__data_start__>:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x7ff6b1223008 <Text>:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x7ff6b1223010 <Text+8>:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x7ff6b1223018 <Text+16>:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x7ff6b1223020 <Text+24>:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x7ff6b1223028 <Text+32>:    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.main_Fetch`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff6b122149a` and is now `0x7ff6b122145e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 64, line 58: `lea rax, [Program]`

*load address of the program*

```text
(gdb) x/i $rip
=> 0x7ff6b122145e <main.main_Fetch>:    lea    rax,[rip+0x1b9b]        # 0x7ff6b1223000 <__data_start__>
(gdb) stepi
(gdb) info registers
* rax 0x7ff6b1223000     140697510490112        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b1221465     <main.main_Fetch+7>
  rbx 0x6                6                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2a               42                     ds     0x2b               43
  rdi 0x3d               61                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6b1227048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76de50           7790160                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b1227040    0x0000000000000004
0x5ffe60:    0x0000000000000002    0x000000000000002a
0x5ffe70:    0x000000000076ded0    0x0000000000000001
0x5ffe80:    0x00007ff6b1227040    0x00007ff6b12210c9
(gdb) x/42xb 0x7ff6b1223000
0x7ff6b1223000 <__data_start__>:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x7ff6b1223008 <Text>:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x7ff6b1223010 <Text+8>:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x7ff6b1223018 <Text+16>:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x7ff6b1223020 <Text+24>:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x7ff6b1223028 <Text+32>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6b1223000` goes into `rax`. This is the address of `Program`.
- **Registers:**  `rax` was `0x1f` and is now `0x7ff6b1223000`. `rip` was `0x7ff6b122145e` and is now `0x7ff6b1221465`. The instruction is 7 bytes long (`48 8d 05 9b 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 64, line 59: `movzx r13d, byte [rax+rbx]`

*fetch the instruction*

```text
(gdb) x/i $rip
=> 0x7ff6b1221465 <main.main_Fetch+7>:    movzx  r13d,BYTE PTR [rax+rbx*1]
(gdb) x/1xb 0x7ff6b1223006
0x7ff6b1223006 <__data_start__+6>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b1223000     140697510490112        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b122146a     <main.main_Fetch+12>
  rbx 0x6                6                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2a               42                     ds     0x2b               43
  rdi 0x3d               61                   * r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6b1227048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76de50           7790160                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b1227040    0x0000000000000004
0x5ffe60:    0x0000000000000002    0x000000000000002a
0x5ffe70:    0x000000000076ded0    0x0000000000000001
0x5ffe80:    0x00007ff6b1227040    0x00007ff6b12210c9
(gdb) x/1xb 0x7ff6b1223006
0x7ff6b1223006 <__data_start__+6>:    0x00
(gdb) x/42xb 0x7ff6b1223000
0x7ff6b1223000 <__data_start__>:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x7ff6b1223008 <Text>:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x7ff6b1223010 <Text+8>:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x7ff6b1223018 <Text+16>:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x7ff6b1223020 <Text+24>:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x7ff6b1223028 <Text+32>:    0x0a    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff6b1223000` and `rbx` holds `6`. It calculates `rax+rbx` and gets `0x7ff6b1223006`. That is the place that we call `Program+6`. It takes the small number `0` from the memory at `[rax+rbx]` (1 byte) and puts it into the larger `r13d` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `r13` was `0x2` and is now `0x0`. `rip` was `0x7ff6b1221465` and is now `0x7ff6b122146a`. The instruction is 5 bytes long (`44 0f b6 2c 18`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6b1223006` (`Program+6`): `00`. The lowest byte stands first. Reading does not change them.

#### Step 56 of 64, line 60: `movzx ecx, byte [rax+rbx+1]`

*fetch its number*

```text
(gdb) x/i $rip
=> 0x7ff6b122146a <main.main_Fetch+12>:    movzx  ecx,BYTE PTR [rax+rbx*1+0x1]
(gdb) x/1xb 0x7ff6b1223007
0x7ff6b1223007 <__data_start__+7>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b1223000     140697510490112        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b122146f     <main.main_Decode>
  rbx 0x6                6                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x0                0                      r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2a               42                     ds     0x2b               43
  rdi 0x3d               61                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6b1227048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76de50           7790160                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b1227040    0x0000000000000004
0x5ffe60:    0x0000000000000002    0x000000000000002a
0x5ffe70:    0x000000000076ded0    0x0000000000000001
0x5ffe80:    0x00007ff6b1227040    0x00007ff6b12210c9
(gdb) x/1xb 0x7ff6b1223007
0x7ff6b1223007 <__data_start__+7>:    0x00
(gdb) x/42xb 0x7ff6b1223000
0x7ff6b1223000 <__data_start__>:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x7ff6b1223008 <Text>:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x7ff6b1223010 <Text+8>:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x7ff6b1223018 <Text+16>:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x7ff6b1223020 <Text+24>:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x7ff6b1223028 <Text+32>:    0x0a    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff6b1223000` and `rbx` holds `6`. It calculates `rax+rbx+0x1` and gets `0x7ff6b1223007`. That is the place that we call `Program+7`. It takes the small number `0` from the memory at `[rax+rbx+1]` (1 byte) and puts it into the larger `ecx` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x0`. `rip` was `0x7ff6b122146a` and is now `0x7ff6b122146f`. The instruction is 5 bytes long (`0f b6 4c 18 01`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6b1223007` (`Program+7`): `00`. The lowest byte stands first. Reading does not change them.

#### Step 57 of 64, line 62: `cmp r13d, STOP`

*is it STOP?*

```text
(gdb) x/i $rip
=> 0x7ff6b122146f <main.main_Decode>:    cmp    r13d,0x0
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b1223000     140697510490112        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b1221473     <main.main_Decode+4>
  rbx 0x6                6                      r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2a               42                     ds     0x2b               43
  rdi 0x3d               61                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6b1227048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76de50           7790160                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b1227040    0x0000000000000004
0x5ffe60:    0x0000000000000002    0x000000000000002a
0x5ffe70:    0x000000000076ded0    0x0000000000000001
0x5ffe80:    0x00007ff6b1227040    0x00007ff6b12210c9
(gdb) x/42xb 0x7ff6b1223000
0x7ff6b1223000 <__data_start__>:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x7ff6b1223008 <Text>:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x7ff6b1223010 <Text+8>:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x7ff6b1223018 <Text+16>:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x7ff6b1223020 <Text+24>:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x7ff6b1223028 <Text+32>:    0x0a    0x00
```

- **What:** `cmp` compares `r13d`, which holds `0`, with the number `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6b122146f` and is now `0x7ff6b1221473`. The instruction is 4 bytes long (`41 83 fd 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 64, line 63: `je .main_Pop_Registers`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff6b1221473 <main.main_Decode+4>:    je     0x7ff6b122149c <main.main_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b1223000     140697510490112        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b122149c     <main.main_Pop_Regi…
  rbx 0x6                6                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2a               42                     ds     0x2b               43
  rdi 0x3d               61                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6b1227048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76de50           7790160                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b1227040    0x0000000000000004
0x5ffe60:    0x0000000000000002    0x000000000000002a
0x5ffe70:    0x000000000076ded0    0x0000000000000001
0x5ffe80:    0x00007ff6b1227040    0x00007ff6b12210c9
(gdb) x/42xb 0x7ff6b1223000
0x7ff6b1223000 <__data_start__>:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x7ff6b1223008 <Text>:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x7ff6b1223010 <Text+8>:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x7ff6b1223018 <Text+16>:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x7ff6b1223020 <Text+24>:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x7ff6b1223028 <Text+32>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Pop_Registers`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6b1221473` and is now `0x7ff6b122149c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 64, line 80: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff6b122149c <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b122149e     <main.main_Pop_Regi…
  rbx 0x6                6                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2a               42                     ds     0x2b               43
  rdi 0x3d               61                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6b1227048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76de50           7790160                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b1227040    0x0000000000000004
0x5ffe60:    0x0000000000000002    0x000000000000002a
0x5ffe70:    0x000000000076ded0    0x0000000000000001
0x5ffe80:    0x00007ff6b1227040    0x00007ff6b12210c9
(gdb) x/42xb 0x7ff6b1223000
0x7ff6b1223000 <__data_start__>:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x7ff6b1223008 <Text>:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x7ff6b1223010 <Text+8>:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x7ff6b1223018 <Text+16>:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x7ff6b1223020 <Text+24>:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x7ff6b1223028 <Text+32>:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0xb1223000`.
- **Registers:**  `rax` was `0x7ff6b1223000` and is now `0x0`. `rip` was `0x7ff6b122149c` and is now `0x7ff6b122149e`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 64, line 81: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6b122149e <main.main_Pop_Registers+2>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b12214a2     <main.main_Pop_Regi…
  rbx 0x6                6                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2a               42                     ds     0x2b               43
  rdi 0x3d               61                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6b1227048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe70           0x5ffe70               r15 0x76de50           7790160                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe70:    0x000000000076ded0    0x0000000000000001
0x5ffe80:    0x00007ff6b1227040    0x00007ff6b12210c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6b12214b0
(gdb) x/42xb 0x7ff6b1223000
0x7ff6b1223000 <__data_start__>:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x7ff6b1223008 <Text>:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x7ff6b1223010 <Text+8>:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x7ff6b1223018 <Text+16>:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x7ff6b1223020 <Text+24>:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x7ff6b1223028 <Text+32>:    0x0a    0x00
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 + 32 = 6291056 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe70`. `rip` was `0x7ff6b122149e` and is now `0x7ff6b12214a2`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 61 of 64, line 82: `pop r13`

*pop r13 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6b12214a2 <main.main_Pop_Registers+6>:    pop    r13
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b12214a4     <main.main_Pop_Regi…
  rbx 0x6                6                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2a               42                     ds     0x2b               43
  rdi 0x3d               61                   * r13 0x76ded0           7790288                es     0x2b               43
  rbp 0x7ff6b1227048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x76de50           7790160                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff6b1227040
0x5ffe88:    0x00007ff6b12210c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6b12214b0    0x00000000005ffedc
(gdb) x/42xb 0x7ff6b1223000
0x7ff6b1223000 <__data_start__>:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x7ff6b1223008 <Text>:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x7ff6b1223010 <Text+8>:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x7ff6b1223018 <Text+16>:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x7ff6b1223020 <Text+24>:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x7ff6b1223028 <Text+32>:    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r13`: 7790288 (in hex `0x76ded0`). Then `rsp` becomes 8 larger: `0x5ffe70` becomes `0x5ffe78`.
- **Registers:**  `rsp` was `0x5ffe70` and is now `0x5ffe78`. `r13` was `0x0` and is now `0x76ded0`. `rip` was `0x7ff6b12214a2` and is now `0x7ff6b12214a4`. The instruction is 2 bytes long (`41 5d`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe70`. There stood `d0 de 76 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 62 of 64, line 83: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6b12214a4 <main.main_Pop_Registers+8>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b12214a6     <main.main_Pop_Regi…
  rbx 0x6                6                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x76ded0           7790288                es     0x2b               43
  rbp 0x7ff6b1227048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x76de50           7790160                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff6b1227040    0x00007ff6b12210c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6b12214b0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/42xb 0x7ff6b1223000
0x7ff6b1223000 <__data_start__>:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x7ff6b1223008 <Text>:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x7ff6b1223010 <Text+8>:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x7ff6b1223018 <Text+16>:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x7ff6b1223020 <Text+24>:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x7ff6b1223028 <Text+32>:    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe78` becomes `0x5ffe80`.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe80`. `r12` was `0x2a` and is now `0x1`. `rip` was `0x7ff6b12214a4` and is now `0x7ff6b12214a6`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe78`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 63 of 64, line 84: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6b12214a6 <main.main_Pop_Registers+10>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b12214a7     <main.main_Pop_Regi…
* rbx 0x7ff6b1227040     140697510506560        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x76ded0           7790288                es     0x2b               43
  rbp 0x7ff6b1227048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x76de50           7790160                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff6b12210c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6b12214b0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/42xb 0x7ff6b1223000
0x7ff6b1223000 <__data_start__>:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x7ff6b1223008 <Text>:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x7ff6b1223010 <Text+8>:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x7ff6b1223018 <Text+16>:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x7ff6b1223020 <Text+24>:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x7ff6b1223028 <Text+32>:    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff6b1227040`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0x6` and is now `0x7ff6b1227040`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff6b12214a6` and is now `0x7ff6b12214a7`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `40 70 22 b1 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 64 of 64, line 85: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff6b12214a7 <main.main_Pop_Registers+11>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b12210c9     <__tmainCRTStartup+…
  rbx 0x7ff6b1227040     140697510506560        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x76ded0           7790288                es     0x2b               43
  rbp 0x7ff6b1227048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x76de50           7790160                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6b12214b0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/42xb 0x7ff6b1223000
0x7ff6b1223000 <__data_start__>:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x7ff6b1223008 <Text>:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x7ff6b1223010 <Text+8>:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x7ff6b1223018 <Text+16>:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x7ff6b1223020 <Text+24>:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x7ff6b1223028 <Text+32>:    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6b12210c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff6b12214a7` and is now `0x7ff6b12210c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 22 b1 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**This page shows the steps 31 to 64 of the 64 steps of `tiny`.** You find all of them in the extra book [09-processor.pdf](../textbook/steps/09-processor.pdf).

---

## More Programs

The extra book [09-processor.pdf](../textbook/steps/09-processor.pdf) shows the steps of the other programs of this chapter, too: `less` (85).

[Back to Week 11](WEEK011.md)
