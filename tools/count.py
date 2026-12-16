#!/usr/bin/env python3
# Counts the lines of code (not blank, not only comments) and the tokens of
# JavaScript and Atmos files, from tools/count.py of ia-atmos/env-ray:
#
#   tools/count.py <files>...     prints: lines tokens
#
# Atmos: the lines between `;; [trace]` and `;; [/trace]` are left out, since
# the trace only serves the comparison with the original. Strings and native
# literals count as one token each. The kind is taken from the extension.
#
#   tools/count.py --imports <files>...   Atmos: with the lines that import
#
# By default the lines that import a module and name what it gives
# (`import math`, `val lib_x = import "..."`, `val A, B = (lib_x.A, lib_x.B)`)
# are left out: the JavaScript reaches the same names as globals, with no line.

import re, sys

J_TOK = re.compile(r'"(?:\\.|[^"\\])*"|\'(?:\\.|[^\'\\])*\'|[A-Za-z_$][\w$]*|\d[\w.]*|===|!==|=>|\+\+|--|<<=|>>=|<=|>=|==|!=|&&|\|\||[-+*/%&|^]=|<<|>>|\S')
A_TOK = re.compile(r'"(?:\\.|[^"\\])*"|\'(?:\\.|[^\'\\])*\'|`[^`]*`|:[A-Za-z0-9_.]+|[A-Za-z_]\w*|\d[\w.]*|<--|-->|<-|->|\+\+|==|!=|\?\?|!\?|<=|>=|&&|\|\||//|=>|::|\.\.\.|<<|>>|\S')

def js_count(src):
    src = re.sub(r'/\*.*?\*/', lambda m: '\n' * m.group(0).count('\n'), src, flags=re.S)
    src = re.sub(r'(?<![:\\])//[^\n]*', '', src)
    lines = [l for l in src.split('\n') if l.strip()]
    return len(lines), len(J_TOK.findall('\n'.join(lines)))

IMPORT = re.compile(r'^(import [\w, ]+|val \w+ = import .*|val [\w, ]+ = \(\w+\.\w+(, \w+\.\w+)*\))\s*$', re.M)

def atm_count(src):
    src = re.sub(r';; \[trace\].*?;; \[/trace\]', '', src, flags=re.S)
    if not IMPORTS:
        src = IMPORT.sub('', src)
    src = re.sub(r'```.*?```', lambda m: 'NATIVE' + '\n' * m.group(0).count('\n'), src, flags=re.S)
    src = re.sub(r'(;;;+)\n.*?\n\1', lambda m: '\n' * m.group(0).count('\n'), src, flags=re.S)
    src = re.sub(r';;[^\n]*', '', src)
    lines = [l for l in src.split('\n') if l.strip()]
    return len(lines), len(A_TOK.findall('\n'.join(lines)))

args = sys.argv[1:]
IMPORTS = bool(args) and args[0] == '--imports'
if IMPORTS:
    args = args[1:]
L = T = 0
for f in args:
    src = open(f).read()
    l, t = js_count(src) if f.endswith('.js') else atm_count(src)
    L += l; T += t
print(L, T)
