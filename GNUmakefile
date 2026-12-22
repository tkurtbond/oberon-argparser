VOC=voc
VOCFLAGS=-f
VOCMAIN=-m

# make install copies the shared modules to the first directory in
# VOC_OBERON_MODULES (a colon-separated list), where other repos' makefiles
# find them.  Err is for voc builds: poc has its own, in its runtime
# library.  It is in voc/, apart from ArgParser.Mod, so that a tool that
# looks for an imported module's source beside the module importing it
# (pocls does) finds poc's Err, not this one; voc writes its Err.sym and
# Err.o in BUILDDIR as for any module, and make install copies it as
# Err.Mod.  voc/ArgParserHost.Mod, which finds the width of the terminal,
# is voc's version of ArgParserHost.Mod, poc's, beside ArgParser.Mod, and
# is installed as ArgParserHost.Mod.
VOC_OBERON_MODULES ?= $(HOME)/.local/lib/voc/include
INSTALLDIR = $(firstword $(subst :, ,$(VOC_OBERON_MODULES)))
MODULES = ArgParser.Mod voc/Err.Mod voc/ArgParserHost.Mod
OBJECTS = $(notdir $(MODULES:.Mod=.o))
vpath %.Mod voc

# voc writes everything it builds - each module's .sym, .c, .h and .o, and
# the programs - in the current directory, so it runs in BUILDDIR, given
# each source by its absolute path, to keep all that out of the sources,
# as in oberon-tools.
BUILDDIR = voc-build

PROGRAMS=Simple Commands OneName Folded Layout

# The version make dist releases; NEWS.md must have a section for it.
VERSION = 0.2.0
DISTNAME = oberon-argparser-$(VERSION)
DISTDIR = dist

.PHONY: all clean test test-verbose install uninstall set-version dist distcheck dist-sign

all: $(addprefix $(BUILDDIR)/,$(PROGRAMS) $(OBJECTS))

$(BUILDDIR):
	mkdir -p $@

# All the example programs import ArgParser, so they need its symbol file
# (built along with ArgParser.o) and are rebuilt when it changes.
$(addprefix $(BUILDDIR)/,$(PROGRAMS)): $(BUILDDIR)/ArgParser.o

# ArgParser writes its errors to standard error with Err, and finds the
# width of the terminal with ArgParserHost.
$(BUILDDIR)/ArgParser.o: $(BUILDDIR)/Err.o $(BUILDDIR)/ArgParserHost.o

# voc's ArgParserHost is in voc/; the one beside ArgParser.Mod is poc's,
# which the pattern rule below would find first.
$(BUILDDIR)/ArgParserHost.o: voc/ArgParserHost.Mod | $(BUILDDIR)
	cd $(BUILDDIR) && $(VOC) $(VOCFLAGS) -s $(abspath $<)


$(BUILDDIR)/%: %.Mod | $(BUILDDIR)
	cd $(BUILDDIR) && $(VOC) $(VOCFLAGS) $(VOCMAIN) $(abspath $<)

$(BUILDDIR)/%.o : %.Mod | $(BUILDDIR)
	cd $(BUILDDIR) && $(VOC) $(VOCFLAGS) -s $(abspath $<)


# Run the fixtures in tests/ against the example programs and report how
# many passed and failed.  See tests/run-tests.sh for the fixture format.
test: all
	BINDIR=$(BUILDDIR) ./tests/run-tests.sh

# Like test, but announces each test and its outcome as it goes.
test-verbose: all
	BINDIR=$(BUILDDIR) ./tests/run-tests.sh -v

# Install only a module that compiles.
install: $(addprefix $(BUILDDIR)/,$(OBJECTS))
	install -d $(INSTALLDIR)
	install -m 644 $(MODULES) $(INSTALLDIR)

# Remove what make install copied, and only that.
uninstall:
	rm -f $(addprefix $(INSTALLDIR)/,$(notdir $(MODULES)))

DATE ?= $(shell date +%Y-%m-%d)

# make set-version NEW=x.y.z sets VERSION, and gives NEWS.md's section
# headed "(unreleased)" that version and today's date, or DATE's.
set-version:
	@echo '$(NEW)' | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+$$' || { echo "set-version: give NEW=x.y.z" >&2; exit 1; }
	@grep -Eq '^## .*\(unreleased\)$$|^## $(subst .,\.,$(NEW)) \(' NEWS.md || \
	  { echo "set-version: NEWS.md has no (unreleased) section, and none for $(NEW)" >&2; exit 1; }
	sed -i.bak 's/^\(VERSION *:*= *\).*/\1$(NEW)/' GNUmakefile
	sed -i.bak 's/^## .*(unreleased)$$/## $(NEW) ($(DATE))/' NEWS.md
	rm -f GNUmakefile.bak NEWS.md.bak
	@grep -n '^VERSION' GNUmakefile
	@grep -n '^## $(NEW) ' NEWS.md

# make dist writes $(DISTDIR)/$(DISTNAME).tar.gz, what git tracks at HEAD
# under $(DISTNAME)/, and its .sha256. It refuses a working tree that
# differs from HEAD, a NEWS.md without a section for VERSION, and a tag
# v$(VERSION) on another commit. Each run writes a new tarball (tar and
# gzip record times), so make one, check it, sign it and publish that one.
dist:
	@test -z "$$(git status --porcelain)" || \
	  { echo "dist: the working tree differs from HEAD" >&2; exit 1; }
	@grep -Eq '^## $(subst .,\.,$(VERSION)) \([0-9]{4}-[0-9]{2}-[0-9]{2}\)' NEWS.md || \
	  { echo "dist: NEWS.md has no dated section for $(VERSION)" >&2; exit 1; }
	@if t=$$(git rev-parse -q --verify 'refs/tags/v$(VERSION)^{commit}'); then \
	  test "$$t" = "$$(git rev-parse HEAD)" || \
	  { echo "dist: v$(VERSION) is a tag on another commit" >&2; exit 1; }; fi
	install -d $(DISTDIR)
	git archive --format=tar.gz --prefix=$(DISTNAME)/ -o $(DISTDIR)/$(DISTNAME).tar.gz HEAD
	cd $(DISTDIR) && sha256sum $(DISTNAME).tar.gz > $(DISTNAME).tar.gz.sha256
	@echo "dist: $(DISTDIR)/$(DISTNAME).tar.gz"

# make distcheck makes the tarball, then unpacks it in a new temporary
# directory and builds and tests it there with voc and with poc, so that
# a file git does not track, or a test that needs this tree, fails it.
distcheck: dist
	@d=$$(mktemp -d) && trap 'rm -rf "$$d"' EXIT && \
	  tar -xzf $(DISTDIR)/$(DISTNAME).tar.gz -C "$$d" && \
	  $(MAKE) -C "$$d/$(DISTNAME)" test && \
	  $(MAKE) -C "$$d/$(DISTNAME)" -f pocGNUmakefile test-poc && \
	  echo "distcheck: $(DISTNAME).tar.gz builds and passes its tests"

# make dist-sign writes the tarball's detached signature, .asc, with gpg's
# default key, or GPG_KEY's.
dist-sign:
	gpg --armor --detach-sign $(if $(GPG_KEY),--local-user $(GPG_KEY)) \
	  $(DISTDIR)/$(DISTNAME).tar.gz

clean:
	-rm -rfv $(BUILDDIR) $(DISTDIR)
