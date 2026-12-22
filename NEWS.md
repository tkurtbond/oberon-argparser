# NEWS

What changed in each release of ArgParser, newest first.

## 0.2.0 (unreleased)

- The usage is laid out as the Ada `arg_parser`'s is: each option on
  one line, unindented, as `-s ARG, --string=ARG`, with its description
  from column 31.  If the names reach column 30, the description starts
  on the next line at column 31.  A description is wrapped at its
  blanks to end by column 79, its later lines at column 31; a word
  longer than a line is written whole.  A program whose tests embed its
  usage needs them regenerated.
- The usage fits the terminal: its lines end one column short of the
  width `COLUMNS` gives, or else of the terminal the usage goes to,
  held between columns 50 and 100, and by column 79 when neither is
  known (a file or a pipe).  `SetWidth` sets the width.  The width comes
  from a new module, `ArgParserHost`, which `make install` installs
  with `ArgParser.Mod` and `Err.Mod`: a voc makefile that builds
  ArgParser must build it too, before `ArgParser.o`, and build clean
  once: voc keeps a symbol file whose interface hasn't changed, and a
  module's symbol file lists the modules a program must link, so an old
  one that imports ArgParser leaves `ArgParserHost.o` out of the link
  ("undefined reference to `ArgParserHost_Columns`").  A program's tests
  that embed its usage should unset `COLUMNS`.
- `make -f pocGNUmakefile install` puts the library in `POCLIBDIR`,
  `~/.local/lib/poc` by default.
- `make install`, for voc, puts the modules in `~/.local/lib/voc/include`
  if `VOC_OBERON_MODULES` isn't set.
- `Err.Mod`, for voc, is in `voc/` in the source; `make install` still
  installs it beside `ArgParser.Mod`.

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
