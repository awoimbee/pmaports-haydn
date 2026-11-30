#!/bin/sh
dmesg | grep -i -E 'cs35l41|boost|Enable|PUP' | tail -12
