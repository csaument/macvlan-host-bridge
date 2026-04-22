PACKAGE=macvlan-host-bridge
VERSION=0.1.0
SOURCE_DIR=macvlan-host-bridge
BUILD_DIR=build
STAGE=$(BUILD_DIR)/$(PACKAGE)_$(VERSION)

all: build

clean:
	rm -rf $(BUILD_DIR) *.deb

prepare:
	mkdir -p $(STAGE)
	rsync -a --exclude=$(BUILD_DIR) --exclude=.git $(SOURCE_DIR)/ $(STAGE)

build: clean prepare
	dpkg-deb --build $(STAGE)
	mv $(STAGE).deb .

install: build
	sudo dpkg -i $(PACKAGE)_$(VERSION).deb

remove:
	sudo dpkg -r $(PACKAGE)

reinstall: remove install

.PHONY: all clean prepare build install remove reinstall