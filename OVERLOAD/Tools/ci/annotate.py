#!/usr/bin/env python3
"""Convierte los errores de un log de swift/xcodebuild en anotaciones de GitHub Actions.

Uso: annotate.py <log> <titulo>
Agrupa los errores únicos en bloques para que quepan en el límite de anotaciones por paso.
"""
import re
import sys

log_path, title = sys.argv[1], sys.argv[2]
with open(log_path, errors="replace") as handle:
    lines = handle.read().splitlines()

errors, seen = [], set()
pattern = re.compile(r"(error:|: fatal error|XCTAssert\w* failed|Test Case .* failed|\*\* .* FAILED \*\*|Testing failed|ld: |Undefined symbol|error build:)")
for line in lines:
    if "CoreData: " in line:  # ruido de ejecución del simulador, no errores de compilación ni de pruebas
        continue
    if pattern.search(line):
        short = re.sub(r"^.*/OVERLOAD/", "", line.strip())
        if short not in seen:
            seen.add(short)
            errors.append(short[:400])

summary = [l.strip() for l in lines if re.search(r"(Executed \d+ tests|\*\* \w+ SUCCEEDED \*\*|\*\* \w+ FAILED \*\*|Build complete|Test Suite 'All tests')", l)]

def emit(level, name, text):
    encoded = text.replace("%", "%25").replace("\r", "").replace("\n", "%0A")
    print(f"::{level} title={name}::{encoded}")

if summary:
    emit("notice", f"{title}-summary", "\n".join(summary[-6:]))

chunks, current = [], ""
for err in errors:
    if len(current) + len(err) + 1 > 3500:
        chunks.append(current)
        current = ""
    current += err + "\n"
if current:
    chunks.append(current)
for index, chunk in enumerate(chunks[:8]):
    emit("error", f"{title}-{index + 1}of{len(chunks)}", chunk)
if not errors and not summary:
    emit("warning", f"{title}-tail", "\n".join(lines[-25:]))
