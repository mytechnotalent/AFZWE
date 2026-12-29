# Week 2: Electricity and Switches: How a Transistor Becomes a One and a Zero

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

- Explain what electricity in a wire is
- Explain how a transistor works, down to the atoms
- Say what a bit is, and what it is not
- Say why a computer uses exactly two states

This week belongs to **Chapter 2: Electricity and switches** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf).

## Review from Week 1

Last week was about *Your Workshop: Installing NASM, GCC and an Editor and Running Your First Program*. You should be able to explain these sentences in your own words:

- The assembler turns your text into machine code
- The linker turns object files into a program that Windows can start
- The editor only changes text, so save before you build
- The terminal works in one folder at a time
- Every change needs all steps again: assemble, link, run

---

Everything in your computer, every game and every photo, is made of tiny switches that are on or off. That sentence is often said, and then the book goes on. We will not go on. We will look at one switch until you know how it works.

---

## Part 1: Electricity

All things are made of atoms. An atom has a heavy middle, the nucleus, and around it very light parts, the electrons. An electron carries a negative charge, and the nucleus a positive one. Different charges pull at each other, and equal charges push each other away.

In a metal such as copper, some electrons don’t belong to one atom. They wander through the whole piece. If you push them from one end, they all begin to drift to the other end. This is called current.

What pushes them? A battery has too many electrons at one end and too few at the other. The electrons at the minus side want to get away from each other. How strongly they push is called voltage, and it is measured in volts.

| **Word**  | **Meaning**                            | **Like water in a pipe** |
| --------- | -------------------------------------- | ------------------------ |
| voltage   | how strongly the electrons are pushed  | the pressure             |
| current   | how many electrons pass each second    | how much water flows     |
| conductor | a material in which electrons can move | an open pipe             |
| insulator | a material in which they can’t         | a closed pipe            |

The water is only a picture that helps at the beginning. The truth is the table’s middle column: charges push charges.

> **Look deeper**
>
> The electrons themselves drift very slowly, often less than a millimeter in a second. But the push travels through the wire at a large part of the speed of light. Think of a full tube of marbles. If you push one in at the front, one falls out at the end at once, although each marble moved only a little.

---

## Part 2: A switch without a finger

A lamp switch has a piece of metal that you move with your finger. A computer needs billions of switches, and each must change billions of times in a second. No moving metal can do that. We need a switch that is worked by electricity itself. It exists, and it is called a transistor.

### Silicon

A processor is made from silicon, which is made from sand. A silicon atom has four outer electrons. In a crystal it shares each of them with a neighbor, so all electrons are busy. Hardly any can move. Pure silicon is a bad conductor.

Now we mix in a few other atoms. This is called doping:

- **Phosphorus** has five outer electrons. Four are busy with the neighbors, and one is left over. It can move. Silicon with phosphorus has free electrons, and it is called **n-type**, because the free charges are negative.
- **Boron** has only three. One place stays empty, a hole. An electron from the side can jump into it, and then the hole is where that electron was. So the hole moves. Silicon with boron is called **p-type**, because a missing electron acts like a positive charge.

### The transistor

Take a piece of p-type silicon. Put two islands of n-type silicon into it. They are the *source* and the *drain*. Above the space between them lies a very thin layer of insulator, and on top of it a piece of conductor. This is the *gate*.

![Figure](img/WEEK002-FIG01.svg)

*One transistor, seen from the side. The thin yellow layer lets no electrons through.*

**The gate has 0 volts.** Between the two islands lies p-type silicon with its holes. Electrons from the source can’t get to the drain. The switch is off.

**The gate gets a positive voltage.** It pulls at electrons and pushes holes away. Electrons gather directly under the thin layer, until there is a complete path of them from one island to the other. It is called the channel. Now electrons can flow from source to drain. The switch is on.

Look at what did *not* happen. No electron went from the gate into the silicon, because the insulator is between them. The gate works through its charge alone. One wire controls another one without touching it. That is the whole secret of the computer.

This kind is on when its gate is high. There is a second kind, built the other way around, with p-type islands in n-type silicon. It is on when its gate is **low**. You will need both kinds in chapter 5.

### How small, how many

In a new processor the smallest parts are only some dozens of atoms wide. More than ten billion transistors fit on a piece of silicon as large as a fingernail. If you counted one each second without sleeping, you would need more than 300 years for ten billion.

---

## Part 3: Two states, and nothing in between

A voltage can have any size: 0.2 volts, 0.71 volts, and so on. A computer divides them into two groups:

![Figure](img/WEEK002-FIG02.svg)

*An example with 1 volt. The exact limits depend on the chip.*

Why only two? Ten groups would hold more in a single wire. But wires are never quiet. A neighbor changes, the chip gets warm, and 1.0 volts become 0.9. With two groups that is still clearly a 1. With ten groups it would already be the wrong digit.

And there is something better. Every gate makes its result fresh, from the full 1 volt or from 0 volts. A tired 0.8 goes in, and a clean 1.0 comes out. So errors don’t add up, even after a billion steps.

One thing with two possible states is called a bit. We name the states 0 and 1. These are names. There is no number 1 inside the wire, only a high voltage. It could just as well be called “yes” or “open”. That it can also mean a *number* is an idea of people, and you will meet it in chapter 3.

| **Where the bit lives** | **0**                      | **1**                |
| ----------------------- | -------------------------- | -------------------- |
| wire in a processor     | low voltage                | high voltage         |
| main memory             | little charge              | much charge          |
| SSD or USB stick        | electrons caught in a cell | few caught electrons |
| hard disk               | no change of the magnet    | change of the magnet |
| glass fiber             | little light               | much light           |

The last three lines are simplified. A modern SSD cell keeps several levels of charge, so that it can hold three or four bits.

---

## Part 4: What switching costs

The gate of a transistor is like a tiny bucket. To turn it on, electrons must be moved, and to turn it off, they must move again. This has two results that you can feel.

**Time.** Moving charge takes time, for one transistor only some millionths of a millionth of a second. But signals go through many transistors in a row. That is why a processor can’t be made faster without end.

**Heat.** Each move costs a little energy, and it becomes heat. A few billion transistors, several billion times in a second: that is why the fan starts when you play a game.

> **Stop and predict**
>
> A transistor of the first kind has a gate with 1 volt. Now somebody cuts the wire to the gate, so that the charge on it can’t leave. Is the switch on or off?
>
> My answer: \_\_\_\_\_\_\_\_

It stays on. The charge is still there, and only the charge matters. Keep this in mind. In chapter 8 you will see that the main memory of your computer works with exactly this idea.

---

## Part 5: The code of this lesson

This program has a switch in it, one single bit. It turns it on and off six times.

**`WEEK002/switch.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "The switch is %d", 10, 0                           ; line with a place for a number

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Turns a switch on and off.
;
; @details One bit holds the state of the switch. 0 is off, 1 is on.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ebx, 0                                              ; the switch is off
  mov       r12d, 6                                             ; six times
.main_Next:
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, ebx                                            ; load the switch
  call      printf                                              ; show it
  xor       ebx, 1                                              ; turn 0 into 1, or 1 into 0
  dec       r12d                                                ; count down
  jnz       .main_Next                                          ; repeat until nothing is left
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

> **Not explained yet**
>
> - `push`: puts a number on the stack (chapter 24)
> - `sub`: subtracts (chapter 15)
> - `mov`: copies a number (chapter 12)
> - `lea`: calculates an address (chapter 19)
> - `call`: goes to a function (chapter 25)
> - `xor`: turns bits around, or makes a register 0 (chapter 21)
> - `dec`: subtracts 1 (chapter 15)
> - `jnz`: jumps if they were different (chapter 22)
> - `add`: adds (chapter 15)
> - `pop`: takes a number from the stack (chapter 24)
> - `ret`: goes back from a function (chapter 12)

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 switch.asm
PS> gcc switch.obj -o switch.exe
PS> .\switch.exe
The switch is 0
The switch is 1
The switch is 0
The switch is 1
The switch is 0
The switch is 1
```

Look for the line with `xor ebx, 1`. This one instruction turns a 0 into a 1 and a 1 into a 0. When the processor does it, real transistors change from off to on, exactly as in the picture above.

> **Try it**
>
> Change the 6 to 20 and build the program again. How does the last line of the output change? Can you say it before you run it?

---

## Part 6: Common mistakes

- **“0 means no electricity.”** No. 0 is a low voltage, and it is made on purpose. The wire is firmly connected to 0 volts. A wire that is connected to nothing has no reliable state at all.
- **“Electrons flow through the gate.”** No. The insulator keeps them out. The gate only pulls.
- **“A bit is a number.”** A bit is a thing with two states. What it means is decided by the people who use it.

See every line of the programs of this chapter at work in [WEEK002a.md](WEEK002a.md).

---

## Part 7: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. True or false?

| **Sentence**                                                 | **True or false?** |
| ------------------------------------------------------------ | ------------------ |
| Electrons carry a negative charge.                           |                    |
| In an insulator the electrons can move easily.               |                    |
| Electrons run from the gate through the thin layer to the drain. |                    |
| A transistor of the first kind is on when its gate has a positive voltage. |                    |
| There is a small number 1 in the wire.                       |                    |
| Every time a transistor switches, a little heat is made.     |                    |

### 2. Put the story in order

A transistor of the first kind is turned on. Write the numbers 1 to 4 in front of the lines.

\_\_\_\_\_\_\_\_ Electrons gather under the thin layer

\_\_\_\_\_\_\_\_ Current flows from source to drain

\_\_\_\_\_\_\_\_ The gate gets a positive voltage

\_\_\_\_\_\_\_\_ A complete path connects the two islands

### 3. Ten states in one wire

Somebody builds a computer with ten states in each wire. 0.0 volts mean 0, 0.1 volts mean 1, and so on up to 0.9 volts for 9. A wire should carry a 7, but on the way it loses 0.1 volts. Which digit arrives? What would happen to a 1 in our kind of computer, if it lost the same 0.1 volts?

### 4. A long row

One transistor needs 5 millionths of a millionth of a second to switch. This time is called 5 picoseconds. A signal goes through 40 transistors, one after the other. How many picoseconds does that take? A nanosecond has 1,000 picoseconds. How many times can the signal make the whole way in one nanosecond?

### 5. Bits around you

A bit is anything with two states. Which of these things are one bit? A light switch, a clock with hands, a door that is locked or not, a traffic light with three colors, the answer to “Is the player alive?”

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 8: Review

1. What does the voltage at the gate do to the electrons in the silicon?
2. What is the difference between n-type and p-type silicon?
3. Why does a computer not use ten different voltages in one wire?
4. Why does a processor get warm?
5. *Chapter 1:* Which file does NASM write, and which one does the linker write?

---

## Part 9: The Programs of This Week

All programs of this chapter lie in the folder `WEEK002`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK002
```

| Program | What it does |
| --- | --- |
| [switch.asm](switch.asm) | A switch that is turned on and off six times. |

Build a program and run it like this:

```powershell
PS> nasm -f win64 switch.asm
PS> gcc switch.obj -o switch.exe
PS> .\switch.exe
```

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK002a.md](WEEK002a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [02-switches.pdf](../textbook/steps/02-switches.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. Electricity is moving electrons.
2. A transistor is a switch that is moved by a voltage.
3. A bit is one of two states, not a thing.
4. Two states are easy to tell apart, even when the wire is noisy.
5. Switching costs energy, and that is why processors get hot.

---

## Glossary

|                |                                                              |
| -------------- | ------------------------------------------------------------ |
| **electron**   | A very light part of an atom with a negative charge.         |
| **current**    | Electrons that move through a material.                      |
| **voltage**    | How strongly the electrons are pushed.                       |
| **transistor** | A switch that is worked by a voltage and has no moving parts. |
| **doping**     | Mixing a few other atoms into silicon.                       |
| **bit**        | One thing with two possible states, called 0 and 1.          |

---

## Additional Resources

- [Slides of this week](WEEK002-SLIDES.pdf)
- [Every step in GDB](WEEK002a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/02-switches.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 1](../WEEK001/WEEK001.md) | [All weeks](../README.md#syllabus) | [Week 3](../WEEK003/WEEK003.md)
