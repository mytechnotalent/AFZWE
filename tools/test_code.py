#!/usr/bin/env python3
# MIT License
#
# Copyright (c) 2026 Kevin Thomas
#
# Permission is hereby granted, free of charge, to any person obtaining a copy
# of this software and associated documentation files (the "Software"), to deal
# in the Software without restriction, including without limitation the rights
# to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
# copies of the Software, and to permit persons to whom the Software is
# furnished to do so, subject to the following conditions:
#
# The above copyright notice and this permission notice shall be included in all
# copies or substantial portions of the Software.
#
# THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
# IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
# FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
# AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
# LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
# OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
# SOFTWARE.
#
#
# Author:  Kevin Thomas
# Email:   kevin@mytechnotalent.com
# File:    test_code.py
# Desc:    Build and run every program of the book.
# Created: 2026
r"""Build and run every program of the book.

Each folder of a week with programs holds a file ``results.txt``. A line in it names a
program and the number that it must give to the system, ``error`` if NASM must
refuse it, or ``forever`` if it must never end. If there is a text file with the
name of the program, the program must write exactly this text. If there is a
file with the ending ``.in``, its text is typed into the program. Every program
runs in an empty folder of its own. A program with a window is tested with a
hidden window from ``test_window.asm``. Its last picture must be equal to the
file with the ending ``.png``. A program that includes ``engine.inc`` is linked
with all parts of the engine and runs in the folder of its week, because it
reads WAD files. The first word after the name of the tool
may be the beginning of a week, then only these weeks are tested.

    python tools/test_code.py
    python tools/test_code.py 034

See Also:
--------
* ``check_standard.py`` -- checks how the programs are written.
"""

from __future__ import annotations

import ctypes
import os
import subprocess
import sys
import tempfile
from collections.abc import Iterator
from concurrent.futures import ThreadPoolExecutor
from functools import cache
from pathlib import Path

# ---------------------------------------------------------------------------
# Setup
# ---------------------------------------------------------------------------

#: Folder with the programs.
CODE = Path(__file__).resolve().parent.parent
#: True on Windows, False on Linux.
WINDOWS = os.name == "nt"
#: Kind of file that NASM makes.
KIND = "win64" if WINDOWS else "elf64"
#: Folder of gcc.exe on Windows.
GCC_FOLDER = r"C:\msys64\ucrt64\bin"
#: Longest time that one step may take, in seconds.
LONGEST = 120
#: Time to watch a program that never ends, in seconds.
WATCH = 3
#: Word for a program that never ends.
FOREVER = "forever"
#: Tell Windows not to report programs that crash on purpose.
NO_REPORT = 0x0001 | 0x0002
#: Size of a crash file that tells Linux to make none and to report nothing.
NO_CRASH_FILE = 1
#: Code of the hidden window for tests.
TEST_WINDOW = Path(__file__).resolve().parent / "test_window.asm"
#: Functions of raylib that the hidden window replaces.
REPLACED = (
    *("InitWindow", "WindowShouldClose", "EndDrawing", "IsKeyDown", "IsKeyPressed", "GetFrameTime", "GetTime"),
    *("SetTargetFPS", "GetMouseDelta", "IsMouseButtonDown", "DisableCursor", "InitAudioDevice", "LoadSoundFromWave", "PlaySound"),
)
#: Folder with the parts of the 3D engine.
ENGINE = CODE / "engine"
#: Folder for the object files of the engine.
PARTS = tempfile.TemporaryDirectory()
#: Libraries that raylib needs.
LIBRARIES = ("-lopengl32", "-lgdi32", "-lwinmm") if WINDOWS else ("-lGL", "-lX11", "-lm")
#: Screen for programs with a window. Ubuntu has one that nobody sees.
SCREEN = () if WINDOWS else ("xvfb-run", "-a")
#: Name of the last picture of a program, also the variable with its path.
PICTURE = "picture.png"
VARIABLE = "TEST_PICTURE"
#: Largest difference of 3D pictures, of 255. Every graphics card rounds a little.
CLOSE = 2.0
#: Word for a program that NASM must refuse.
ERROR = "error"

#: Program, and what it must give.
Case = tuple[Path, str]


# ---------------------------------------------------------------------------
# Tests
# ---------------------------------------------------------------------------


def read_cases(lesson: str) -> Iterator[Case]:
    """Read what every program must give.

    Args:
        lesson: Beginning of the numbers of the weeks, empty for all.

    Yields:
        Program, and its number or ``error``.
    """
    for path in sorted(CODE.glob(f"WEEK{lesson}*/results.txt")):
        for line in path.read_text(encoding="utf-8").splitlines():
            name, wanted = line.split()
            yield path.parent / f"{name}.asm", wanted


def run(*command: str, limit: int = LONGEST, typed: str = "", folder: str = ".", picture: str = "") -> tuple[int, str]:
    """Run a program and wait for its end.

    Args:
        command: Program and its words.
        limit: Longest time that it may take, in seconds.
        typed: Text that is typed into it.
        folder: Folder in which it runs.
        picture: File for the last picture of a window.

    Returns:
        The number that it gives back, and the text that it writes.
    """
    options = {"capture_output": True, "text": True, "check": False, "env": {**os.environ, VARIABLE: picture}}
    done = subprocess.run(command, input=typed, timeout=limit, cwd=folder, **options)
    return done.returncode, done.stdout


def has_engine(source: Path) -> bool:
    """Ask if a program uses the 3D engine.

    Args:
        source: File with the code.

    Returns:
        ``True`` if it includes the names of the engine.
    """
    return '%include "engine.inc"' in source.read_text(encoding="utf-8")


@cache
def build_engine() -> list[str]:
    """Assemble all parts of the 3D engine once.

    Returns:
        The object files.
    """
    jobs = [(str(path), str(Path(PARTS.name) / f"{path.stem}.obj")) for path in sorted(ENGINE.glob("*.asm"))]
    for path, part in jobs:
        run("nasm", "-f", KIND, f"-I{ENGINE}{os.sep}", path, "-o", part)
    return [part for _, part in jobs]


def has_window(source: Path) -> bool:
    """Ask if a program opens a window.

    Args:
        source: File with the code.

    Returns:
        ``True`` if it uses raylib.
    """
    text = source.read_text(encoding="utf-8")
    return "extern InitWindow" in text or "extern Open_Screen" in text


def watch(program: str, limit: int, typed: str, screen: tuple[str, ...] = (), folder: str = "") -> tuple[int | str, str]:
    """Run a finished program that may never end.

    Args:
        program: File to run.
        limit: Longest time that it may take, in seconds.
        typed: Text that is typed into it.
        screen: Command that gives it a screen.
        folder: Folder in which it runs, empty for its own.

    Returns:
        Its number or ``forever``, and the text that it writes.
    """
    try:
        own = Path(program).parent
        return run(*screen, program, limit=limit, typed=typed, folder=folder or str(own), picture=str(own / PICTURE))
    except subprocess.TimeoutExpired:
        return FOREVER, ""


def read_typed(source: Path) -> str:
    """Read what is typed into a program.

    Args:
        source: File with the code.

    Returns:
        The text, or nothing if there is no such file.
    """
    path = source.with_suffix(".in")
    return path.read_text(encoding="utf-8") if path.exists() else ""


def check_text(source: Path, text: str) -> str:
    """Compare the text of a program with the text in the book.

    Args:
        source: File with the code.
        text: Text that the program wrote.

    Returns:
        Empty if it is the same or if the book shows none.
    """
    path = source.with_suffix(".txt")
    return "" if not path.exists() or path.read_text(encoding="utf-8") == text else " wrong text"


def is_close(wanted: Path, found: Path) -> bool:
    """Compare two pictures that different graphics cards may have drawn.

    Args:
        wanted: Picture in the book.
        found: Picture of the test.

    Returns:
        ``True`` if the colors differ very little on average.
    """
    from PIL import Image, ImageChops, ImageStat

    first, second = (Image.open(path).convert("RGB") for path in (wanted, found))
    return first.size == second.size and max(ImageStat.Stat(ImageChops.difference(first, second)).mean) < CLOSE


def check_picture(source: Path, folder: str) -> str:
    """Compare the last picture of a program with the picture in the book.

    Args:
        source: File with the code.
        folder: Folder in which it ran.

    Returns:
        Empty if it is the same or if the program has no window.
    """
    wanted, found = source.with_suffix(".png"), Path(folder) / PICTURE
    if not has_window(source):
        return ""
    if wanted.exists() and found.exists() and wanted.read_bytes() == found.read_bytes():
        return ""
    return "" if has_engine(source) and wanted.exists() and found.exists() and is_close(wanted, found) else " wrong picture"


def link(source: Path, part: str, program: str) -> bool:
    """Link one program, with raylib and the hidden window if it needs them.

    Args:
        source: File with the code.
        part: Object file.
        program: File to make.

    Returns:
        ``True`` if it worked.
    """
    if not has_window(source) and not has_engine(source):
        return run("gcc", part, "-o", program)[0] == 0
    window = f"{program}.window.obj"
    run("nasm", "-f", KIND, str(TEST_WINDOW), "-o", window)
    wraps = [f"-Wl,--wrap={name}" for name in REPLACED]
    parts = build_engine() if has_engine(source) else []
    return run("gcc", part, window, *parts, "-o", program, *wraps, f"-L{CODE / 'lib'}", "-lraylib", *LIBRARIES)[0] == 0


def start(source: Path, program: str, wanted: str) -> tuple[int | str, str]:
    """Run a finished program in the right folder.

    Args:
        source: File with the code.
        program: File to run.
        wanted: What the program must give.

    Returns:
        Its number or ``forever``, and the text that it writes.
    """
    screen = SCREEN if has_window(source) else ()
    home = str(source.parent) if has_engine(source) else ""
    return watch(program, WATCH if wanted == FOREVER else LONGEST, read_typed(source), screen, home)


def build_and_run(source: Path, folder: str, wanted: str) -> str:
    """Build one program and run it.

    Args:
        source: File with the code.
        folder: Folder for the files that are made.
        wanted: What the program must give.

    Returns:
        The number of the program, or the step that failed.
    """
    part, program = (str(Path(folder) / f"{source.stem}{end}") for end in (".obj", ".exe"))
    if run("nasm", "-f", KIND, f"-I{ENGINE}{os.sep}", f"-I{source.parent}{os.sep}", str(source), "-o", part)[0]:
        return ERROR
    if not link(source, part, program):
        return "linker error"
    number, text = start(source, program, wanted)
    return f"{number}{check_text(source, text)}{check_picture(source, folder)}"


def test(case: Case) -> str:
    """Test one program.

    Args:
        case: Program, and what it must give.

    Returns:
        Message if the result is wrong, else an empty text.
    """
    source, wanted = case
    with tempfile.TemporaryDirectory() as folder:
        found = build_and_run(source, folder, wanted)
    return "" if found == wanted else f"{source.relative_to(CODE)}: wanted {wanted}, got {found}"


def find_missing(cases: list[Case], lesson: str) -> list[str]:
    """Find programs that nobody tests.

    Args:
        cases: All tests.
        lesson: Beginning of the numbers of the weeks, empty for all.

    Returns:
        One message for each program.
    """
    tested = {source for source, _ in cases}
    return [f"{path.relative_to(CODE)}: not in results.txt" for path in CODE.glob(f"WEEK{lesson}*/*.asm") if path not in tested]


def prepare_windows() -> None:
    """Find gcc, and keep the crash reporter of Windows quiet."""
    os.environ["PATH"] = GCC_FOLDER + os.pathsep + os.environ["PATH"]
    ctypes.windll.kernel32.SetErrorMode(NO_REPORT)


def prepare_linux() -> None:
    """Keep the crash reporter of Ubuntu quiet. It would need many seconds."""
    import resource

    resource.setrlimit(resource.RLIMIT_CORE, (NO_CRASH_FILE, NO_CRASH_FILE))


def main() -> int:
    """Test all programs, four at a time.

    Returns:
        ``0`` if everything is right, else ``1``.
    """
    prepare_windows() if WINDOWS else prepare_linux()
    lesson = sys.argv[1] if len(sys.argv) > 1 else ""
    cases = list(read_cases(lesson))
    any(has_engine(source) for source, _ in cases) and build_engine()
    with ThreadPoolExecutor(4) as pool:
        faults = find_missing(cases, lesson) + [message for message in pool.map(test, cases) if message]
    print("\n".join(faults) or f"Code: {len(cases)} programs, no faults")
    return 1 if faults else 0


if __name__ == "__main__":
    sys.exit(main())
