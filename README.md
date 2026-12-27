# LunacyOS

Kali-style system for OpenComputers II (Linux kernel + own tools).

## Install on the in-game computer
With internet access:

    wget https://raw.githubusercontent.com/xuecocrkn-tech/LunacyOS/main/install.sh
    sh install.sh

Without internet: build the data pack (`python3 build.py`), copy
`build/lunacyos-datapack.zip` to `<world>/datapacks/`, `/reload`, reboot and run
`sh /mnt/builtin/bin/lunacy-install`.
