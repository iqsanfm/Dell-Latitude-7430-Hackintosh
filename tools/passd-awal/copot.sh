#!/bin/zsh
[[ $EUID != 0 ]] || { print "jalankan tanpa sudo: zsh ${0:A}"; exit 1 }
L=local.dell.passd-awal
launchctl bootout gui/$UID/$L 2>/dev/null; rm -f ~/Library/LaunchAgents/$L.plist; print "Dicopot."
