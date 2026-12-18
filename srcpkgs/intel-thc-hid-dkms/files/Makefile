# Out-of-tree Kbuild Makefile for Linux v7.3.9 drivers/hid/intel-thc-hid
# Upstream source: gregkh/linux tag v7.3.9 (commit 9ca5bd83fd)

obj-m += intel-thc.o
intel-thc-objs := intel-thc/intel-thc-dev.o intel-thc/intel-thc-dma.o intel-thc/intel-thc-wot.o

obj-m += intel-quickspi.o
intel-quickspi-objs := intel-quickspi/pci-quickspi.o intel-quickspi/quickspi-hid.o intel-quickspi/quickspi-protocol.o

obj-m += intel-quicki2c.o
intel-quicki2c-objs := intel-quicki2c/pci-quicki2c.o intel-quicki2c/quicki2c-hid.o intel-quicki2c/quicki2c-protocol.o

ccflags-y += -I$(src)/intel-thc

KVER ?= $(shell uname -r)
KDIR ?= /lib/modules/$(KVER)/build

all:
	$(MAKE) -C $(KDIR) M=$(CURDIR) modules

clean:
	$(MAKE) -C $(KDIR) M=$(CURDIR) clean
