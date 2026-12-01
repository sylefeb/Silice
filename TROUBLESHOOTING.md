# Troubleshooting

## Linux

- Cleaning up the RISC-V toolchain, before reinstalling
Silice dependencies: ```sudo apt remove *riscv64*```

- openFPGALoader failing (cannot open usb) most likely a problem with rights on `/dev/ttyUSB0`: see [here](https://gist.github.com/sylefeb/f9da4abc7e930cb3fbd0c997e669b0dd)

- If that still fails, use this instead in your `/etc/udev/rules.d/99-ftdi.rules` (here for the ulx3s, idVendor and idProduct should be adjusted as given by `lsusb`):
```
# Authorize USB access to openFPGALoader
ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="0403", ATTR{idProduct}=="6015", MODE="0666"
# Detach FTDI driver
ACTION=="add", SUBSYSTEM=="usb", ENV{DEVTYPE}=="usb_interface", ATTRS{idVendor}=="0403", ATTRS{idProduct}=="6015", ATTR{bInterfaceNumber}=="00", RUN+="/bin/sh -c 'echo %k > /sys/bus/usb/drivers/ftdi_sio/unbind'"
```

## Windows

Driver problems: use [Zadig](https://zadig.akeo.ie/) to swap the board driver for WinUSB.

## Windows WSL

### Program through USB:
Install usbipd-win. share and attach the peripheral following the instructions below (from https://learn.microsoft.com/fr-fr/windows/wsl/connect-usb )
- Install https://github.com/dorssel/usbipd-win/releases
- Open a Powershell with administrator rights.
- Run `usbipd list`, identify the `BUSID` of your board, also note its `VID:PID`.
- Run `usbipd bind --busid 10-4`, where `10-4` is replaced by your board `BUSID`.
- Run `usbipd attach --wsl --busid 10-4`, where `10-4` is replaced by your board `BUSID`.
- In WSL run `lsusb` you should see the `VID:PID` of your board.
- Fix the permissions by following this, with the correct usbid https://gist.github.com/sylefeb/f9da4abc7e930cb3fbd0c997e669b0dd

openFPGALoader should now work, try `openFPGALoader --scan-usb`

## RISC-V toolchain

Alternatives to package distributions:
- https://github.com/xpack-dev-tools/riscv-none-elf-gcc-xpack

## Board-specific

### Gatemate evaluation board

VGA PMOD: set J14 (left to PMOD connectors) to 2.5V for the PMOD to worl (image
is otherwise distorted / undetected).

### Arty A7 (and Xilinx boards)
These require nextpnr-himbaechel with xilinx support enabled. See [tools/buildings/README.md](./tools/building/README.md) for help with building this version.
