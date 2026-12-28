#################################
# shed build time configuration #
#################################

# installation prefix
PREFIX = /usr/local
# executables location
BIN_LOC = $(PREFIX)/bin
# libraries location
LIB_LOC = $(PREFIX)/lib/shed
# docs and examples location
DOC_LOC = $(PREFIX)/share/doc/shed
# manpage location
MAN_LOC = $(PREFIX)/share/man/man1
# shed executable versioned name
SHED = shed.$(VERSION)
# shedc executable versioned name
SHEDC = shedc.$(VERSION)
# libshed versioned name
LIBSHED = libshed.$(VERSION)
# utils lib versioned name
UTILS = utils.$(VERSION)
# bash completion location
BASH_COMP_LOC = $(PREFIX)/share/bash-completion/completions
# zsh completion location
ZSH_COMP_LOC = $(PREFIX)/share/zsh/site-functions
