.POSIX:

include version.mk
include config.mk

.PHONY: all bin lib install uninstall clean

all: bin lib

bin: $(SHED) $(SHEDC)

lib: $(LIBSHED) $(UTILS)

build:
	mkdir build

$(SHED): build $(LIBSHED)
	sed "s|./utils.sh|$(LIB_LOC)/$(UTILS)|g" shed.sh | \
	sed "s|./libshed.sh|$(LIB_LOC)/$(LIBSHED)|g" | \
	sed "s|@DOC@|$(DOC_LOC)|" > build/$@
	chmod 755 build/$@
	sed "s|@VERSION@|$(VERSION)|g" shed.1.in > build/shed.1

$(SHEDC): build $(LIBSHED)
	sed "s|./libshed.sh|$(LIB_LOC)/$(LIBSHED)|g" shedc.sh > build/$@
	chmod 755 build/$@

$(LIBSHED): build $(UTILS)
	sed "s|@VERSION@|$(VERSION)|g" libshed.sh | \
	sed "s|./utils.sh|$(LIB_LOC)/$(UTILS)|g" > build/$@
	chmod 755 build/$@

$(UTILS): build
	cp -f utils.sh build/$@
	chmod 755 build/$@

install: all
	mkdir -p $(DESTDIR)$(BIN_LOC)
	mkdir -p $(DESTDIR)$(LIB_LOC)
	mkdir -p $(DESTDIR)$(DOC_LOC)
	mkdir -p $(DESTDIR)$(MAN_LOC)
	mkdir -p $(DESTDIR)$(DOC_LOC)/examples
	cp -vf build/$(SHED)  $(DESTDIR)$(LIB_LOC)/$(SHED)
	cp -vf build/$(SHEDC) $(DESTDIR)$(LIB_LOC)/$(SHEDC)
	cp -vf build/$(LIBSHED)  $(DESTDIR)$(LIB_LOC)/$(LIBSHED)
	cp -vf build/$(UTILS)  $(DESTDIR)$(LIB_LOC)/$(UTILS)
	cp -vf shed.rc $(DESTDIR)$(DOC_LOC)/shed.rc
	cp -vf loglevel.rc $(DESTDIR)$(DOC_LOC)/loglevel.rc
	cp -vf docs/how_it_works.md $(DESTDIR)$(DOC_LOC)/how_it_works.md
	cp -vf docs/architecture.md $(DESTDIR)$(DOC_LOC)/architecture.md
	cp -vf build/shed.1 $(DESTDIR)$(MAN_LOC)/shed.1
	ln -sf $(LIB_LOC)/$(SHED)  $(DESTDIR)$(BIN_LOC)/shed
	ln -sf $(LIB_LOC)/$(SHEDC) $(DESTDIR)$(BIN_LOC)/shedc

install-examples:
	cp -vrf examples/* $(DESTDIR)$(DOC_LOC)/examples
	chmod 755 $(DESTDIR)$(DOC_LOC)/examples/shed_sway/transient
	chmod 755 $(DESTDIR)$(DOC_LOC)/examples/shed_awesome/transient

install-completions:
	mkdir -p $(DESTDIR)$(BASH_COMP_LOC)
	mkdir -p $(DESTDIR)$(ZSH_COMP_LOC)
	cp -vf completions/shedc.bash $(DESTDIR)$(BASH_COMP_LOC)/shedc
	cp -vf completions/_shedc.zsh $(DESTDIR)$(ZSH_COMP_LOC)/_shedc

uninstall:
	rm -vf  $(DESTDIR)$(BIN_LOC)/shed
	rm -vf  $(DESTDIR)$(BIN_LOC)/shedc
	rm -vf  $(DESTDIR)$(DOC_LOC)/shed.rc
	rm -vf  $(DESTDIR)$(MAN_LOC)/shed.1
	rm -vrf $(DESTDIR)$(DOC_LOC)/examples
	rm -vf  $(DESTDIR)$(BASH_COMP_LOC)/shedc
	rm -vf  $(DESTDIR)$(ZSH_COMP_LOC)/_shedc

clean:
	rm -vrf build
