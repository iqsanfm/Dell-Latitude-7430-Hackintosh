#!/bin/zsh
# Copot layanan kipas + Kipas.app dan kembalikan mode Optimized:  zsh copot.sh   (tanpa sudo di depan)
[[ $EUID != 0 ]] || { print "jalankan tanpa sudo: zsh ${0:A}"; exit 1 }
D=${0:A:h}; L=local.dell.kipas-otomatis; G=local.dell.kipas-gui
launchctl bootout gui/$UID/$G 2>/dev/null
rm -rf ~/Library/LaunchAgents/$G.plist ~/Applications/Kipas.app
sudo launchctl bootout system/$L 2>/dev/null
sudo rm -f /Library/LaunchDaemons/$L.plist /usr/local/libexec/kipas-otomatis
[[ -x $D/build/kipas-cmd ]] && sudo $D/build/kipas-cmd 1 || print "mode kipas tidak diubah; atur lewat BIOS > Thermal Management"
print "selesai; mode CPU kembali ke hcpower sesudah restart"
