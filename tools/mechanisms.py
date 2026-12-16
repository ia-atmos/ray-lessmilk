#!/usr/bin/env python3
# Counts the mechanisms of Atmos in files (PORTS.md of lang, section 10),
# without comments and without the trace:
#
#   tools/mechanisms.py <files>...     prints: name count, one per line

import re, sys

NAMES = ['await', 'par', 'watching', 'spawn', 'tasks', 'emit', 'defer', 'mute', 'every']
TOK = re.compile(r'"(?:\\.|[^"\\])*"|[A-Za-z_]\w*')

n = dict((k, 0) for k in NAMES)
for f in sys.argv[1:]:
    src = open(f).read()
    src = re.sub(r';; \[trace\].*?;; \[/trace\]', '', src, flags=re.S)
    src = re.sub(r'```.*?```', '', src, flags=re.S)
    src = re.sub(r';;[^\n]*', '', src)
    for t in TOK.findall(src):
        if t in n:
            n[t] += 1
for k in NAMES:
    print(k, n[k])
