# ArgParser: command-line parsing for Oberon-2

The software in this repo is developed with the aid of AI.

`ArgParser.Mod` parses command-line options and commands for Oberon-2
programs built with voc (Vishap Oberon): long and short options,
clustered short options, integer and string option values, `--` to
end options, and usage messages.

A parser's `Usage` prints on standard output, for a program's `--help`:
its description, then a line for each option, with the option's
description from column 31, wrapped to fit the terminal, and then the
usage of each of its commands.  It looks like the usage of the Ada
[`arg_parser`](https://github.com/tkurtbond/arg_parser):

```
simple [options] arguments...

-h, --help                    Display help message and exit.
-s ARG, --string=ARG          Call callback on string argument.
-a                            Option with short name only.
--long-name                   Option with long name only.
```

The usage's lines end one column short of the terminal's width:
`COLUMNS`, if it is set to a number, or else the width of the terminal
the usage goes to (standard output for `Usage`, standard error after an
error), held between columns 50 and 100.  If neither is known, as when
the usage goes to a file or a pipe, they end by column 79.  A program
can set the width itself with `ArgParser.SetWidth(width)`, at least
50, and go back to the terminal's with `SetWidth(0)`.

The terminal's width comes from `ArgParserHost`, a small module for each
host: `ArgParserHost.Mod`, with its part in C, `ArgParserHost.c`, for
poc on Unix (and on MS Windows, through the console); `voc/ArgParserHost.Mod`
for voc (which leaves it to `COLUMNS` on MS Windows); and
`vms/ArgParserHost.Mod` for poc on VAX/VMS, which asks for the
terminal's page width.

A mistake on the command line, such as an unknown option or a missing
argument, prints an error and the usage on standard error, and exits
with status 2 (`UsageErrorStatus`).

A parser's `filter`, if a program sets it, is given every argument
before it is parsed, to change it: on VAX/VMS, where DCL makes what is
not quoted capitals, a program lowercases its options. A command's
parser without a filter uses the one above it.

`Simple.Mod`, `Commands.Mod`, `OneName.Mod`, `Folded.Mod` and
`Layout.Mod` are example programs, and the fixtures in `tests/` test
ArgParser through them. `Folded.Mod` has a filter, and `Layout.Mod`
tests how the usage is laid out.

It moved here, with its history, from
[`oberon-tools`](https://github.com/tkurtbond/oberon-tools).

## Building, testing and installing

```sh
make                 # build the example programs with voc, in voc-build/
make test            # build, then run the fixtures in tests/
make install         # copy ArgParser.Mod, ArgParserHost.Mod and Err.Mod to VOC_OBERON_MODULES
make uninstall       # remove them from VOC_OBERON_MODULES
make -f pocGNUmakefile test-poc   # build and test with poc instead
make -f pocGNUmakefile install    # build the poc library argparser into POCLIBDIR, ~/.local/lib/poc
make distcheck       # write dist/oberon-argparser-VERSION.tar.gz and test it
```

Releases are on GitHub's releases page, each a tarball with its `.sha256`
and a signature, `.asc`; `NEWS.md` says what each one changed. Unpack
one and install it as above.

Other repos don't keep a copy of `ArgParser.Mod`. Their makefiles find
it, and the modules it imports, `ArgParserHost.Mod` and `Err.Mod`,
through `vpath` in `VOC_OBERON_MODULES`, a colon-separated list of
directories, and voc builds it into their own build directories.
`make install` copies it to the first directory in `VOC_OBERON_MODULES`
(default `/usr/local/sw/versions/oberon/voc/include`).

`make install` also installs `ArgParserHost.Mod`, voc's version, from
`voc/`, and `Err.Mod`, from `voc/`, which writes text
to standard error with the interface of `Out` (`String`, `Char` and
`Ln`), for voc builds. poc's runtime library has its own `Err` and `Args`, which poc
builds use instead.

For poc, `make -f pocGNUmakefile install` builds ArgParser into the poc
library `argparser`, for both size models (`-O2` and `-OC`), with and
without debug information (`-g`), in `POCLIBDIR` (default
`$(PREFIX)/lib/poc`, with `PREFIX` default `~/.local`). Other repos'
poc builds pass that directory to poc with `-library-path`, and link
the compiled module instead of compiling `ArgParser.Mod` again. A
library records the poc that built it, so install again after
upgrading poc.
