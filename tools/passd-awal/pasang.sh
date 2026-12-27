#!/bin/zsh
# Nyalakan passd (Wallet) saat login: ia menunggu AppleSSE 30 dtk, dan Music ikut macet bila dibuka saat itu.
# Jalankan tanpa sudo: zsh pasang.sh   (copot: zsh copot.sh)
[[ $EUID != 0 ]] || { print "jalankan tanpa sudo: zsh ${0:A}"; exit 1 }
L=local.dell.passd-awal; P=~/Library/LaunchAgents/$L.plist
mkdir -p ${P:h}; launchctl bootout gui/$UID/$L 2>/dev/null
cp ${0:A:h}/$L.plist $P && launchctl bootstrap gui/$UID $P && print "Terpasang (jalan sekali tiap login)."
