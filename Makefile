PREFIX ?= $(HOME)
BINDIR ?= $(PREFIX)/bin
SRC    := $(CURDIR)/bin/ftsl
TARGET := $(BINDIR)/ftsl

.PHONY: install uninstall help

help:
	@echo "Targets:"
	@echo "  make install    # symlink bin/ftsl → \$$(PREFIX)/bin/ftsl (PREFIX=$(PREFIX))"
	@echo "  make uninstall  # remove \$$(PREFIX)/bin/ftsl if it is a symlink to this repo"

install:
	@test -x "$(SRC)" || { echo "error: $(SRC) missing or not executable" >&2; exit 1; }
	mkdir -p "$(BINDIR)"
	ln -sfn "$(SRC)" "$(TARGET)"
	@echo "installed: $(TARGET) -> $(SRC)"
	@echo "ensure $(BINDIR) is on your PATH"

uninstall:
	@if [ -L "$(TARGET)" ]; then \
		rm -f "$(TARGET)"; \
		echo "removed: $(TARGET)"; \
	elif [ -e "$(TARGET)" ]; then \
		echo "error: $(TARGET) exists and is not a symlink; remove it manually" >&2; \
		exit 1; \
	else \
		echo "nothing to remove at $(TARGET)"; \
	fi
