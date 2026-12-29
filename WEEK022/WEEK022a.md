# Week 22a: Every Line and Every Step in GDB

This is the second notebook of [Week 22](WEEK022.md), *Flags: Who Changes Them and How to Read Them*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 21a](../WEEK021/WEEK021a.md) has stopped. There you also find the source code of `flags`, and the way into `gdb`.

#### Step 62 of 127, line 79: `movzx r8d, byte [rbx+1]`

*load the second number*

```text
(gdb) x/i $rip
=> 0x7ff7edf31495 <main.main_Show+10>:    movzx  r8d,BYTE PTR [rbx+0x1]
(gdb) x/1xb 0x7ff7edf33005
0x7ff7edf33005 <__data_start__+5>:    0x64
(gdb) stepi
(gdb) info registers
  rax 0xc8               200                  * r8  0x64               100                  * rip    0x7ff7edf3149a     <main.main_Show+15>
  rbx 0x7ff7edf33004     140702825787396        r9  0x2042             8258                   eflags 0xa82              [ SF IF OF ]
  rcx 0x7ff7edf3300a     140702825787402        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x64               100                    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xc8               200                    es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf33005
0x7ff7edf33005 <__data_start__+5>:    0x64
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7edf33004`. It calculates `rbx+0x1` and gets `0x7ff7edf33005`. That is the place that we call `Pairs+5`. It takes the small number 100 (in hex `0x64`) from the memory at `[rbx+1]` (1 byte) and puts it into the larger `r8d` (4 bytes). The new upper bits are filled with 0. The result is 100 (in hex `0x64`).
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x64`. `rip` was `0x7ff7edf31495` and is now `0x7ff7edf3149a`. The instruction is 5 bytes long (`44 0f b6 43 01`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=1`
- **Memory:** The step reads the bytes at `0x7ff7edf33005` (`Pairs+5`): `64`. The lowest byte stands first. Reading does not change them.

#### Step 63 of 127, line 80: `mov r9d, r13d`

*load the sum*

```text
(gdb) x/i $rip
=> 0x7ff7edf3149a <main.main_Show+15>:    mov    r9d,r13d
(gdb) stepi
(gdb) info registers
  rax 0xc8               200                    r8  0x64               100                  * rip    0x7ff7edf3149d     <main.main_Show+18>
  rbx 0x7ff7edf33004     140702825787396      * r9  0xc8               200                    eflags 0xa82              [ SF IF OF ]
  rcx 0x7ff7edf3300a     140702825787402        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x64               100                    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xc8               200                    es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `r9d`. The number is 200 (in hex `0xc8`). Before, `r9d` held 8258 (in hex `0x2042`). That old number is gone now. `r13d` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x2042` and is now `0xc8`. `rip` was `0x7ff7edf3149a` and is now `0x7ff7edf3149d`. The instruction is 3 bytes long (`45 89 e9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=1`
- **Memory:** This step does not touch the memory.

#### Step 64 of 127, line 81: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7edf3149d <main.main_Show+18>:    call   0x7ff7edf32640 <printf>
(gdb) nexti
(gdb) info registers
* rax 0xf                15                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf314a2     <main.main_Show+23>
  rbx 0x7ff7edf33004     140702825787396      * r9  0x5ff840           6289472              * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6d           6290029                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xc8               200                    es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000064
0x5ffe60:    0x0000000000000064    0x00000000000000c8
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 15 (in hex `0xf`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xc8` and is now `0xf`. `rcx` was `0x7ff7edf3300a` and is now `0x5ffda0`. `rdx` was `0x64` and is now `0x10000`. `r8` was `0x64` and is now `0x7ffffffffffffffc`. `r9` was `0xc8` and is now `0x5ff840`. `r10` was `0x5ffa6f` and is now `0x5ffa6d`. `rip` was `0x7ff7edf3149d` and is now `0x7ff7edf314a2`. The instruction is 5 bytes long (`e8 9e 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` **`OF=0`**
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 65 of 127, line 82: `lea rcx, [Text_Flags]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7edf314a2 <main.main_Show+23>:    lea    rcx,[rip+0x1b71]        # 0x7ff7edf3301a <Text_Flags>
(gdb) stepi
(gdb) info registers
  rax 0xf                15                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf314a9     <main.main_Show+30>
  rbx 0x7ff7edf33004     140702825787396        r9  0x5ff840           6289472                eflags 0x206              [ PF IF ]
* rcx 0x7ff7edf3301a     140702825787418        r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xc8               200                    es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000064
0x5ffe60:    0x0000000000000064    0x00000000000000c8
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7edf3301a` goes into `rcx`. This is the address of `Text_Flags`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff7edf3301a`. `rip` was `0x7ff7edf314a2` and is now `0x7ff7edf314a9`. The instruction is 7 bytes long (`48 8d 0d 71 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 127, line 83: `movzx edx, byte [Flags]`

*load the carry flag*

```text
(gdb) x/i $rip
=> 0x7ff7edf314a9 <main.main_Show+30>:    movzx  edx,BYTE PTR [rip+0x5b80]        # 0x7ff7edf37030 <Flags>
(gdb) x/1xb 0x7ff7edf37030
0x7ff7edf37030 <Flags>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0xf                15                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf314b0     <main.main_Show+37>
  rbx 0x7ff7edf33004     140702825787396        r9  0x5ff840           6289472                eflags 0x206              [ PF IF ]
  rcx 0x7ff7edf3301a     140702825787418        r10 0x5ffa6d           6290029                cs     0x33               51
* rdx 0x0                0                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xc8               200                    es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000064
0x5ffe60:    0x0000000000000064    0x00000000000000c8
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf37030
0x7ff7edf37030 <Flags>:    0x00
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7edf37030`. It takes the small number `0` from the memory at `[Flags]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rdx` was `0x10000` and is now `0x0`. `rip` was `0x7ff7edf314a9` and is now `0x7ff7edf314b0`. The instruction is 7 bytes long (`0f b6 15 80 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7edf37030`: `00`. The lowest byte stands first. Reading does not change them.

#### Step 67 of 127, line 84: `movzx r8d, byte [Flags+1]`

*load the zero flag*

```text
(gdb) x/i $rip
=> 0x7ff7edf314b0 <main.main_Show+37>:    movzx  r8d,BYTE PTR [rip+0x5b79]        # 0x7ff7edf37031 <Flags+1>
(gdb) x/1xb 0x7ff7edf37031
0x7ff7edf37031 <Flags+1>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0xf                15                   * r8  0x0                0                    * rip    0x7ff7edf314b8     <main.main_Show+45>
  rbx 0x7ff7edf33004     140702825787396        r9  0x5ff840           6289472                eflags 0x206              [ PF IF ]
  rcx 0x7ff7edf3301a     140702825787418        r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xc8               200                    es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000064
0x5ffe60:    0x0000000000000064    0x00000000000000c8
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf37031
0x7ff7edf37031 <Flags+1>:    0x00
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7edf37031`. It takes the small number `0` from the memory at `[Flags+1]` (1 byte) and puts it into the larger `r8d` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x0`. `rip` was `0x7ff7edf314b0` and is now `0x7ff7edf314b8`. The instruction is 8 bytes long (`44 0f b6 05 79 5b 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7edf37031`: `00`. The lowest byte stands first. Reading does not change them.

#### Step 68 of 127, line 85: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7edf314b8 <main.main_Show+45>:    call   0x7ff7edf32640 <printf>
(gdb) nexti
(gdb) info registers
* rax 0xd                13                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf314bd     <main.main_Show+50>
  rbx 0x7ff7edf33004     140702825787396        r9  0x5ff840           6289472                eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xc8               200                    es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 13 (in hex `0xd`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xf` and is now `0xd`. `rcx` was `0x7ff7edf3301a` and is now `0x5ffda0`. `rdx` was `0x0` and is now `0x10000`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r10` was `0x5ffa6d` and is now `0x5ffa6f`. `rip` was `0x7ff7edf314b8` and is now `0x7ff7edf314bd`. The instruction is 5 bytes long (`e8 83 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 69 of 127, line 86: `lea rcx, [Text_More]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7edf314bd <main.main_Show+50>:    lea    rcx,[rip+0x1b66]        # 0x7ff7edf3302a <Text_More>
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf314c4     <main.main_Show+57>
  rbx 0x7ff7edf33004     140702825787396        r9  0x5ff840           6289472                eflags 0x206              [ PF IF ]
* rcx 0x7ff7edf3302a     140702825787434        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xc8               200                    es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7edf3302a` goes into `rcx`. This is the address of `Text_More`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff7edf3302a`. `rip` was `0x7ff7edf314bd` and is now `0x7ff7edf314c4`. The instruction is 7 bytes long (`48 8d 0d 66 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 70 of 127, line 87: `movzx edx, byte [Flags+2]`

*load the sign flag*

```text
(gdb) x/i $rip
=> 0x7ff7edf314c4 <main.main_Show+57>:    movzx  edx,BYTE PTR [rip+0x5b67]        # 0x7ff7edf37032 <Flags+2>
(gdb) x/1xb 0x7ff7edf37032
0x7ff7edf37032 <Flags+2>:    0x01
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf314cb     <main.main_Show+64>
  rbx 0x7ff7edf33004     140702825787396        r9  0x5ff840           6289472                eflags 0x206              [ PF IF ]
  rcx 0x7ff7edf3302a     140702825787434        r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x1                1                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xc8               200                    es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf37032
0x7ff7edf37032 <Flags+2>:    0x01
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7edf37032`. It takes the small number `1` from the memory at `[Flags+2]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `rdx` was `0x10000` and is now `0x1`. `rip` was `0x7ff7edf314c4` and is now `0x7ff7edf314cb`. The instruction is 7 bytes long (`0f b6 15 67 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7edf37032`: `01`. The lowest byte stands first. Reading does not change them.

#### Step 71 of 127, line 88: `movzx r8d, byte [Flags+3]`

*load the overflow flag*

```text
(gdb) x/i $rip
=> 0x7ff7edf314cb <main.main_Show+64>:    movzx  r8d,BYTE PTR [rip+0x5b60]        # 0x7ff7edf37033 <Flags+3>
(gdb) x/1xb 0x7ff7edf37033
0x7ff7edf37033 <Flags+3>:    0x01
(gdb) stepi
(gdb) info registers
  rax 0xd                13                   * r8  0x1                1                    * rip    0x7ff7edf314d3     <main.main_Show+72>
  rbx 0x7ff7edf33004     140702825787396        r9  0x5ff840           6289472                eflags 0x206              [ PF IF ]
  rcx 0x7ff7edf3302a     140702825787434        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xc8               200                    es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf37033
0x7ff7edf37033 <Flags+3>:    0x01
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7edf37033`. It takes the small number `1` from the memory at `[Flags+3]` (1 byte) and puts it into the larger `r8d` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x1`. `rip` was `0x7ff7edf314cb` and is now `0x7ff7edf314d3`. The instruction is 8 bytes long (`44 0f b6 05 60 5b 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7edf37033`: `01`. The lowest byte stands first. Reading does not change them.

#### Step 72 of 127, line 89: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7edf314d3 <main.main_Show+72>:    call   0x7ff7edf32640 <printf>
(gdb) nexti
(gdb) info registers
  rax 0xd                13                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf314d8     <main.main_Show+77>
  rbx 0x7ff7edf33004     140702825787396      * r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xc8               200                    es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000001
0x5ffe60:    0x0000000000000001    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 13 (in hex `0xd`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff7edf3302a` and is now `0x5ffda0`. `rdx` was `0x1` and is now `0x10000`. `r8` was `0x1` and is now `0x7ffffffffffffffc`. `r9` was `0x5ff840` and is now `0x2042`. `rip` was `0x7ff7edf314d3` and is now `0x7ff7edf314d8`. The instruction is 5 bytes long (`e8 68 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 73 of 127, line 90: `add rbx, 2`

*go to the next pair*

```text
(gdb) x/i $rip
=> 0x7ff7edf314d8 <main.main_Show+77>:    add    rbx,0x2
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf314dc     <main.main_Show+81>
* rbx 0x7ff7edf33006     140702825787398        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xc8               200                    es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000001
0x5ffe60:    0x0000000000000001    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** `rbx` held `0x7ff7edf33004`. The processor calculates 0x7ff7edf33004 + 2 = 0x7ff7edf33006 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff7edf33004` and is now `0x7ff7edf33006`. `rip` was `0x7ff7edf314d8` and is now `0x7ff7edf314dc`. The instruction is 4 bytes long (`48 83 c3 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 74 of 127, line 91: `dec r12d`

*count down*

```text
(gdb) x/i $rip
=> 0x7ff7edf314dc <main.main_Show+81>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf314df     <main.main_Show+84>
  rbx 0x7ff7edf33006     140702825787398        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xc8               200                    es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000001
0x5ffe60:    0x0000000000000001    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** `r12d` held `3`. `dec` subtracts 1, and now it holds `2`.
- **Registers:**  `r12` was `0x3` and is now `0x2`. `rip` was `0x7ff7edf314dc` and is now `0x7ff7edf314df`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 127, line 92: `jnz .main_Add`

*repeat for all pairs*

```text
(gdb) x/i $rip
=> 0x7ff7edf314df <main.main_Show+84>:    jne    0x7ff7edf31466 <main.main_Add>
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf31466     <main.main_Add>
  rbx 0x7ff7edf33006     140702825787398        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xc8               200                    es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000001
0x5ffe60:    0x0000000000000001    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Add`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7edf314df` and is now `0x7ff7edf31466`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 76 of 127, line 69: `mov al, [rbx]`

*load the first number*

```text
(gdb) x/i $rip
=> 0x7ff7edf31466 <main.main_Add>:    mov    al,BYTE PTR [rbx]
(gdb) x/1xb 0x7ff7edf33006
0x7ff7edf33006 <__data_start__+6>:    0xfb
(gdb) stepi
(gdb) info registers
* rax 0xfb               251                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf31468     <main.main_Add+2>
  rbx 0x7ff7edf33006     140702825787398        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xc8               200                    es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000001
0x5ffe60:    0x0000000000000001    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf33006
0x7ff7edf33006 <__data_start__+6>:    0xfb
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7edf33006`. That is the address: `0x7ff7edf33006`. That is the place that we call `Pairs+6`. It copies 1 byte from the memory at `[rbx]` into `al`. The number is `0xfb` (with a sign that is -5). Before, `al` held 13 (in hex `0xd`). That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies. `al` is only 1 byte of `rax`. The other bytes of `rax` stay as they were.
- **Registers:**  `rax` was `0xd` and is now `0xfb`. `rip` was `0x7ff7edf31466` and is now `0x7ff7edf31468`. The instruction is 2 bytes long (`8a 03`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7edf33006` (`Pairs+6`): `fb`. The lowest byte stands first. Reading does not change them.

#### Step 77 of 127, line 70: `add al, [rbx+1]`

*add the second one*

```text
(gdb) x/i $rip
=> 0x7ff7edf31468 <main.main_Add+2>:    add    al,BYTE PTR [rbx+0x1]
(gdb) x/1xb 0x7ff7edf33007
0x7ff7edf33007 <__data_start__+7>:    0x05
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf3146b     <main.main_Add+5>
  rbx 0x7ff7edf33006     140702825787398        r9  0x2042             8258                 * eflags 0x257              [ CF PF AF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xc8               200                    es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000001
0x5ffe60:    0x0000000000000001    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf33007
0x7ff7edf33007 <__data_start__+7>:    0x05
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7edf33006`. It calculates `rbx+0x1` and gets `0x7ff7edf33007`. That is the place that we call `Pairs+7`. `al` held `0xfb` (with a sign that is -5). The memory at `[rbx+1]` holds `5`. The processor calculates -5 + 5 = 0 and puts the result into `al`.
- **Registers:**  `rax` was `0xfb` and is now `0x0`. `rip` was `0x7ff7edf31468` and is now `0x7ff7edf3146b`. The instruction is 3 bytes long (`02 43 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7edf33007` (`Pairs+7`): `05`. The lowest byte stands first. Reading does not change them.

#### Step 78 of 127, line 71: `setc [Flags]`

*store the carry flag*

```text
(gdb) x/i $rip
=> 0x7ff7edf3146b <main.main_Add+5>:    setb   BYTE PTR [rip+0x5bbe]        # 0x7ff7edf37030 <Flags>
(gdb) x/1xb 0x7ff7edf37030
0x7ff7edf37030 <Flags>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf31472     <main.main_Add+12>
  rbx 0x7ff7edf33006     140702825787398        r9  0x2042             8258                   eflags 0x257              [ CF PF AF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xc8               200                    es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000001
0x5ffe60:    0x0000000000000001    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf37030
0x7ff7edf37030 <Flags>:    0x01
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7edf37030`. It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. The answer is yes, so the memory at `[Flags]` becomes 1.
- **Registers:**  `rip` was `0x7ff7edf3146b` and is now `0x7ff7edf31472`. The instruction is 7 bytes long (`0f 92 05 be 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff7edf37030` were `00` and are now `01`. The lowest byte stands first.

#### Step 79 of 127, line 72: `setz [Flags+1]`

*store the zero flag*

```text
(gdb) x/i $rip
=> 0x7ff7edf31472 <main.main_Add+12>:    sete   BYTE PTR [rip+0x5bb8]        # 0x7ff7edf37031 <Flags+1>
(gdb) x/1xb 0x7ff7edf37031
0x7ff7edf37031 <Flags+1>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf31479     <main.main_Add+19>
  rbx 0x7ff7edf33006     140702825787398        r9  0x2042             8258                   eflags 0x257              [ CF PF AF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xc8               200                    es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000001
0x5ffe60:    0x0000000000000001    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf37031
0x7ff7edf37031 <Flags+1>:    0x01
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7edf37031`. It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. The answer is yes, so the memory at `[Flags+1]` becomes 1.
- **Registers:**  `rip` was `0x7ff7edf31472` and is now `0x7ff7edf31479`. The instruction is 7 bytes long (`0f 94 05 b8 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff7edf37031` were `00` and are now `01`. The lowest byte stands first.

#### Step 80 of 127, line 73: `sets [Flags+2]`

*store the sign flag*

```text
(gdb) x/i $rip
=> 0x7ff7edf31479 <main.main_Add+19>:    sets   BYTE PTR [rip+0x5bb2]        # 0x7ff7edf37032 <Flags+2>
(gdb) x/1xb 0x7ff7edf37032
0x7ff7edf37032 <Flags+2>:    0x01
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf31480     <main.main_Add+26>
  rbx 0x7ff7edf33006     140702825787398        r9  0x2042             8258                   eflags 0x257              [ CF PF AF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xc8               200                    es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000001
0x5ffe60:    0x0000000000000001    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf37032
0x7ff7edf37032 <Flags+2>:    0x00
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7edf37032`. It asks the flags: is it true that the result was below 0? That is so when SF is 1. The answer is no, so the memory at `[Flags+2]` becomes 0.
- **Registers:**  `rip` was `0x7ff7edf31479` and is now `0x7ff7edf31480`. The instruction is 7 bytes long (`0f 98 05 b2 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff7edf37032` were `01` and are now `00`. The lowest byte stands first.

#### Step 81 of 127, line 74: `seto [Flags+3]`

*store the overflow flag*

```text
(gdb) x/i $rip
=> 0x7ff7edf31480 <main.main_Add+26>:    seto   BYTE PTR [rip+0x5bac]        # 0x7ff7edf37033 <Flags+3>
(gdb) x/1xb 0x7ff7edf37033
0x7ff7edf37033 <Flags+3>:    0x01
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf31487     <main.main_Add+33>
  rbx 0x7ff7edf33006     140702825787398        r9  0x2042             8258                   eflags 0x257              [ CF PF AF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xc8               200                    es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000001
0x5ffe60:    0x0000000000000001    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf37033
0x7ff7edf37033 <Flags+3>:    0x00
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7edf37033`. It asks the flags: is it true that the result did not fit with a sign? That is so when OF is 1. The answer is no, so the memory at `[Flags+3]` becomes 0.
- **Registers:**  `rip` was `0x7ff7edf31480` and is now `0x7ff7edf31487`. The instruction is 7 bytes long (`0f 90 05 ac 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff7edf37033` were `01` and are now `00`. The lowest byte stands first.

#### Step 82 of 127, line 75: `movzx r13d, al`

*keep the sum*

```text
(gdb) x/i $rip
=> 0x7ff7edf31487 <main.main_Add+33>:    movzx  r13d,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf3148b     <main.main_Show>
  rbx 0x7ff7edf33006     140702825787398        r9  0x2042             8258                   eflags 0x257              [ CF PF AF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                   * r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000001
0x5ffe60:    0x0000000000000001    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** It takes the small number `0` from `al` (1 byte) and puts it into the larger `r13d` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `r13` was `0xc8` and is now `0x0`. `rip` was `0x7ff7edf31487` and is now `0x7ff7edf3148b`. The instruction is 4 bytes long (`44 0f b6 e8`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 83 of 127, line 77: `lea rcx, [Text_Sum]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7edf3148b <main.main_Show>:    lea    rcx,[rip+0x1b78]        # 0x7ff7edf3300a <Text_Sum>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf31492     <main.main_Show+7>
  rbx 0x7ff7edf33006     140702825787398        r9  0x2042             8258                   eflags 0x257              [ CF PF AF ZF IF ]
* rcx 0x7ff7edf3300a     140702825787402        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000001
0x5ffe60:    0x0000000000000001    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7edf3300a` goes into `rcx`. This is the address of `Text_Sum`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff7edf3300a`. `rip` was `0x7ff7edf3148b` and is now `0x7ff7edf31492`. The instruction is 7 bytes long (`48 8d 0d 78 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 84 of 127, line 78: `movzx edx, byte [rbx]`

*load the first number*

```text
(gdb) x/i $rip
=> 0x7ff7edf31492 <main.main_Show+7>:    movzx  edx,BYTE PTR [rbx]
(gdb) x/1xb 0x7ff7edf33006
0x7ff7edf33006 <__data_start__+6>:    0xfb
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf31495     <main.main_Show+10>
  rbx 0x7ff7edf33006     140702825787398        r9  0x2042             8258                   eflags 0x257              [ CF PF AF ZF IF ]
  rcx 0x7ff7edf3300a     140702825787402        r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0xfb               251                    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000001
0x5ffe60:    0x0000000000000001    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf33006
0x7ff7edf33006 <__data_start__+6>:    0xfb
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7edf33006`. That is the address: `0x7ff7edf33006`. That is the place that we call `Pairs+6`. It takes the small number `0xfb` (with a sign that is -5) from the memory at `[rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 251 (in hex `0xfb`).
- **Registers:**  `rdx` was `0x10000` and is now `0xfb`. `rip` was `0x7ff7edf31492` and is now `0x7ff7edf31495`. The instruction is 3 bytes long (`0f b6 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7edf33006` (`Pairs+6`): `fb`. The lowest byte stands first. Reading does not change them.

#### Step 85 of 127, line 79: `movzx r8d, byte [rbx+1]`

*load the second number*

```text
(gdb) x/i $rip
=> 0x7ff7edf31495 <main.main_Show+10>:    movzx  r8d,BYTE PTR [rbx+0x1]
(gdb) x/1xb 0x7ff7edf33007
0x7ff7edf33007 <__data_start__+7>:    0x05
(gdb) stepi
(gdb) info registers
  rax 0x0                0                    * r8  0x5                5                    * rip    0x7ff7edf3149a     <main.main_Show+15>
  rbx 0x7ff7edf33006     140702825787398        r9  0x2042             8258                   eflags 0x257              [ CF PF AF ZF IF ]
  rcx 0x7ff7edf3300a     140702825787402        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0xfb               251                    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000001
0x5ffe60:    0x0000000000000001    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf33007
0x7ff7edf33007 <__data_start__+7>:    0x05
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7edf33006`. It calculates `rbx+0x1` and gets `0x7ff7edf33007`. That is the place that we call `Pairs+7`. It takes the small number `5` from the memory at `[rbx+1]` (1 byte) and puts it into the larger `r8d` (4 bytes). The new upper bits are filled with 0. The result is `5`.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x5`. `rip` was `0x7ff7edf31495` and is now `0x7ff7edf3149a`. The instruction is 5 bytes long (`44 0f b6 43 01`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7edf33007` (`Pairs+7`): `05`. The lowest byte stands first. Reading does not change them.

#### Step 86 of 127, line 80: `mov r9d, r13d`

*load the sum*

```text
(gdb) x/i $rip
=> 0x7ff7edf3149a <main.main_Show+15>:    mov    r9d,r13d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x5                5                    * rip    0x7ff7edf3149d     <main.main_Show+18>
  rbx 0x7ff7edf33006     140702825787398      * r9  0x0                0                      eflags 0x257              [ CF PF AF ZF IF ]
  rcx 0x7ff7edf3300a     140702825787402        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0xfb               251                    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000001
0x5ffe60:    0x0000000000000001    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `r9d`. The number is `0`. Before, `r9d` held 8258 (in hex `0x2042`). That old number is gone now. `r13d` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x2042` and is now `0x0`. `rip` was `0x7ff7edf3149a` and is now `0x7ff7edf3149d`. The instruction is 3 bytes long (`45 89 e9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 87 of 127, line 81: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7edf3149d <main.main_Show+18>:    call   0x7ff7edf32640 <printf>
(gdb) nexti
(gdb) info registers
* rax 0xf                15                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf314a2     <main.main_Show+23>
  rbx 0x7ff7edf33006     140702825787398      * r9  0x5ff840           6289472              * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x00000000000000fb
0x5ffe60:    0x0000000000000005    0x0000000000000000
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 15 (in hex `0xf`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xf`. `rcx` was `0x7ff7edf3300a` and is now `0x5ffda0`. `rdx` was `0xfb` and is now `0x10000`. `r8` was `0x5` and is now `0x7ffffffffffffffc`. `r9` was `0x0` and is now `0x5ff840`. `rip` was `0x7ff7edf3149d` and is now `0x7ff7edf314a2`. The instruction is 5 bytes long (`e8 9e 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 88 of 127, line 82: `lea rcx, [Text_Flags]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7edf314a2 <main.main_Show+23>:    lea    rcx,[rip+0x1b71]        # 0x7ff7edf3301a <Text_Flags>
(gdb) stepi
(gdb) info registers
  rax 0xf                15                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf314a9     <main.main_Show+30>
  rbx 0x7ff7edf33006     140702825787398        r9  0x5ff840           6289472                eflags 0x206              [ PF IF ]
* rcx 0x7ff7edf3301a     140702825787418        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x00000000000000fb
0x5ffe60:    0x0000000000000005    0x0000000000000000
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7edf3301a` goes into `rcx`. This is the address of `Text_Flags`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff7edf3301a`. `rip` was `0x7ff7edf314a2` and is now `0x7ff7edf314a9`. The instruction is 7 bytes long (`48 8d 0d 71 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 89 of 127, line 83: `movzx edx, byte [Flags]`

*load the carry flag*

```text
(gdb) x/i $rip
=> 0x7ff7edf314a9 <main.main_Show+30>:    movzx  edx,BYTE PTR [rip+0x5b80]        # 0x7ff7edf37030 <Flags>
(gdb) x/1xb 0x7ff7edf37030
0x7ff7edf37030 <Flags>:    0x01
(gdb) stepi
(gdb) info registers
  rax 0xf                15                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf314b0     <main.main_Show+37>
  rbx 0x7ff7edf33006     140702825787398        r9  0x5ff840           6289472                eflags 0x206              [ PF IF ]
  rcx 0x7ff7edf3301a     140702825787418        r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x1                1                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x00000000000000fb
0x5ffe60:    0x0000000000000005    0x0000000000000000
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf37030
0x7ff7edf37030 <Flags>:    0x01
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7edf37030`. It takes the small number `1` from the memory at `[Flags]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `rdx` was `0x10000` and is now `0x1`. `rip` was `0x7ff7edf314a9` and is now `0x7ff7edf314b0`. The instruction is 7 bytes long (`0f b6 15 80 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7edf37030`: `01`. The lowest byte stands first. Reading does not change them.

#### Step 90 of 127, line 84: `movzx r8d, byte [Flags+1]`

*load the zero flag*

```text
(gdb) x/i $rip
=> 0x7ff7edf314b0 <main.main_Show+37>:    movzx  r8d,BYTE PTR [rip+0x5b79]        # 0x7ff7edf37031 <Flags+1>
(gdb) x/1xb 0x7ff7edf37031
0x7ff7edf37031 <Flags+1>:    0x01
(gdb) stepi
(gdb) info registers
  rax 0xf                15                   * r8  0x1                1                    * rip    0x7ff7edf314b8     <main.main_Show+45>
  rbx 0x7ff7edf33006     140702825787398        r9  0x5ff840           6289472                eflags 0x206              [ PF IF ]
  rcx 0x7ff7edf3301a     140702825787418        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x00000000000000fb
0x5ffe60:    0x0000000000000005    0x0000000000000000
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf37031
0x7ff7edf37031 <Flags+1>:    0x01
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7edf37031`. It takes the small number `1` from the memory at `[Flags+1]` (1 byte) and puts it into the larger `r8d` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x1`. `rip` was `0x7ff7edf314b0` and is now `0x7ff7edf314b8`. The instruction is 8 bytes long (`44 0f b6 05 79 5b 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7edf37031`: `01`. The lowest byte stands first. Reading does not change them.

#### Step 91 of 127, line 85: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7edf314b8 <main.main_Show+45>:    call   0x7ff7edf32640 <printf>
(gdb) nexti
(gdb) info registers
* rax 0xd                13                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf314bd     <main.main_Show+50>
  rbx 0x7ff7edf33006     140702825787398        r9  0x5ff840           6289472                eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000001
0x5ffe60:    0x0000000000000001    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 13 (in hex `0xd`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xf` and is now `0xd`. `rcx` was `0x7ff7edf3301a` and is now `0x5ffda0`. `rdx` was `0x1` and is now `0x10000`. `r8` was `0x1` and is now `0x7ffffffffffffffc`. `rip` was `0x7ff7edf314b8` and is now `0x7ff7edf314bd`. The instruction is 5 bytes long (`e8 83 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 92 of 127, line 86: `lea rcx, [Text_More]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7edf314bd <main.main_Show+50>:    lea    rcx,[rip+0x1b66]        # 0x7ff7edf3302a <Text_More>
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf314c4     <main.main_Show+57>
  rbx 0x7ff7edf33006     140702825787398        r9  0x5ff840           6289472                eflags 0x206              [ PF IF ]
* rcx 0x7ff7edf3302a     140702825787434        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000001
0x5ffe60:    0x0000000000000001    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7edf3302a` goes into `rcx`. This is the address of `Text_More`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff7edf3302a`. `rip` was `0x7ff7edf314bd` and is now `0x7ff7edf314c4`. The instruction is 7 bytes long (`48 8d 0d 66 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 93 of 127, line 87: `movzx edx, byte [Flags+2]`

*load the sign flag*

```text
(gdb) x/i $rip
=> 0x7ff7edf314c4 <main.main_Show+57>:    movzx  edx,BYTE PTR [rip+0x5b67]        # 0x7ff7edf37032 <Flags+2>
(gdb) x/1xb 0x7ff7edf37032
0x7ff7edf37032 <Flags+2>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf314cb     <main.main_Show+64>
  rbx 0x7ff7edf33006     140702825787398        r9  0x5ff840           6289472                eflags 0x206              [ PF IF ]
  rcx 0x7ff7edf3302a     140702825787434        r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x0                0                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000001
0x5ffe60:    0x0000000000000001    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf37032
0x7ff7edf37032 <Flags+2>:    0x00
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7edf37032`. It takes the small number `0` from the memory at `[Flags+2]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rdx` was `0x10000` and is now `0x0`. `rip` was `0x7ff7edf314c4` and is now `0x7ff7edf314cb`. The instruction is 7 bytes long (`0f b6 15 67 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7edf37032`: `00`. The lowest byte stands first. Reading does not change them.

#### Step 94 of 127, line 88: `movzx r8d, byte [Flags+3]`

*load the overflow flag*

```text
(gdb) x/i $rip
=> 0x7ff7edf314cb <main.main_Show+64>:    movzx  r8d,BYTE PTR [rip+0x5b60]        # 0x7ff7edf37033 <Flags+3>
(gdb) x/1xb 0x7ff7edf37033
0x7ff7edf37033 <Flags+3>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0xd                13                   * r8  0x0                0                    * rip    0x7ff7edf314d3     <main.main_Show+72>
  rbx 0x7ff7edf33006     140702825787398        r9  0x5ff840           6289472                eflags 0x206              [ PF IF ]
  rcx 0x7ff7edf3302a     140702825787434        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000001
0x5ffe60:    0x0000000000000001    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf37033
0x7ff7edf37033 <Flags+3>:    0x00
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7edf37033`. It takes the small number `0` from the memory at `[Flags+3]` (1 byte) and puts it into the larger `r8d` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x0`. `rip` was `0x7ff7edf314cb` and is now `0x7ff7edf314d3`. The instruction is 8 bytes long (`44 0f b6 05 60 5b 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7edf37033`: `00`. The lowest byte stands first. Reading does not change them.

#### Step 95 of 127, line 89: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7edf314d3 <main.main_Show+72>:    call   0x7ff7edf32640 <printf>
(gdb) nexti
(gdb) info registers
  rax 0xd                13                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf314d8     <main.main_Show+77>
  rbx 0x7ff7edf33006     140702825787398      * r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 13 (in hex `0xd`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff7edf3302a` and is now `0x5ffda0`. `rdx` was `0x0` and is now `0x10000`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r9` was `0x5ff840` and is now `0x2042`. `rip` was `0x7ff7edf314d3` and is now `0x7ff7edf314d8`. The instruction is 5 bytes long (`e8 68 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 96 of 127, line 90: `add rbx, 2`

*go to the next pair*

```text
(gdb) x/i $rip
=> 0x7ff7edf314d8 <main.main_Show+77>:    add    rbx,0x2
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf314dc     <main.main_Show+81>
* rbx 0x7ff7edf33008     140702825787400        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** `rbx` held `0x7ff7edf33006`. The processor calculates 0x7ff7edf33006 + 2 = 0x7ff7edf33008 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff7edf33006` and is now `0x7ff7edf33008`. `rip` was `0x7ff7edf314d8` and is now `0x7ff7edf314dc`. The instruction is 4 bytes long (`48 83 c3 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 97 of 127, line 91: `dec r12d`

*count down*

```text
(gdb) x/i $rip
=> 0x7ff7edf314dc <main.main_Show+81>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf314df     <main.main_Show+84>
  rbx 0x7ff7edf33008     140702825787400        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** `r12d` held `2`. `dec` subtracts 1, and now it holds `1`.
- **Registers:**  `r12` was `0x2` and is now `0x1`. `rip` was `0x7ff7edf314dc` and is now `0x7ff7edf314df`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 98 of 127, line 92: `jnz .main_Add`

*repeat for all pairs*

```text
(gdb) x/i $rip
=> 0x7ff7edf314df <main.main_Show+84>:    jne    0x7ff7edf31466 <main.main_Add>
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf31466     <main.main_Add>
  rbx 0x7ff7edf33008     140702825787400        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Add`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7edf314df` and is now `0x7ff7edf31466`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 99 of 127, line 69: `mov al, [rbx]`

*load the first number*

```text
(gdb) x/i $rip
=> 0x7ff7edf31466 <main.main_Add>:    mov    al,BYTE PTR [rbx]
(gdb) x/1xb 0x7ff7edf33008
0x7ff7edf33008 <__data_start__+8>:    0x80
(gdb) stepi
(gdb) info registers
* rax 0x80               128                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf31468     <main.main_Add+2>
  rbx 0x7ff7edf33008     140702825787400        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf33008
0x7ff7edf33008 <__data_start__+8>:    0x80
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7edf33008`. That is the address: `0x7ff7edf33008`. That is the place that we call `Pairs+8`. It copies 1 byte from the memory at `[rbx]` into `al`. The number is `0x80` (with a sign that is -128). Before, `al` held 13 (in hex `0xd`). That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies. `al` is only 1 byte of `rax`. The other bytes of `rax` stay as they were.
- **Registers:**  `rax` was `0xd` and is now `0x80`. `rip` was `0x7ff7edf31466` and is now `0x7ff7edf31468`. The instruction is 2 bytes long (`8a 03`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7edf33008` (`Pairs+8`): `80`. The lowest byte stands first. Reading does not change them.

#### Step 100 of 127, line 70: `add al, [rbx+1]`

*add the second one*

```text
(gdb) x/i $rip
=> 0x7ff7edf31468 <main.main_Add+2>:    add    al,BYTE PTR [rbx+0x1]
(gdb) x/1xb 0x7ff7edf33009
0x7ff7edf33009 <__data_start__+9>:    0x80
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf3146b     <main.main_Add+5>
  rbx 0x7ff7edf33008     140702825787400        r9  0x2042             8258                 * eflags 0xa47              [ CF PF ZF IF OF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf33009
0x7ff7edf33009 <__data_start__+9>:    0x80
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7edf33008`. It calculates `rbx+0x1` and gets `0x7ff7edf33009`. That is the place that we call `Pairs+9`. `al` held `0x80` (with a sign that is -128). The memory at `[rbx+1]` holds `0x80` (with a sign that is -128). The processor calculates -128 + -128 = 0 and puts the result into `al`.
- **Registers:**  `rax` was `0x80` and is now `0x0`. `rip` was `0x7ff7edf31468` and is now `0x7ff7edf3146b`. The instruction is 3 bytes long (`02 43 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 1, because with a sign the result did not fit. It was 0 before. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` **`OF=1`**
- **Memory:** The step reads the bytes at `0x7ff7edf33009` (`Pairs+9`): `80`. The lowest byte stands first. Reading does not change them.

#### Step 101 of 127, line 71: `setc [Flags]`

*store the carry flag*

```text
(gdb) x/i $rip
=> 0x7ff7edf3146b <main.main_Add+5>:    setb   BYTE PTR [rip+0x5bbe]        # 0x7ff7edf37030 <Flags>
(gdb) x/1xb 0x7ff7edf37030
0x7ff7edf37030 <Flags>:    0x01
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf31472     <main.main_Add+12>
  rbx 0x7ff7edf33008     140702825787400        r9  0x2042             8258                   eflags 0xa47              [ CF PF ZF IF OF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf37030
0x7ff7edf37030 <Flags>:    0x01
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7edf37030`. It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. The answer is yes, so the memory at `[Flags]` becomes 1.
- **Registers:**  `rip` was `0x7ff7edf3146b` and is now `0x7ff7edf31472`. The instruction is 7 bytes long (`0f 92 05 be 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=1`
- **Memory:** The step writes to the bytes at `0x7ff7edf37030`: `01`. The same bytes stood there before, so nothing looks different.

#### Step 102 of 127, line 72: `setz [Flags+1]`

*store the zero flag*

```text
(gdb) x/i $rip
=> 0x7ff7edf31472 <main.main_Add+12>:    sete   BYTE PTR [rip+0x5bb8]        # 0x7ff7edf37031 <Flags+1>
(gdb) x/1xb 0x7ff7edf37031
0x7ff7edf37031 <Flags+1>:    0x01
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf31479     <main.main_Add+19>
  rbx 0x7ff7edf33008     140702825787400        r9  0x2042             8258                   eflags 0xa47              [ CF PF ZF IF OF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf37031
0x7ff7edf37031 <Flags+1>:    0x01
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7edf37031`. It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. The answer is yes, so the memory at `[Flags+1]` becomes 1.
- **Registers:**  `rip` was `0x7ff7edf31472` and is now `0x7ff7edf31479`. The instruction is 7 bytes long (`0f 94 05 b8 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=1`
- **Memory:** The step writes to the bytes at `0x7ff7edf37031`: `01`. The same bytes stood there before, so nothing looks different.

#### Step 103 of 127, line 73: `sets [Flags+2]`

*store the sign flag*

```text
(gdb) x/i $rip
=> 0x7ff7edf31479 <main.main_Add+19>:    sets   BYTE PTR [rip+0x5bb2]        # 0x7ff7edf37032 <Flags+2>
(gdb) x/1xb 0x7ff7edf37032
0x7ff7edf37032 <Flags+2>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf31480     <main.main_Add+26>
  rbx 0x7ff7edf33008     140702825787400        r9  0x2042             8258                   eflags 0xa47              [ CF PF ZF IF OF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf37032
0x7ff7edf37032 <Flags+2>:    0x00
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7edf37032`. It asks the flags: is it true that the result was below 0? That is so when SF is 1. The answer is no, so the memory at `[Flags+2]` becomes 0.
- **Registers:**  `rip` was `0x7ff7edf31479` and is now `0x7ff7edf31480`. The instruction is 7 bytes long (`0f 98 05 b2 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=1`
- **Memory:** The step writes to the bytes at `0x7ff7edf37032`: `00`. The same bytes stood there before, so nothing looks different.

#### Step 104 of 127, line 74: `seto [Flags+3]`

*store the overflow flag*

```text
(gdb) x/i $rip
=> 0x7ff7edf31480 <main.main_Add+26>:    seto   BYTE PTR [rip+0x5bac]        # 0x7ff7edf37033 <Flags+3>
(gdb) x/1xb 0x7ff7edf37033
0x7ff7edf37033 <Flags+3>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf31487     <main.main_Add+33>
  rbx 0x7ff7edf33008     140702825787400        r9  0x2042             8258                   eflags 0xa47              [ CF PF ZF IF OF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf37033
0x7ff7edf37033 <Flags+3>:    0x01
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7edf37033`. It asks the flags: is it true that the result did not fit with a sign? That is so when OF is 1. The answer is yes, so the memory at `[Flags+3]` becomes 1.
- **Registers:**  `rip` was `0x7ff7edf31480` and is now `0x7ff7edf31487`. The instruction is 7 bytes long (`0f 90 05 ac 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=1`
- **Memory:** The bytes at `0x7ff7edf37033` were `00` and are now `01`. The lowest byte stands first.

#### Step 105 of 127, line 75: `movzx r13d, al`

*keep the sum*

```text
(gdb) x/i $rip
=> 0x7ff7edf31487 <main.main_Add+33>:    movzx  r13d,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf3148b     <main.main_Show>
  rbx 0x7ff7edf33008     140702825787400        r9  0x2042             8258                   eflags 0xa47              [ CF PF ZF IF OF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** It takes the small number `0` from `al` (1 byte) and puts it into the larger `r13d` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rip` was `0x7ff7edf31487` and is now `0x7ff7edf3148b`. The instruction is 4 bytes long (`44 0f b6 e8`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=1`
- **Memory:** This step does not touch the memory.

#### Step 106 of 127, line 77: `lea rcx, [Text_Sum]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7edf3148b <main.main_Show>:    lea    rcx,[rip+0x1b78]        # 0x7ff7edf3300a <Text_Sum>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf31492     <main.main_Show+7>
  rbx 0x7ff7edf33008     140702825787400        r9  0x2042             8258                   eflags 0xa47              [ CF PF ZF IF OF ]
* rcx 0x7ff7edf3300a     140702825787402        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7edf3300a` goes into `rcx`. This is the address of `Text_Sum`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff7edf3300a`. `rip` was `0x7ff7edf3148b` and is now `0x7ff7edf31492`. The instruction is 7 bytes long (`48 8d 0d 78 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=1`
- **Memory:** This step does not touch the memory.

#### Step 107 of 127, line 78: `movzx edx, byte [rbx]`

*load the first number*

```text
(gdb) x/i $rip
=> 0x7ff7edf31492 <main.main_Show+7>:    movzx  edx,BYTE PTR [rbx]
(gdb) x/1xb 0x7ff7edf33008
0x7ff7edf33008 <__data_start__+8>:    0x80
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf31495     <main.main_Show+10>
  rbx 0x7ff7edf33008     140702825787400        r9  0x2042             8258                   eflags 0xa47              [ CF PF ZF IF OF ]
  rcx 0x7ff7edf3300a     140702825787402        r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x80               128                    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf33008
0x7ff7edf33008 <__data_start__+8>:    0x80
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7edf33008`. That is the address: `0x7ff7edf33008`. That is the place that we call `Pairs+8`. It takes the small number `0x80` (with a sign that is -128) from the memory at `[rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 128 (in hex `0x80`).
- **Registers:**  `rdx` was `0x10000` and is now `0x80`. `rip` was `0x7ff7edf31492` and is now `0x7ff7edf31495`. The instruction is 3 bytes long (`0f b6 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=1`
- **Memory:** The step reads the bytes at `0x7ff7edf33008` (`Pairs+8`): `80`. The lowest byte stands first. Reading does not change them.

#### Step 108 of 127, line 79: `movzx r8d, byte [rbx+1]`

*load the second number*

```text
(gdb) x/i $rip
=> 0x7ff7edf31495 <main.main_Show+10>:    movzx  r8d,BYTE PTR [rbx+0x1]
(gdb) x/1xb 0x7ff7edf33009
0x7ff7edf33009 <__data_start__+9>:    0x80
(gdb) stepi
(gdb) info registers
  rax 0x0                0                    * r8  0x80               128                  * rip    0x7ff7edf3149a     <main.main_Show+15>
  rbx 0x7ff7edf33008     140702825787400        r9  0x2042             8258                   eflags 0xa47              [ CF PF ZF IF OF ]
  rcx 0x7ff7edf3300a     140702825787402        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x80               128                    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf33009
0x7ff7edf33009 <__data_start__+9>:    0x80
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7edf33008`. It calculates `rbx+0x1` and gets `0x7ff7edf33009`. That is the place that we call `Pairs+9`. It takes the small number `0x80` (with a sign that is -128) from the memory at `[rbx+1]` (1 byte) and puts it into the larger `r8d` (4 bytes). The new upper bits are filled with 0. The result is 128 (in hex `0x80`).
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x80`. `rip` was `0x7ff7edf31495` and is now `0x7ff7edf3149a`. The instruction is 5 bytes long (`44 0f b6 43 01`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=1`
- **Memory:** The step reads the bytes at `0x7ff7edf33009` (`Pairs+9`): `80`. The lowest byte stands first. Reading does not change them.

#### Step 109 of 127, line 80: `mov r9d, r13d`

*load the sum*

```text
(gdb) x/i $rip
=> 0x7ff7edf3149a <main.main_Show+15>:    mov    r9d,r13d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x80               128                  * rip    0x7ff7edf3149d     <main.main_Show+18>
  rbx 0x7ff7edf33008     140702825787400      * r9  0x0                0                      eflags 0xa47              [ CF PF ZF IF OF ]
  rcx 0x7ff7edf3300a     140702825787402        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x80               128                    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `r9d`. The number is `0`. Before, `r9d` held 8258 (in hex `0x2042`). That old number is gone now. `r13d` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x2042` and is now `0x0`. `rip` was `0x7ff7edf3149a` and is now `0x7ff7edf3149d`. The instruction is 3 bytes long (`45 89 e9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=1`
- **Memory:** This step does not touch the memory.

#### Step 110 of 127, line 81: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7edf3149d <main.main_Show+18>:    call   0x7ff7edf32640 <printf>
(gdb) nexti
(gdb) info registers
* rax 0xf                15                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf314a2     <main.main_Show+23>
  rbx 0x7ff7edf33008     140702825787400      * r9  0x5ff840           6289472              * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000080
0x5ffe60:    0x0000000000000080    0x0000000000000000
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 15 (in hex `0xf`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xf`. `rcx` was `0x7ff7edf3300a` and is now `0x5ffda0`. `rdx` was `0x80` and is now `0x10000`. `r8` was `0x80` and is now `0x7ffffffffffffffc`. `r9` was `0x0` and is now `0x5ff840`. `rip` was `0x7ff7edf3149d` and is now `0x7ff7edf314a2`. The instruction is 5 bytes long (`e8 9e 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` **`OF=0`**
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 111 of 127, line 82: `lea rcx, [Text_Flags]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7edf314a2 <main.main_Show+23>:    lea    rcx,[rip+0x1b71]        # 0x7ff7edf3301a <Text_Flags>
(gdb) stepi
(gdb) info registers
  rax 0xf                15                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf314a9     <main.main_Show+30>
  rbx 0x7ff7edf33008     140702825787400        r9  0x5ff840           6289472                eflags 0x206              [ PF IF ]
* rcx 0x7ff7edf3301a     140702825787418        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000080
0x5ffe60:    0x0000000000000080    0x0000000000000000
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7edf3301a` goes into `rcx`. This is the address of `Text_Flags`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff7edf3301a`. `rip` was `0x7ff7edf314a2` and is now `0x7ff7edf314a9`. The instruction is 7 bytes long (`48 8d 0d 71 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 112 of 127, line 83: `movzx edx, byte [Flags]`

*load the carry flag*

```text
(gdb) x/i $rip
=> 0x7ff7edf314a9 <main.main_Show+30>:    movzx  edx,BYTE PTR [rip+0x5b80]        # 0x7ff7edf37030 <Flags>
(gdb) x/1xb 0x7ff7edf37030
0x7ff7edf37030 <Flags>:    0x01
(gdb) stepi
(gdb) info registers
  rax 0xf                15                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf314b0     <main.main_Show+37>
  rbx 0x7ff7edf33008     140702825787400        r9  0x5ff840           6289472                eflags 0x206              [ PF IF ]
  rcx 0x7ff7edf3301a     140702825787418        r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x1                1                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000080
0x5ffe60:    0x0000000000000080    0x0000000000000000
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf37030
0x7ff7edf37030 <Flags>:    0x01
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7edf37030`. It takes the small number `1` from the memory at `[Flags]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `rdx` was `0x10000` and is now `0x1`. `rip` was `0x7ff7edf314a9` and is now `0x7ff7edf314b0`. The instruction is 7 bytes long (`0f b6 15 80 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7edf37030`: `01`. The lowest byte stands first. Reading does not change them.

#### Step 113 of 127, line 84: `movzx r8d, byte [Flags+1]`

*load the zero flag*

```text
(gdb) x/i $rip
=> 0x7ff7edf314b0 <main.main_Show+37>:    movzx  r8d,BYTE PTR [rip+0x5b79]        # 0x7ff7edf37031 <Flags+1>
(gdb) x/1xb 0x7ff7edf37031
0x7ff7edf37031 <Flags+1>:    0x01
(gdb) stepi
(gdb) info registers
  rax 0xf                15                   * r8  0x1                1                    * rip    0x7ff7edf314b8     <main.main_Show+45>
  rbx 0x7ff7edf33008     140702825787400        r9  0x5ff840           6289472                eflags 0x206              [ PF IF ]
  rcx 0x7ff7edf3301a     140702825787418        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000080
0x5ffe60:    0x0000000000000080    0x0000000000000000
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf37031
0x7ff7edf37031 <Flags+1>:    0x01
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7edf37031`. It takes the small number `1` from the memory at `[Flags+1]` (1 byte) and puts it into the larger `r8d` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x1`. `rip` was `0x7ff7edf314b0` and is now `0x7ff7edf314b8`. The instruction is 8 bytes long (`44 0f b6 05 79 5b 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7edf37031`: `01`. The lowest byte stands first. Reading does not change them.

#### Step 114 of 127, line 85: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7edf314b8 <main.main_Show+45>:    call   0x7ff7edf32640 <printf>
(gdb) nexti
(gdb) info registers
* rax 0xd                13                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf314bd     <main.main_Show+50>
  rbx 0x7ff7edf33008     140702825787400        r9  0x5ff840           6289472                eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000001
0x5ffe60:    0x0000000000000001    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 13 (in hex `0xd`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xf` and is now `0xd`. `rcx` was `0x7ff7edf3301a` and is now `0x5ffda0`. `rdx` was `0x1` and is now `0x10000`. `r8` was `0x1` and is now `0x7ffffffffffffffc`. `rip` was `0x7ff7edf314b8` and is now `0x7ff7edf314bd`. The instruction is 5 bytes long (`e8 83 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 115 of 127, line 86: `lea rcx, [Text_More]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7edf314bd <main.main_Show+50>:    lea    rcx,[rip+0x1b66]        # 0x7ff7edf3302a <Text_More>
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf314c4     <main.main_Show+57>
  rbx 0x7ff7edf33008     140702825787400        r9  0x5ff840           6289472                eflags 0x206              [ PF IF ]
* rcx 0x7ff7edf3302a     140702825787434        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000001
0x5ffe60:    0x0000000000000001    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7edf3302a` goes into `rcx`. This is the address of `Text_More`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff7edf3302a`. `rip` was `0x7ff7edf314bd` and is now `0x7ff7edf314c4`. The instruction is 7 bytes long (`48 8d 0d 66 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 116 of 127, line 87: `movzx edx, byte [Flags+2]`

*load the sign flag*

```text
(gdb) x/i $rip
=> 0x7ff7edf314c4 <main.main_Show+57>:    movzx  edx,BYTE PTR [rip+0x5b67]        # 0x7ff7edf37032 <Flags+2>
(gdb) x/1xb 0x7ff7edf37032
0x7ff7edf37032 <Flags+2>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf314cb     <main.main_Show+64>
  rbx 0x7ff7edf33008     140702825787400        r9  0x5ff840           6289472                eflags 0x206              [ PF IF ]
  rcx 0x7ff7edf3302a     140702825787434        r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x0                0                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000001
0x5ffe60:    0x0000000000000001    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf37032
0x7ff7edf37032 <Flags+2>:    0x00
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7edf37032`. It takes the small number `0` from the memory at `[Flags+2]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rdx` was `0x10000` and is now `0x0`. `rip` was `0x7ff7edf314c4` and is now `0x7ff7edf314cb`. The instruction is 7 bytes long (`0f b6 15 67 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7edf37032`: `00`. The lowest byte stands first. Reading does not change them.

#### Step 117 of 127, line 88: `movzx r8d, byte [Flags+3]`

*load the overflow flag*

```text
(gdb) x/i $rip
=> 0x7ff7edf314cb <main.main_Show+64>:    movzx  r8d,BYTE PTR [rip+0x5b60]        # 0x7ff7edf37033 <Flags+3>
(gdb) x/1xb 0x7ff7edf37033
0x7ff7edf37033 <Flags+3>:    0x01
(gdb) stepi
(gdb) info registers
  rax 0xd                13                   * r8  0x1                1                    * rip    0x7ff7edf314d3     <main.main_Show+72>
  rbx 0x7ff7edf33008     140702825787400        r9  0x5ff840           6289472                eflags 0x206              [ PF IF ]
  rcx 0x7ff7edf3302a     140702825787434        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000001
0x5ffe60:    0x0000000000000001    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf37033
0x7ff7edf37033 <Flags+3>:    0x01
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7edf37033`. It takes the small number `1` from the memory at `[Flags+3]` (1 byte) and puts it into the larger `r8d` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x1`. `rip` was `0x7ff7edf314cb` and is now `0x7ff7edf314d3`. The instruction is 8 bytes long (`44 0f b6 05 60 5b 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7edf37033`: `01`. The lowest byte stands first. Reading does not change them.

#### Step 118 of 127, line 89: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7edf314d3 <main.main_Show+72>:    call   0x7ff7edf32640 <printf>
(gdb) nexti
(gdb) info registers
  rax 0xd                13                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf314d8     <main.main_Show+77>
  rbx 0x7ff7edf33008     140702825787400      * r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000001    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 13 (in hex `0xd`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff7edf3302a` and is now `0x5ffda0`. `rdx` was `0x0` and is now `0x10000`. `r8` was `0x1` and is now `0x7ffffffffffffffc`. `r9` was `0x5ff840` and is now `0x2042`. `rip` was `0x7ff7edf314d3` and is now `0x7ff7edf314d8`. The instruction is 5 bytes long (`e8 68 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 119 of 127, line 90: `add rbx, 2`

*go to the next pair*

```text
(gdb) x/i $rip
=> 0x7ff7edf314d8 <main.main_Show+77>:    add    rbx,0x2
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf314dc     <main.main_Show+81>
* rbx 0x7ff7edf3300a     140702825787402        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000001    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** `rbx` held `0x7ff7edf33008`. The processor calculates 0x7ff7edf33008 + 2 = 0x7ff7edf3300a and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff7edf33008` and is now `0x7ff7edf3300a`. `rip` was `0x7ff7edf314d8` and is now `0x7ff7edf314dc`. The instruction is 4 bytes long (`48 83 c3 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 120 of 127, line 91: `dec r12d`

*count down*

```text
(gdb) x/i $rip
=> 0x7ff7edf314dc <main.main_Show+81>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf314df     <main.main_Show+84>
  rbx 0x7ff7edf3300a     140702825787402        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000001    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** `r12d` held `1`. `dec` subtracts 1, and now it holds `0`.
- **Registers:**  `r12` was `0x1` and is now `0x0`. `rip` was `0x7ff7edf314dc` and is now `0x7ff7edf314df`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 121 of 127, line 92: `jnz .main_Add`

*repeat for all pairs*

```text
(gdb) x/i $rip
=> 0x7ff7edf314df <main.main_Show+84>:    jne    0x7ff7edf31466 <main.main_Add>
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf314e1     <main.main_Pop_Regi…
  rbx 0x7ff7edf3300a     140702825787402        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000001    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7edf314df` and is now `0x7ff7edf314e1`. The instruction is 2 bytes long (`75 85`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 122 of 127, line 94: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff7edf314e1 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf314e3     <main.main_Pop_Regi…
  rbx 0x7ff7edf3300a     140702825787402        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000001    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 13 (in hex `0xd`).
- **Registers:**  `rax` was `0xd` and is now `0x0`. `rip` was `0x7ff7edf314e1` and is now `0x7ff7edf314e3`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 123 of 127, line 95: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7edf314e3 <main.main_Pop_Registers+2>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf314e7     <main.main_Pop_Regi…
  rbx 0x7ff7edf3300a     140702825787402        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe70           0x5ffe70               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7edf314f0
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 + 32 = 6291056 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe70`. `rip` was `0x7ff7edf314e3` and is now `0x7ff7edf314e7`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 124 of 127, line 96: `pop r13`

*pop r13 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7edf314e7 <main.main_Pop_Registers+6>:    pop    r13
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf314e9     <main.main_Pop_Regi…
  rbx 0x7ff7edf3300a     140702825787402        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                   * r13 0x7fded0           8380112                es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff7edf37050
0x5ffe88:    0x00007ff7edf310c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7edf314f0    0x00000000005ffedc
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r13`: 8380112 (in hex `0x7fded0`). Then `rsp` becomes 8 larger: `0x5ffe70` becomes `0x5ffe78`.
- **Registers:**  `rsp` was `0x5ffe70` and is now `0x5ffe78`. `r13` was `0x0` and is now `0x7fded0`. `rip` was `0x7ff7edf314e7` and is now `0x7ff7edf314e9`. The instruction is 2 bytes long (`41 5d`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe70`. There stood `d0 de 7f 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 125 of 127, line 97: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7edf314e9 <main.main_Pop_Registers+8>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf314eb     <main.main_Pop_Regi…
  rbx 0x7ff7edf3300a     140702825787402        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7fded0           8380112                es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7edf314f0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe78` becomes `0x5ffe80`.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe80`. `r12` was `0x0` and is now `0x1`. `rip` was `0x7ff7edf314e9` and is now `0x7ff7edf314eb`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe78`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 126 of 127, line 98: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7edf314eb <main.main_Pop_Registers+10>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf314ec     <main.main_Pop_Regi…
* rbx 0x7ff7edf37050     140702825803856        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7fded0           8380112                es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7edf310c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7edf314f0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff7edf37050`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0x7ff7edf3300a` and is now `0x7ff7edf37050`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff7edf314eb` and is now `0x7ff7edf314ec`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `50 70 f3 ed f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 127 of 127, line 99: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff7edf314ec <main.main_Pop_Registers+11>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf310c9     <__tmainCRTStartup+…
  rbx 0x7ff7edf37050     140702825803856        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7fded0           8380112                es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7edf314f0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7edf310c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff7edf314ec` and is now `0x7ff7edf310c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 f3 ed f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**This page shows the steps 62 to 127 of the 127 steps of `flags`.** You find all of them in the extra book [17-flags.pdf](../textbook/steps/17-flags.pdf).

---

## More Programs

The extra book [17-flags.pdf](../textbook/steps/17-flags.pdf) shows the steps of the other programs of this chapter, too: `answer` (6), `broken` (5), `defeated` (15), `fixed` (5), `gaps` (5), `order` (5).

[Back to Week 22](WEEK022.md)
