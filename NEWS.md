# NEWS

What changed in each release of ArgParser, newest first.

## 0.2.0 (unreleased)

The usage has a new layout, and fits the terminal.

**What to do when upgrading:**

- A program whose tests compare its usage needs the expected text made
  again, and should run them with `COLUMNS` unset.
- A voc makefile that builds ArgParser must build the new module
  `ArgParserHost` too, before `ArgParser.o`. Build clean once: voc keeps
  old symbol files, and the link otherwise fails with "undefined
  reference to `ArgParserHost_Columns`".

**What changed:**

- Each option is on one line, unindented, as `-s ARG, --string=ARG`,
  with its description from column 31, or on the next line if the names
  reach column 30. Long descriptions are wrapped, their later lines at
  column 31 too.
- The usage's lines end one column short of the terminal's width, held
  between columns 50 and 100. The width is `COLUMNS`'s if it is set. When
  it isn't known, as for a file or a pipe, they end by column 79.
  `SetWidth` sets it instead.
- The width comes from a new module, `ArgParserHost`, installed with the
  others. There are versions for poc and voc, and, in `vms/`, one for
  poc on VAX/VMS.
- For poc, `make -f pocGNUmakefile install` puts the library in
  `~/.local/lib/poc` by default. `POCLIBDIR` names another directory, in
  place of `POC_OBERON_LIBRARIES`.
- For voc, `make install` uses `~/.local/lib/voc/include` if
  `VOC_OBERON_MODULES` isn't set.
- In the source, voc's `Err.Mod` is now in `voc/`. It is installed where
  it was, beside `ArgParser.Mod`.

It is tested with voc on Linux, and with poc 0.21.0 on Linux, FreeBSD,
NetBSD and OpenBSD.

## 0.1.0 (2026-10-18)

The first release. ArgParser parses the command line of an Oberon-2
program built with voc (Vishap Oberon) or poc (the Peaseblossom Oberon
Compiler):

- Long options (`--width 80`, `--width=80`) and short ones (`-w 80`,
  `-w80`), short options clustered (`-abc`), and `--` to end options; a
  bare `-` is an argument.
- Options with no value, with a string, or with an integer checked
  against a range (`MakeOption`, `MakeStringOption`, `MakeIntOption`),
  each with a handler.
- Commands, each with a parser of its own (`MakeCommand`, `AddCommand`).
- A parser's `filter`, given every argument before it is parsed, to
  change it: on VAX/VMS, where DCL makes what is not quoted capitals, a
  program lowercases its options. A command's parser without a filter
  uses the one above it.
- `Usage` prints the options and commands on standard output, for a
  program's `--help`. A mistake on the command line prints an error and
  the usage on standard error, and exits with status 2
  (`UsageErrorStatus`).
- Arguments and option values up to 4095 characters (`MaxStringLength`).
- `Err.Mod`, text output to standard error with `Out`'s interface, for
  voc builds; poc's runtime has its own.

`make install` installs `ArgParser.Mod` and `Err.Mod` for voc, and
`make -f pocGNUmakefile install` the poc library `argparser`. The example
programs `Simple`, `Commands`, `OneName` and `Folded`, and 80 fixtures
in `tests/`, show and test it.
