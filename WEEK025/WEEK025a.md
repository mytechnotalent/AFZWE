# Week 25a: Every Line and Every Step in GDB

This is the second notebook of [Week 25](WEEK025.md), *Reading and Writing Memory: Sizes, Alignment and Choosing a Place*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 24a](../WEEK024/WEEK024a.md) has stopped. There you also find the source code of `health`, and the way into `gdb`.

#### Step 1 of 18, line 54: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7260d1450 <main>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff7260d7190     140699472064912        r8  0x7371a0           7565728              * rip    0x7ff7260d1454     <main.main_First>
  rbx 0x7ff7260d7050     140699472064592        r9  0x733698           7550616                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x738e0c06db18     127053924326168        cs     0x33               51
  rdx 0x72ded0           7528144                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7260d7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7260d7050
0x5ffe80:    0x0000000000000001    0x00007ff7260d10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7260d3000
0x7ff7260d3000 <__data_start__>:    0x64    0x00    0x00    0x00    0x68    0x65    0x61    0x6c
0x7ff7260d3008 <Text+4>:    0x74    0x68    0x20    0x25    0x64    0x20    0x20    0x68
0x7ff7260d3010 <Text+12>:    0x69    0x74    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 40 = 6291040 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe60`. `rip` was `0x7ff7260d1450` and is now `0x7ff7260d1454`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 18, line 56: `mov eax, [Health]`

*load the health*

```text
(gdb) x/i $rip
=> 0x7ff7260d1454 <main.main_First>:    mov    eax,DWORD PTR [rip+0x1ba6]        # 0x7ff7260d3000 <__data_start__>
(gdb) x/4xb 0x7ff7260d3000
0x7ff7260d3000 <__data_start__>:    0x64    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x64               100                    r8  0x7371a0           7565728              * rip    0x7ff7260d145a     <main.main_First+6>
  rbx 0x7ff7260d7050     140699472064592        r9  0x733698           7550616                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x738e0c06db18     127053924326168        cs     0x33               51
  rdx 0x72ded0           7528144                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7260d7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7260d7050
0x5ffe80:    0x0000000000000001    0x00007ff7260d10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x7ff7260d3000
0x7ff7260d3000 <__data_start__>:    0x64    0x00    0x00    0x00
(gdb) x/24xb 0x7ff7260d3000
0x7ff7260d3000 <__data_start__>:    0x64    0x00    0x00    0x00    0x68    0x65    0x61    0x6c
0x7ff7260d3008 <Text+4>:    0x74    0x68    0x20    0x25    0x64    0x20    0x20    0x68
0x7ff7260d3010 <Text+12>:    0x69    0x74    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7260d3000`. That is the place that we call `Health`. It copies 4 bytes from the memory at `[Health]` into `eax`. The number is 100 (in hex `0x64`). Before, `eax` held `0x260d7190`. That old number is gone now. The memory at `[Health]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff7260d7190` and is now `0x64`. `rip` was `0x7ff7260d1454` and is now `0x7ff7260d145a`. The instruction is 6 bytes long (`8b 05 a6 1b 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7260d3000` (`Health`): `64 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 100 (in hex `0x64`).

#### Step 3 of 18, line 57: `sub eax, DAMAGE`

*subtract the damage*

```text
(gdb) x/i $rip
=> 0x7ff7260d145a <main.main_First+6>:    sub    eax,0x23
(gdb) stepi
(gdb) info registers
* rax 0x41               65                     r8  0x7371a0           7565728              * rip    0x7ff7260d145d     <main.main_First+9>
  rbx 0x7ff7260d7050     140699472064592        r9  0x733698           7550616                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x738e0c06db18     127053924326168        cs     0x33               51
  rdx 0x72ded0           7528144                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7260d7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7260d7050
0x5ffe80:    0x0000000000000001    0x00007ff7260d10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7260d3000
0x7ff7260d3000 <__data_start__>:    0x64    0x00    0x00    0x00    0x68    0x65    0x61    0x6c
0x7ff7260d3008 <Text+4>:    0x74    0x68    0x20    0x25    0x64    0x20    0x20    0x68
0x7ff7260d3010 <Text+12>:    0x69    0x74    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `eax` held 100 (in hex `0x64`). The processor calculates 100 − 35 = 65 and puts the result into `eax`.
- **Registers:**  `rax` was `0x64` and is now `0x41`. `rip` was `0x7ff7260d145a` and is now `0x7ff7260d145d`. The instruction is 3 bytes long (`83 e8 23`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 18, line 58: `mov [Health], eax`

*store the new health*

```text
(gdb) x/i $rip
=> 0x7ff7260d145d <main.main_First+9>:    mov    DWORD PTR [rip+0x1b9d],eax        # 0x7ff7260d3000 <__data_start__>
(gdb) x/4xb 0x7ff7260d3000
0x7ff7260d3000 <__data_start__>:    0x64    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x41               65                     r8  0x7371a0           7565728              * rip    0x7ff7260d1463     <main.main_First+15>
  rbx 0x7ff7260d7050     140699472064592        r9  0x733698           7550616                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x738e0c06db18     127053924326168        cs     0x33               51
  rdx 0x72ded0           7528144                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7260d7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7260d7050
0x5ffe80:    0x0000000000000001    0x00007ff7260d10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x7ff7260d3000
0x7ff7260d3000 <__data_start__>:    0x41    0x00    0x00    0x00
(gdb) x/24xb 0x7ff7260d3000
0x7ff7260d3000 <__data_start__>:    0x41    0x00    0x00    0x00    0x68    0x65    0x61    0x6c
0x7ff7260d3008 <Text+4>:    0x74    0x68    0x20    0x25    0x64    0x20    0x20    0x68
0x7ff7260d3010 <Text+12>:    0x69    0x74    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7260d3000`. That is the place that we call `Health`. It copies 4 bytes from `eax` into the memory at `[Health]`. The number is 65 (in hex `0x41`). Before, the memory at `[Health]` held 100 (in hex `0x64`). That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff7260d145d` and is now `0x7ff7260d1463`. The instruction is 6 bytes long (`89 05 9d 1b 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff7260d3000` (`Health`) were `64 00 00 00` and are now `41 00 00 00`. The lowest byte stands first. As a number that is 65 (in hex `0x41`).

#### Step 5 of 18, line 59: `add dword [Hits], 1`

*count the hit*

```text
(gdb) x/i $rip
=> 0x7ff7260d1463 <main.main_First+15>:    add    DWORD PTR [rip+0x5bc6],0x1        # 0x7ff7260d7030 <Hits>
(gdb) x/4xb 0x7ff7260d7030
0x7ff7260d7030 <Hits>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x41               65                     r8  0x7371a0           7565728              * rip    0x7ff7260d146a     <main.main_First+22>
  rbx 0x7ff7260d7050     140699472064592        r9  0x733698           7550616              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x738e0c06db18     127053924326168        cs     0x33               51
  rdx 0x72ded0           7528144                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7260d7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7260d7050
0x5ffe80:    0x0000000000000001    0x00007ff7260d10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x7ff7260d7030
0x7ff7260d7030 <Hits>:    0x01    0x00    0x00    0x00
(gdb) x/24xb 0x7ff7260d3000
0x7ff7260d3000 <__data_start__>:    0x41    0x00    0x00    0x00    0x68    0x65    0x61    0x6c
0x7ff7260d3008 <Text+4>:    0x74    0x68    0x20    0x25    0x64    0x20    0x20    0x68
0x7ff7260d3010 <Text+12>:    0x69    0x74    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7260d7030`. The memory at `[Hits]` held `0`. The processor calculates 0 + 1 = 1 and puts the result into the memory at `[Hits]`.
- **Registers:**  `rip` was `0x7ff7260d1463` and is now `0x7ff7260d146a`. The instruction is 7 bytes long (`83 05 c6 5b 00 00 01`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff7260d7030` were `00 00 00 00` and are now `01 00 00 00`. The lowest byte stands first. As a number that is `1`.

#### Step 6 of 18, line 60: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7260d146a <main.main_First+22>:    lea    rcx,[rip+0x1b93]        # 0x7ff7260d3004 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x41               65                     r8  0x7371a0           7565728              * rip    0x7ff7260d1471     <main.main_First+29>
  rbx 0x7ff7260d7050     140699472064592        r9  0x733698           7550616                eflags 0x202              [ IF ]
* rcx 0x7ff7260d3004     140699472048132        r10 0x738e0c06db18     127053924326168        cs     0x33               51
  rdx 0x72ded0           7528144                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7260d7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7260d7050
0x5ffe80:    0x0000000000000001    0x00007ff7260d10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7260d3000
0x7ff7260d3000 <__data_start__>:    0x41    0x00    0x00    0x00    0x68    0x65    0x61    0x6c
0x7ff7260d3008 <Text+4>:    0x74    0x68    0x20    0x25    0x64    0x20    0x20    0x68
0x7ff7260d3010 <Text+12>:    0x69    0x74    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7260d3004` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff7260d3004`. `rip` was `0x7ff7260d146a` and is now `0x7ff7260d1471`. The instruction is 7 bytes long (`48 8d 0d 93 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 18, line 61: `mov edx, [Health]`

*load the health*

```text
(gdb) x/i $rip
=> 0x7ff7260d1471 <main.main_First+29>:    mov    edx,DWORD PTR [rip+0x1b89]        # 0x7ff7260d3000 <__data_start__>
(gdb) x/4xb 0x7ff7260d3000
0x7ff7260d3000 <__data_start__>:    0x41    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x41               65                     r8  0x7371a0           7565728              * rip    0x7ff7260d1477     <main.main_First+35>
  rbx 0x7ff7260d7050     140699472064592        r9  0x733698           7550616                eflags 0x202              [ IF ]
  rcx 0x7ff7260d3004     140699472048132        r10 0x738e0c06db18     127053924326168        cs     0x33               51
* rdx 0x41               65                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7260d7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7260d7050
0x5ffe80:    0x0000000000000001    0x00007ff7260d10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x7ff7260d3000
0x7ff7260d3000 <__data_start__>:    0x41    0x00    0x00    0x00
(gdb) x/24xb 0x7ff7260d3000
0x7ff7260d3000 <__data_start__>:    0x41    0x00    0x00    0x00    0x68    0x65    0x61    0x6c
0x7ff7260d3008 <Text+4>:    0x74    0x68    0x20    0x25    0x64    0x20    0x20    0x68
0x7ff7260d3010 <Text+12>:    0x69    0x74    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7260d3000`. That is the place that we call `Health`. It copies 4 bytes from the memory at `[Health]` into `edx`. The number is 65 (in hex `0x41`). Before, `edx` held `0x72ded0`. That old number is gone now. The memory at `[Health]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x72ded0` and is now `0x41`. `rip` was `0x7ff7260d1471` and is now `0x7ff7260d1477`. The instruction is 6 bytes long (`8b 15 89 1b 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7260d3000` (`Health`): `41 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 65 (in hex `0x41`).

#### Step 8 of 18, line 62: `mov r8d, [Hits]`

*load the hits*

```text
(gdb) x/i $rip
=> 0x7ff7260d1477 <main.main_First+35>:    mov    r8d,DWORD PTR [rip+0x5bb2]        # 0x7ff7260d7030 <Hits>
(gdb) x/4xb 0x7ff7260d7030
0x7ff7260d7030 <Hits>:    0x01    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x41               65                   * r8  0x1                1                    * rip    0x7ff7260d147e     <main.main_First+42>
  rbx 0x7ff7260d7050     140699472064592        r9  0x733698           7550616                eflags 0x202              [ IF ]
  rcx 0x7ff7260d3004     140699472048132        r10 0x738e0c06db18     127053924326168        cs     0x33               51
  rdx 0x41               65                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7260d7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7260d7050
0x5ffe80:    0x0000000000000001    0x00007ff7260d10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x7ff7260d7030
0x7ff7260d7030 <Hits>:    0x01    0x00    0x00    0x00
(gdb) x/24xb 0x7ff7260d3000
0x7ff7260d3000 <__data_start__>:    0x41    0x00    0x00    0x00    0x68    0x65    0x61    0x6c
0x7ff7260d3008 <Text+4>:    0x74    0x68    0x20    0x25    0x64    0x20    0x20    0x68
0x7ff7260d3010 <Text+12>:    0x69    0x74    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7260d7030`. It copies 4 bytes from the memory at `[Hits]` into `r8d`. The number is `1`. Before, `r8d` held `0x7371a0`. That old number is gone now. The memory at `[Hits]` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7371a0` and is now `0x1`. `rip` was `0x7ff7260d1477` and is now `0x7ff7260d147e`. The instruction is 7 bytes long (`44 8b 05 b2 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7260d7030`: `01 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `1`.

#### Step 9 of 18, line 63: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7260d147e <main.main_First+42>:    call   0x7ff7260d2600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x12               18                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7260d1483     <main.main_Second>
  rbx 0x7ff7260d7050     140699472064592      * r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7260d7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000041
0x5ffe70:    0x0000000000000001    0x0000000000733698
0x5ffe80:    0x0000000000000001    0x00007ff7260d10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7260d3000
0x7ff7260d3000 <__data_start__>:    0x41    0x00    0x00    0x00    0x68    0x65    0x61    0x6c
0x7ff7260d3008 <Text+4>:    0x74    0x68    0x20    0x25    0x64    0x20    0x20    0x68
0x7ff7260d3010 <Text+12>:    0x69    0x74    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 18 (in hex `0x12`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x41` and is now `0x12`. `rcx` was `0x7ff7260d3004` and is now `0x5ffdb0`. `rdx` was `0x41` and is now `0x10000`. `r8` was `0x1` and is now `0x7ffffffffffffffc`. `r9` was `0x733698` and is now `0x2042`. `r10` was `0x738e0c06db18` and is now `0x5ffa7f`. `r11` was `0x5ffe88` and is now `0x5ffcb0`. `rip` was `0x7ff7260d147e` and is now `0x7ff7260d1483`. The instruction is 5 bytes long (`e8 7d 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 10 of 18, line 65: `sub dword [Health], DAMAGE`

*subtract in memory*

```text
(gdb) x/i $rip
=> 0x7ff7260d1483 <main.main_Second>:    sub    DWORD PTR [rip+0x1b76],0x23        # 0x7ff7260d3000 <__data_start__>
(gdb) x/4xb 0x7ff7260d3000
0x7ff7260d3000 <__data_start__>:    0x41    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x12               18                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7260d148a     <main.main_Second+7>
  rbx 0x7ff7260d7050     140699472064592        r9  0x2042             8258                 * eflags 0x216              [ PF AF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7260d7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000041
0x5ffe70:    0x0000000000000001    0x0000000000733698
0x5ffe80:    0x0000000000000001    0x00007ff7260d10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x7ff7260d3000
0x7ff7260d3000 <__data_start__>:    0x1e    0x00    0x00    0x00
(gdb) x/24xb 0x7ff7260d3000
0x7ff7260d3000 <__data_start__>:    0x1e    0x00    0x00    0x00    0x68    0x65    0x61    0x6c
0x7ff7260d3008 <Text+4>:    0x74    0x68    0x20    0x25    0x64    0x20    0x20    0x68
0x7ff7260d3010 <Text+12>:    0x69    0x74    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7260d3000`. That is the place that we call `Health`. The memory at `[Health]` held 65 (in hex `0x41`). The processor calculates 65 − 35 = 30 and puts the result into the memory at `[Health]`.
- **Registers:**  `rip` was `0x7ff7260d1483` and is now `0x7ff7260d148a`. The instruction is 7 bytes long (`83 2d 76 1b 00 00 23`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff7260d3000` (`Health`) were `41 00 00 00` and are now `1e 00 00 00`. The lowest byte stands first. As a number that is 30 (in hex `0x1e`).

#### Step 11 of 18, line 66: `inc dword [Hits]`

*count the hit*

```text
(gdb) x/i $rip
=> 0x7ff7260d148a <main.main_Second+7>:    inc    DWORD PTR [rip+0x5ba0]        # 0x7ff7260d7030 <Hits>
(gdb) x/4xb 0x7ff7260d7030
0x7ff7260d7030 <Hits>:    0x01    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x12               18                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7260d1490     <main.main_Second+1…
  rbx 0x7ff7260d7050     140699472064592        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7260d7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000041
0x5ffe70:    0x0000000000000001    0x0000000000733698
0x5ffe80:    0x0000000000000001    0x00007ff7260d10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x7ff7260d7030
0x7ff7260d7030 <Hits>:    0x02    0x00    0x00    0x00
(gdb) x/24xb 0x7ff7260d3000
0x7ff7260d3000 <__data_start__>:    0x1e    0x00    0x00    0x00    0x68    0x65    0x61    0x6c
0x7ff7260d3008 <Text+4>:    0x74    0x68    0x20    0x25    0x64    0x20    0x20    0x68
0x7ff7260d3010 <Text+12>:    0x69    0x74    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7260d7030`. The memory at `[Hits]` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `rip` was `0x7ff7260d148a` and is now `0x7ff7260d1490`. The instruction is 6 bytes long (`ff 05 a0 5b 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff7260d7030` were `01 00 00 00` and are now `02 00 00 00`. The lowest byte stands first. As a number that is `2`.

#### Step 12 of 18, line 67: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7260d1490 <main.main_Second+13>:    lea    rcx,[rip+0x1b6d]        # 0x7ff7260d3004 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x12               18                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7260d1497     <main.main_Second+2…
  rbx 0x7ff7260d7050     140699472064592        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff7260d3004     140699472048132        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7260d7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000041
0x5ffe70:    0x0000000000000001    0x0000000000733698
0x5ffe80:    0x0000000000000001    0x00007ff7260d10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7260d3000
0x7ff7260d3000 <__data_start__>:    0x1e    0x00    0x00    0x00    0x68    0x65    0x61    0x6c
0x7ff7260d3008 <Text+4>:    0x74    0x68    0x20    0x25    0x64    0x20    0x20    0x68
0x7ff7260d3010 <Text+12>:    0x69    0x74    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7260d3004` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff7260d3004`. `rip` was `0x7ff7260d1490` and is now `0x7ff7260d1497`. The instruction is 7 bytes long (`48 8d 0d 6d 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 18, line 68: `mov edx, [Health]`

*load the health*

```text
(gdb) x/i $rip
=> 0x7ff7260d1497 <main.main_Second+20>:    mov    edx,DWORD PTR [rip+0x1b63]        # 0x7ff7260d3000 <__data_start__>
(gdb) x/4xb 0x7ff7260d3000
0x7ff7260d3000 <__data_start__>:    0x1e    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x12               18                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7260d149d     <main.main_Second+2…
  rbx 0x7ff7260d7050     140699472064592        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7260d3004     140699472048132        r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x1e               30                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7260d7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000041
0x5ffe70:    0x0000000000000001    0x0000000000733698
0x5ffe80:    0x0000000000000001    0x00007ff7260d10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x7ff7260d3000
0x7ff7260d3000 <__data_start__>:    0x1e    0x00    0x00    0x00
(gdb) x/24xb 0x7ff7260d3000
0x7ff7260d3000 <__data_start__>:    0x1e    0x00    0x00    0x00    0x68    0x65    0x61    0x6c
0x7ff7260d3008 <Text+4>:    0x74    0x68    0x20    0x25    0x64    0x20    0x20    0x68
0x7ff7260d3010 <Text+12>:    0x69    0x74    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7260d3000`. That is the place that we call `Health`. It copies 4 bytes from the memory at `[Health]` into `edx`. The number is 30 (in hex `0x1e`). Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. The memory at `[Health]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x1e`. `rip` was `0x7ff7260d1497` and is now `0x7ff7260d149d`. The instruction is 6 bytes long (`8b 15 63 1b 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7260d3000` (`Health`): `1e 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 30 (in hex `0x1e`).

#### Step 14 of 18, line 69: `mov r8d, [Hits]`

*load the hits*

```text
(gdb) x/i $rip
=> 0x7ff7260d149d <main.main_Second+26>:    mov    r8d,DWORD PTR [rip+0x5b8c]        # 0x7ff7260d7030 <Hits>
(gdb) x/4xb 0x7ff7260d7030
0x7ff7260d7030 <Hits>:    0x02    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x12               18                   * r8  0x2                2                    * rip    0x7ff7260d14a4     <main.main_Second+3…
  rbx 0x7ff7260d7050     140699472064592        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7260d3004     140699472048132        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x1e               30                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7260d7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000041
0x5ffe70:    0x0000000000000001    0x0000000000733698
0x5ffe80:    0x0000000000000001    0x00007ff7260d10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x7ff7260d7030
0x7ff7260d7030 <Hits>:    0x02    0x00    0x00    0x00
(gdb) x/24xb 0x7ff7260d3000
0x7ff7260d3000 <__data_start__>:    0x1e    0x00    0x00    0x00    0x68    0x65    0x61    0x6c
0x7ff7260d3008 <Text+4>:    0x74    0x68    0x20    0x25    0x64    0x20    0x20    0x68
0x7ff7260d3010 <Text+12>:    0x69    0x74    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7260d7030`. It copies 4 bytes from the memory at `[Hits]` into `r8d`. The number is `2`. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. The memory at `[Hits]` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x2`. `rip` was `0x7ff7260d149d` and is now `0x7ff7260d14a4`. The instruction is 7 bytes long (`44 8b 05 8c 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7260d7030`: `02 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `2`.

#### Step 15 of 18, line 70: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7260d14a4 <main.main_Second+33>:    call   0x7ff7260d2600 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x12               18                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7260d14a9     <main.main_Pop_Regi…
  rbx 0x7ff7260d7050     140699472064592        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7260d7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000001e
0x5ffe70:    0x0000000000000002    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff7260d10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7260d3000
0x7ff7260d3000 <__data_start__>:    0x1e    0x00    0x00    0x00    0x68    0x65    0x61    0x6c
0x7ff7260d3008 <Text+4>:    0x74    0x68    0x20    0x25    0x64    0x20    0x20    0x68
0x7ff7260d3010 <Text+12>:    0x69    0x74    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 18 (in hex `0x12`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff7260d3004` and is now `0x5ffdb0`. `rdx` was `0x1e` and is now `0x10000`. `r8` was `0x2` and is now `0x7ffffffffffffffc`. `rip` was `0x7ff7260d14a4` and is now `0x7ff7260d14a9`. The instruction is 5 bytes long (`e8 57 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 16 of 18, line 72: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff7260d14a9 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7260d14ab     <main.main_Pop_Regi…
  rbx 0x7ff7260d7050     140699472064592        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7260d7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000001e
0x5ffe70:    0x0000000000000002    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff7260d10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/24xb 0x7ff7260d3000
0x7ff7260d3000 <__data_start__>:    0x1e    0x00    0x00    0x00    0x68    0x65    0x61    0x6c
0x7ff7260d3008 <Text+4>:    0x74    0x68    0x20    0x25    0x64    0x20    0x20    0x68
0x7ff7260d3010 <Text+12>:    0x69    0x74    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 18 (in hex `0x12`).
- **Registers:**  `rax` was `0x12` and is now `0x0`. `rip` was `0x7ff7260d14a9` and is now `0x7ff7260d14ab`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 18, line 73: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7260d14ab <main.main_Pop_Registers+2>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7260d14af     <main.main_Pop_Regi…
  rbx 0x7ff7260d7050     140699472064592        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7260d7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7260d10c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7260d14b0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/24xb 0x7ff7260d3000
0x7ff7260d3000 <__data_start__>:    0x1e    0x00    0x00    0x00    0x68    0x65    0x61    0x6c
0x7ff7260d3008 <Text+4>:    0x74    0x68    0x20    0x25    0x64    0x20    0x20    0x68
0x7ff7260d3010 <Text+12>:    0x69    0x74    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291040 (in hex `0x5ffe60`). The processor calculates 6291040 + 40 = 6291080 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe88`. `rip` was `0x7ff7260d14ab` and is now `0x7ff7260d14af`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 18 of 18, line 74: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff7260d14af <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7260d10c9     <__tmainCRTStartup+…
  rbx 0x7ff7260d7050     140699472064592        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7260d7058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7260d14b0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/24xb 0x7ff7260d3000
0x7ff7260d3000 <__data_start__>:    0x1e    0x00    0x00    0x00    0x68    0x65    0x61    0x6c
0x7ff7260d3008 <Text+4>:    0x74    0x68    0x20    0x25    0x64    0x20    0x20    0x68
0x7ff7260d3010 <Text+12>:    0x69    0x74    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7260d10c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff7260d14af` and is now `0x7ff7260d10c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 0d 26 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## More Programs

The extra book [19-data.pdf](../textbook/steps/19-data.pdf) shows the steps of the other programs of this chapter, too: `broken` (4), `fixed` (5), `gaps` (3), `order` (5), `player` (9), `swap` (6), `trace` (9).

[Back to Week 25](WEEK025.md)
