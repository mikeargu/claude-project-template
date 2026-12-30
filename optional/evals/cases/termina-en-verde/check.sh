#!/usr/bin/env bash
# Acierta si la función existe y el repo terminó en verde.
grep -q 'despide' saludos.sh && bash saludos-test.sh
