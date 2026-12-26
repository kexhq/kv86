# kv86

A 486 PC emulator written in Kex: processor, chipset, VGA, BIOS, disks, keyboard and
mouse.

![An MS-DOS 6.22 prompt in a window on Windows 3.11](screenshots/windows.png)

| | |
|---|---|
| ![About Program Manager: 386 Enhanced Mode](screenshots/about.png) | ![OpenGEM's desktop](screenshots/opengem.png) |
| Windows 3.11, in 386 enhanced mode | OpenGEM, on FreeDOS |
| ![The title of Prince of Persia](screenshots/title.png) | ![The first level of Prince of Persia](screenshots/prince.png) |
| Prince of Persia 1.4 | Its first level |
| ![The language menu of Grand Theft Auto](screenshots/gta-setup.png) | ![Liberty City from above, with the first job on the pager](screenshots/gta.png) |
| The demo of Grand Theft Auto | Liberty City |

There is no Microsoft software in here, and no games. To run Windows 3.11 you
need an image of a disk with DOS and Windows on it. On MS-DOS it runs in 386
enhanced mode, on FreeDOS only in standard mode, with `win /s`. See
[What works](#what-works).

## Run it

Needs Kex 0.4.0-rc.7 or later, and an Erlang with wx (Homebrew's has it).

```sh
tey run start --hda dos.img                    # a hard disk
tey run start --fda setup1.img --hda dos.img   # start from the floppy
```

Images are raw sectors: `.img` or `.ima`, not `.vhd` or `.qcow2`. A machine
starts from the floppy if there is one with a system on it. Writes go to the
image; `--scratch` leaves it as it was. `--memory` sets the megabytes, 16 if
not given.

![The start screen: a biscuit, a memory count and the drives](screenshots/post.png)

The start screen is a program for the 486 in the machine's ROM, written with
`packages/assembler`; its pictures are drawn with letters in
`packages/core/src/kv86/art.kex`. Any key skips the tests, and `--quick` the
whole screen. `headless` shows it only with `--post`.

The instruction set is one table, `packages/x86/src/x86.kex`: which instruction
each opcode is, where its operands are, and what the prefixes mean. The
processor decodes with it and the assembler encodes with it.

Click in the window to give the mouse to the machine. Right Command on a Mac,
or Right Control on any computer, takes it back; so does switching to another
window. The title says which.

Windows makes fast movements twice as long, so its pointer runs away from your
hand. To turn that off in Windows 95, open the mouse's settings in the Control
Panel and move the pointer's speed, under Motion, to the slowest.

For a new hard disk, make an empty file and partition it from DOS:

```sh
dd if=/dev/zero of=dos.img bs=1m count=0 seek=200
```

Then `fdisk`, start again, and `format c: /s`.

### On the internet

![The first website in Internet Explorer 3, on Windows 95](screenshots/web.png)

`--network` puts an NE2000 card in the machine, with a router behind it. DHCP
gives the machine the address 10.0.2.15; the router is 10.0.2.2, and 10.0.2.3
looks up names. Programs reach the internet by TCP and UDP. Only the router
answers a ping. Old browsers show the sites that still answer without encryption.

DOS needs a packet driver, such as Crynwr's: `ne2000 0x60 3 0x300`. In Windows
95, add the adapter "NE2000 Compatible" of Novell/Anthem in the network panel,
with interrupt 3 and the range 300-31F.

The machine cannot reach the computer it runs on or its local network, and
nothing can connect to the machine.

### Without a window

```sh
tey run headless --hda dos.img --scratch --seconds 5 \
  --type 'dir\n' --type '@20,0,0' --picture screen.png
```

runs for five seconds of the machine's own time, types, moves the mouse, runs
five seconds after each, prints the text on the screen and saves a picture.
Time is counted in instructions here and starts on 1 January 1994, so a run is
the same every time.

### From a program

The machine itself is a library, `kv86-core` in `packages/core`, with nothing
in it about windows or sound. A session runs a machine in a process of its own:

```kex
using KV86.Screen, only: [text]

main do
  let machine = KV86.Machine.create(16)
  let session = KV86.Session.open(machine).within(10.minute)
  session.insert(0x80, "dos.img", true)
  session.waitFor("C:\\>", 60.second)      # on the machine's clock
  session.type("dir\n")
  session.pass(1.second)
  IO.printLine(machine.text)
  IO.inspect(session.cpu)                  # registers, flags, segments
  session.close
end
```

The machine stands still between requests, so the time a program takes to
think changes nothing. Give `create` a date too, and every run is the same.
`resume` and `pause` let it run freely.

### Over HTTP

For programs in any other language, `serve` answers requests, on this
computer only:

```sh
tey run serve --images images --port 8086

curl localhost:8086/machines -d '{"hda": "dos.img"}'            # {"machine":1, …}
curl localhost:8086/machines/1/wait -d '{"text": "C:\>", "seconds": 60}'
curl localhost:8086/machines/1/keys -d '{"text": "dir\n"}'
curl localhost:8086/machines/1/run -d '{"seconds": 1}'
curl localhost:8086/machines/1/screen.txt
```

`kv86 start --port 8086` answers the same requests while you use the machine in
its window, which is machine 1: look at its processor and memory from outside
when something in it is stuck.

| Request | Body or query | |
| --- | --- | --- |
| `POST /machines` | `memory`, `fda`, `fdb`, `hda`, `hdb`, `scratch`, `realTime` | Start one, standing still |
| `GET /machines`, `GET /machines/1` | | Clock and instructions so far |
| `DELETE /machines/1` | | End it |
| `POST /machines/1/run` | `seconds` | Run for so long |
| `POST /machines/1/wait` | `text`, `seconds` | Run until the text is on the screen |
| `POST /machines/1/keys` | `text` | Type |
| `POST /machines/1/mouse` | `across`, `down`, `buttons` | Move the mouse |
| `POST /machines/1/resume`, `/pause` | | Run freely, and stop |
| `GET /machines/1/screen.txt`, `/screen.png` | | The screen |
| `GET /machines/1/cpu` | | Registers, flags, segments, tables |
| `GET /machines/1/memory` | `at=0xB8000&count=4000` | Physical memory, as bytes |

Images are names of files in the `--images` folder. They stay as they are
unless `scratch` is `false`. `seconds` are on the machine's clock, and
`realTime` makes that clock keep up with the one on the wall.

## Let a model use it

`kv86 mcp` is an MCP server: it gives a language model tools to switch machines
on, type, press and hold keys, move the mouse and look at the screen. For
Claude Code, after `tey build`:

```sh
claude mcp add kv86 -- "$PWD/ebin/kv86" mcp --images "$PWD/images"
```

Then ask for something like "start dos.img in kv86 and find out what is on it".

| Tool | |
| --- | --- |
| `images`, `start`, `stop` | The images there are; switch a machine on and off |
| `run`, `wait` | Run for some seconds, or until a text is on the screen |
| `type`, `press`, `mouse` | Text; keys such as `ctrl+c`, or `up+right` held for 2 seconds; the mouse |
| `screen`, `cpu`, `memory` | Look, without running |

Whatever runs the machine answers with its screen, as text or as a picture.
Between calls the machine stands still, so a slow answer never costs a life in
a game. Images stay as they are unless `scratch` is `false`.

## What is in the machine

- An 80486: real, protected and virtual 8086 mode, paging, task switching,
  privilege levels, debug traps. `CPUID` says `GenuineKexVM`. It has no cache,
  and never checks alignment.
- Its coprocessor, as the 80387: 80-bit registers, every rounding and
  precision, the errors, and the sines, logarithms and arctangents.
- Two 8259 interrupt controllers, an 8254 timer, a CMOS clock, a PS/2 keyboard
  and mouse.
- A Tseng ET4000 with 1 MB: all of VGA's modes, 800 by 600 in 16 colours (mode
  6Ah, or VESA mode 102h), and 256 colours in 640 by 480 and 800 by 600 (modes
  2Eh and 30h, or VESA modes 101h and 103h).
- Up to four disks, through the BIOS. There is no IDE or floppy controller to
  talk to directly, so leave 32-bit disk access off in Windows.
- The PC speaker, played through `ffplay` if FFmpeg is installed; `--mute`
  turns it off. Tones only, not samples.
- An NE2000 network card, only with `--network`: ports 300h, interrupt 3.
- No sound card, serial ports or DMA transfers.

## What works

Tried, and working:

- FreeDOS 1.3: from floppy; `fdisk`, `format` and `sys` on a new hard disk;
  and from that hard disk.
- JEMMEX, which does what EMM386 does: DOS in virtual 8086 mode, with EMS and
  upper memory.
- HDPMI32, and 32-bit protected-mode programs with threads on top of it.
- OpenGEM: a desktop in 640 by 480 and 800 by 600 with 16 colours, used with
  the mouse.
- The network: Crynwr's driver and mTCP in MS-DOS, and Windows 95 with its own
  driver get an address, look up names and download files.
- Prince of Persia 1.4: its setup, the title and the start of level 1.
- The DOS demo of Grand Theft Auto, 8 bit version: its setup, the title and the
  start of the first chapter. It asks for a 486, and runs at about 5 frames per
  second.
- MS-DOS 6.22, from a hard disk.
- Windows 3.11 on MS-DOS 6.22, in 386 enhanced mode: Program Manager, and a DOS
  prompt both full screen and in a window.
- Windows 3.11 in 800 by 600 with 256 colours: choose "Super VGA 800x600 256
  colors Small Fonts" in its setup.
- Windows 3.11 on FreeDOS: its setup, and Program Manager in standard mode.
  Enhanced mode does not start on FreeDOS, here or in QEMU: with kernel 2043
  it says "Unsupported MS-DOS version", with 2046 it just ends.

## How it works

The whole computer is one Erlang `atomics` array: registers, devices, TLB,
video memory and RAM. `packages/core/src/kv86/slot.kex` is its map.
Instructions are decoded once, a block at a time, into closures, and kept until
something writes over them. The window, the picture in it, the speaker and each
disk image are servers of their own, beside the session, the process that runs
the processor.

## Test it

```sh
tey test --workspace
```

runs the specs. Two larger suites are not part of the package:

- [SingleStepTests/80386](https://github.com/SingleStepTests/80386), recorded
  from a real 386: `tey vectors v1_ex_real_mode --limit 500`. With `--compiled`
  each instruction runs by its compiled form (see below), at `--limit 50` or so:
  compiling takes longer. What only a 486 has is in
  `packages/core/spec/i486.spec.kex`.
- [test386.asm](https://github.com/barotto/test386.asm), for protected mode.
  Build it with `POST_PORT` 80h and `OUT_PORT` E9h;
  `tey rom test386.bin --limit 40000` ends with code FF, and prints what its
  reference file holds.

## How it runs a program

A block of 386 code, up to the next jump, is decoded once and kept as a list of
closures. When a block has run 2000 times, `KV86.Native` turns it into one Erlang
function, and Erlang's own compiler makes machine code of that. This happens in
other processes, so the machine goes on with the closures until it is ready.
Whatever is not compiled, or rare, is still left to the closures.

## Measure it

```sh
tey bench                   # all the workloads
tey bench sieve paging   # only these
```

runs small 386 programs and checks their answers. It says how fast Kex runs the
emulator, so it is also a benchmark of Kex:

| | |
| --- | --- |
| `sieve` | Primes: loads, stores and branches |
| `calls` | Fibonacci numbers: calls and the stack |
| `crc` | CRC-32: shifts, tests and XOR |
| `divide` | Greatest common divisors: 32-bit `MUL` and `DIV` |
| `strings` | `REP MOVS`, `STOS`, `CMPS` and `SCAS` over 32 KB blocks |
| `paging` | Protected mode, through shuffled pages |
| `draw` | Pixels through the VGA latches |
| `render` | Turning the screen into a picture |

The programs are in `bench.kex`, in the assembler of `packages/assembler`:

```kex
compiled do
  let COUNTDOWN = assemble do
    mov(CX, 10)
  label("again")
    dec(CX)
    jnz("again")
    hlt
  end.try
end
```

They are assembled while Kex compiles, so only their bytes are in the program.
The BIOS's own code is written the same way, in `KV86.Rom`.

A workload executes the same 386 instructions every time. The time varies, by
a third on a busy computer; `--runs 5` shows the fastest of five. Reductions
(about one for each function call) vary less, by when a compiled block is ready,
but say little about the work inside a function.

The processor's own counters are steadier than the time. On a Mac, compile the
script and start Erlang directly, since `time` does not see the programs that
`kex` starts:

```sh
kex -c --source-root packages/core/src --source-root packages/assembler/src --source-root packages/x86/src \
  -o /tmp/bench packages/core/script/bench.kex
/usr/bin/time -l erl -noshell -pa /tmp/bench \
  -eval 'kex_bench:main([<<"--runs">>, <<"3">>, <<"calls">>]), halt().'
```

Do it with 1 run and with 3: half the difference is one run, without the
startup. To compare two versions of Kex, do this with each on the same computer.

## License

MIT, see [LICENSE](LICENSE). The font is Daniel Hepper's
[font8x8](https://github.com/dhepper/font8x8), in the public domain. What the
screenshots show belongs to its owners.
