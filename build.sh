#!/bin/bash
# Kompiliert RecoverWindows als native macOS-Binary
set -e

echo "Kompiliere RecoverWindows..."
swiftc RecoverWindows.swift \
    -framework Cocoa \
    -framework ApplicationServices \
    -o RecoverWindows

echo "Fertig! Ausfuehren mit: ./RecoverWindows"
