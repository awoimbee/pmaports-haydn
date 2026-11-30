#!/bin/sh
ls -l /tmp/cap_*.wav 2>&1
python3 /tmp/analyze-amp.py
