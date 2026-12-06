#!/usr/bin/env bash
# Chapter 3, exercise 3: run status in the prototype checkout and record the exit code.
# Run it from the checkout, or set SUPERAGENT_CHECKOUT. The meaning of each exit code is in chapter 12
# (ch12/12.1.5-read-status/explain-status.sh prints it).
cd "${SUPERAGENT_CHECKOUT:-.}" || exit 1
# >>> book 3/动手练习#1 (P761)
scripts/dsh-superagent --profile superagent status
echo $?
# <<< book
