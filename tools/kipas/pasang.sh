#!/bin/zsh
# Pasang layanan kipas otomatis + Kipas.app. Butuh DellThermalMode.kext di EFI dan Xcode Command Line Tools.
#   zsh pasang.sh            tanpa sudo di depan; password diminta saat memasang layanan
#   zsh pasang.sh bangun     hanya membangun ke ./build, tidak memasang apa pun
set -e
D=${0:A:h}; B=$D/build; L=local.dell.kipas-otomatis; G=local.dell.kipas-gui; A=~/Applications/Kipas.app; P=~/Library/LaunchAgents/$G.plist
[[ $EUID != 0 ]] || { print "jalankan tanpa sudo: zsh ${0:A}"; exit 1 }
mkdir -p $B/Kipas.app/Contents/MacOS
clang -Wall -O2 $D/kipas-otomatis.c -framework IOKit -framework CoreFoundation -o $B/kipas-otomatis
clang -Wall -O2 $D/kipas-cmd.c -framework IOKit -framework CoreFoundation -o $B/kipas-cmd
cp $D/Kipas-Info.plist $B/Kipas.app/Contents/Info.plist
swiftc -O $D/Kipas.swift -o $B/Kipas.app/Contents/MacOS/Kipas
codesign -f -s - $B/Kipas.app
[[ $1 != bangun ]] || { print "selesai dibangun: $B"; exit 0 }
ioreg -rc DellThermalMode -d1 | grep -q DellThermalMode || { print "!! DellThermalMode.kext belum ter-load, batal"; exit 1 }

sudo launchctl bootout system/$L 2>/dev/null || true
sudo mkdir -p /usr/local/libexec
sudo install -o root -g wheel -m 755 $B/kipas-otomatis /usr/local/libexec/kipas-otomatis
sudo install -o root -g wheel -m 644 $D/$L.plist /Library/LaunchDaemons/$L.plist
sudo launchctl bootstrap system /Library/LaunchDaemons/$L.plist

launchctl bootout gui/$UID/$G 2>/dev/null || true
mkdir -p ~/Applications ~/Library/LaunchAgents
rm -rf $A; cp -R $B/Kipas.app $A
rm -f $P
plutil -create xml1 $P
plutil -insert Label -string $G $P
plutil -insert ProgramArguments -json '[]' $P
plutil -insert ProgramArguments.0 -string $A/Contents/MacOS/Kipas $P
plutil -insert RunAtLoad -bool true $P
plutil -insert LimitLoadToSessionType -string Aqua $P
launchctl bootstrap gui/$UID $P
sleep 2; tail -3 /Library/Logs/kipas-otomatis.log
