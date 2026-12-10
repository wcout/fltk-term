#!/bin/bash

# Test subparameter with ':' to set underline mode (curly line) in red color (58:2::255:0:0)
# => fltk-term draws only a normal underline, but parsing should produce no artifacts

printf "\x1b[4m\e[38;5;130m香港增补字符集\x1b[0m\x1b[4m\n"

printf "\x1b[4:3m\x1b[58:5:1m香港增补字符\x1b[59m\x1b[4:0m\n"

printf "\x1b[4:3m\x1b[58:5:1mCuryl red text\x1b[59m\x1b[4:0m\n"
