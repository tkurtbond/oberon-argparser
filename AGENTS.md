# AGENTS.md

Working notes for an agent in this repo, which holds `ArgParser.Mod`,
an Oberon-2 command-line parser built with voc (Vishap Oberon), and
its example programs `Simple.Mod`, `Commands.Mod`, `OneName.Mod`,
`Folded.Mod` (a parser with a `filter`, which opp uses on VAX/VMS to
lowercase options) and `Layout.Mod` (the usage's layout).
It moved here, with its history, from oberon-tools.
It also holds `voc/Err.Mod`, text output to standard error, which moved
here from oberon-tools so that it is installed with `ArgParser.Mod`,
and `ArgParserHost`, which finds the terminal's width for the usage, in
three versions with one interface: `ArgParserHost.Mod` with its part in
C, `ArgParserHost.c` (poc on Unix and MS Windows), `voc/ArgParserHost.Mod`
(voc, its C inline) and `vms/ArgParserHost.Mod` (poc on VAX/VMS, built
by opp's `vaxGNUmakefile`; there is no VAX build here).

## Build / test / install

```sh
make                 # the example programs, with voc
make test            # build, then run tests/*.test; ends "N ok, M failed"
make install         # copy ArgParser.Mod, ArgParserHost.Mod and Err.Mod to the first directory in VOC_OBERON_MODULES
make uninstall       # remove them from there
make -f pocGNUmakefile test-poc   # build and test with poc instead
make -f pocGNUmakefile install    # build the poc library argparser (-O2 and -OC, with and without -g) into POCLIBDIR
tests/run-tests.sh -o cmd-add cluster-repeat   # selected fixtures, with their real output
make distcheck       # write the release tarball in dist/, then build and test it unpacked
make dist-sign       # sign it (gpg, GPG_KEY for another key)
```

- The `GNUmakefile` builds a library module with `voc -f -s` and a
  program with `voc -f -m`, in `voc-build/`: voc has no option for
  where its output goes, so it runs there and is given each source by
  its absolute path, as in oberon-tools. Each module's `.sym`, `.c`,
  `.h` and `.o`, and the programs, land there and not beside the
  sources. `tests/run-tests.sh` runs the programs from `voc-build/`
  unless `BINDIR` says otherwise, and `make clean` removes it. A new
  program goes in `PROGRAMS`. `.gitignore` already ignores
  `voc-build/`.
- **Other repos don't keep a copy of `ArgParser.Mod`, `ArgParserHost.Mod`
  or `Err.Mod`.** A voc makefile needs all three, and
  `ArgParser.o` depends on `ArgParserHost.o` and `Err.o`.
  When ArgParser's imports change, those repos need a clean build:
  voc keeps a `.sym` whose interface is unchanged, and each `.sym`
  lists the modules a program links, so a stale one leaves a new
  import out of the link.
  Their makefiles find them through `vpath` in `VOC_OBERON_MODULES`, a colon-separated list
  of directories (default `~/.local/lib/voc/include`),
  and voc builds it into their own build directories. Its users are
  oberon-tools and Ropes.
- **After changing `ArgParser.Mod` or `Err.Mod`, run `make test`,
  then `make install`**, then rebuild and test the repos that use
  them. `make install` compiles the voc modules first, so a module
  that doesn't compile is never installed.
- **`Err.Mod` is for voc builds only**: poc's runtime library,
  poc-rtl, has its own `Err` (and `Args`), with the same `String`,
  `Char` and `Ln`, unbuffered, and poc takes a library module before
  any source of that name.
- **`Err.Mod` lives in `voc/`, not beside `ArgParser.Mod`**: pocls
  looks for an imported module's source in the importing module's
  directory first, so an `Err.Mod` there took the place of poc's
  `Err` for a project with this directory on its pocls import path.
  The `GNUmakefile` finds it with `vpath`, voc writes its `Err.sym`
  and `Err.o` in `voc-build/` as for any module, and
  `make install` copies it as `Err.Mod`.
- **`voc/ArgParserHost.Mod` is in `voc/` for the same reason**, and
  the `GNUmakefile` has a rule of its own for it, since the pattern
  rule would find poc's `ArgParserHost.Mod` first.  voc copies only
  inline C lines that start with `#` into the C as they are (others
  become macros), and limits a string's length, so its C is a macro
  given a buffer for `struct winsize`.  poc compiles
  `ArgParserHost.c` with the module and puts it in the library;
  `pocGNUmakefile` symlinks it into `poc-build/`.
- **The usage's width**: `COLUMNS`, else the terminal's (`ioctl
  TIOCGWINSZ`; the console on MS Windows; the page width on VAX/VMS),
  less one, held to 50..100; else 79.  `SetWidth` overrides it.
  `tests/run-tests.sh` unsets `COLUMNS` unless a fixture sets it with
  `env`, so the fixtures are 79 wide wherever they run.
- **`make uninstall` removes only what `make install` copied**:
  `ArgParser.Mod`, `ArgParserHost.Mod` and `Err.Mod` from the first directory in
  `VOC_OBERON_MODULES`. It succeeds if they are already gone. Until
  you install them again, the repos that use them stop with
  "ArgParser.Mod is not in VOC_OBERON_MODULES" (or `Err.Mod`).
- `pocGNUmakefile` builds the programs with the installed poc (`POC`
  for another) in `poc-build/`, where the sources are symlinked. See
  its header for why the build goes there. The programs take ArgParser
  from the library built in `poc-build/lib/`, and the makefile
  unexports `POC_LIBRARY_PATH`, so an installed `argparser` is never
  tested in place of this checkout. Its `install` installs the poc
  library `argparser`, for `-O2` and `-OC`, with and without `-g`, in
  `POCLIBDIR` (default `$(PREFIX)/lib/poc`, with `PREFIX` default
  `~/.local`), where other repos' poc makefiles find it with
  `-library-path`, and `uninstall` removes what it wrote. poc refuses
  a library built by another poc version: install again after
  upgrading poc.
- **Fixtures**: `tests/NAME.test` has the lines `program`, `arg`
  (repeatable; a bare `arg` is an empty argument), optional `env`,
  `dir` and `input`, then `status`, and `output` followed by the
  expected text. Standard output and standard error are compared
  mixed together, so a fixture doesn't show which one a line went
  to; check that by running the program. The harness ignores
  trailing white space and voc's `Terminated by Halt(N).` lines.
- **`Usage` writes to standard output, and errors, with the usage
  after them, to standard error.** Every piece of usage and error
  text goes through the `WriteString`, `WriteChar` and `WriteLn`
  procedure variables, which `UseOut` points at `Out` and `UseErr`
  at `Err`. `UseErr` flushes `Out` first, so a program's earlier
  output still comes first. A mistake on the command line exits with
  `UsageErrorStatus` (2) through `Platform.Exit`, not `HALT`, which
  in voc writes `Terminated by Halt(N).`.
- **Regenerate fixtures from real runs; never hand-edit one that
  embeds generated text.** 49 fixtures embed a program's usage text
  (help, and most errors, print it), so a change to `Usage` or to an
  example program's options means regenerating all of them.
- **Build fixture argument lists in Python (`subprocess` with a list),
  not with a shell `eval`**, which collapses spaces inside quoted
  arguments.
- An argument or option value longer than `MaxStringLength` (4095)
  characters is cut short without an error.

## Making a release

`VERSION` in the `GNUmakefile` is the version, `x.y.z`; `NEWS.md` has a
section for each release, `## x.y.z (date)`, newest first, saying what
changed for a program that uses ArgParser. To release:

1. Write its section in `NEWS.md` (`git log v<last>..`), headed
   `(unreleased)` until the day it is released, then `make set-version
   NEW=x.y.z`, which sets `VERSION` and gives the section the version and
   date.
2. `make test` and `make -f pocGNUmakefile test-poc`; then `make
   install` and `make -f pocGNUmakefile install`, and rebuild and test
   the repos that use ArgParser (opp, oberon-tools, Ropes).
3. Commit ("ArgParser x.y.z") and push.
4. `make distcheck`, then `make dist-sign`. `make dist` refuses a working
   tree that differs from `HEAD`, a `NEWS.md` without the version's
   section, and a tag `vx.y.z` on another commit. Each run writes a new
   tarball, so sign and publish the one `distcheck` checked.
5. Tag, signed, and push the tag: `git tag -s vx.y.z -m "ArgParser
   x.y.z"`, `git tag -v vx.y.z`, `git push origin vx.y.z`.
6. Publish: `gh release create vx.y.z
   dist/oberon-argparser-x.y.z.tar.gz{,.sha256,.asc} --title "ArgParser
   x.y.z" --notes-file <notes>`, the notes being `NEWS.md`'s section and
   how to install (the README's "Building, testing and installing").

gpg asks for the key's passphrase for the tag and the signature; in a
terminal, with `GPG_TTY=$(tty)`.
