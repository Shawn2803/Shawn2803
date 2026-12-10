#!/usr/bin/env python3
"""Extractor de cadenas localizables de OVERLOAD (sustituto de Xcode en Linux).

Recorre las fuentes Swift de cada target, localiza los literales que el
compilador trataria como LocalizedStringKey / String.LocalizationValue /
LocalizedStringResource, reconstruye la clave tal y como la genera Swift
(interpolaciones -> %lld / %@ / %lf ...) y escribe un String Catalog
(.xcstrings) por target mezclando las traducciones de translations_en.json.

Uso:
    python3 Tools/l10n/extract.py            # regenera los tres catalogos
    python3 Tools/l10n/extract.py --check    # no escribe, solo valida/informa
    python3 Tools/l10n/extract.py --report   # informe detallado por stdout
    python3 Tools/l10n/extract.py --dump-missing  # JSON con claves sin traducir

Ficheros auxiliares (junto a este script):
    translations_en.json  { "clave es": "valor en" }  (clave = variante primaria)
    type_overrides.json   { "expresion interpolada": "%lld" | "%@" | "%lf" }
                          para resolver a mano tipos que la heuristica no deduce.
"""
from __future__ import annotations

import argparse
import json
import os
import re
import sys
from collections import Counter, OrderedDict, defaultdict

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, "..", ".."))

TARGETS = OrderedDict([
    ("app", {"src": "Overload", "out": "Overload/Resources/Localizable.xcstrings"}),
    ("widgets", {"src": "OverloadWidgets", "out": "OverloadWidgets/Localizable.xcstrings"}),
    ("watch", {"src": "OverloadWatch", "out": "OverloadWatch/Localizable.xcstrings"}),
])
# Solo para deducir tipos (no se extraen cadenas de aqui).
EXTRA_DECL_DIRS = ["Packages/OverloadKit/Sources"]

MASK = "\x01"

# ---------------------------------------------------------------------------
# APIs del sistema cuyo literal es localizable
# ---------------------------------------------------------------------------

# Inicializadores / funciones: primer argumento sin etiqueta.
SYS_FIRST_ARG = {
    "Text", "Label", "Button", "Toggle", "Picker", "Stepper", "TextField",
    "SecureField", "DatePicker", "Section", "Link", "Menu", "NavigationLink",
    "ShareLink", "ContentUnavailableView", "LabeledContent", "Gauge",
    "ProgressView", "LocalizedStringKey", "LocalizedStringResource", "Tab",
    "GroupBox", "DisclosureGroup", "ColorPicker", "PhotosPicker", "Slider",
    "ControlGroup", "TextEditor", "MultiDatePicker", "PasteButton",
    "NSLocalizedString", "TipKit", "AppShortcutPhrase", "IntentDescription",
    "TypeDisplayRepresentation", "DisplayRepresentation", "EditButton",
    "NavigationSplitView", "Window", "WindowGroup", "CommandMenu",
}
# Modificadores (.nombre("...")): primer argumento sin etiqueta.
SYS_MODIFIER_FIRST_ARG = {
    "navigationTitle", "navigationBarTitle", "navigationSubtitle", "alert",
    "confirmationDialog", "accessibilityLabel", "accessibilityHint",
    "accessibilityValue", "accessibilityInputLabels", "help",
    "configurationDisplayName", "description", "badge", "value",
    "chartXAxisLabel", "chartYAxisLabel", "accessibilityAction",
    "accessibilityCustomContent", "accessibilityRotor", "tabItem",
    "dialogSuggestedAction", "fileExporter", "navigationDocument",
    "presentedWindowToolbarStyle", "promptText", "accessibilityRepresentation",
    "accessibilityAdjustableAction", "appendLiteral__never",
}
# (llamada, etiqueta) localizables.
SYS_LABELED = {
    ("String", "localized"), ("AttributedString", "localized"),
    ("searchable", "prompt"), ("Text", "localized"),
    ("LocalizedStringResource", "stringLiteral"),
    ("LocalizedStringKey", "stringLiteral"),
    ("TextField", "prompt__never"),
    ("alert", "title"), ("Section", "header__never"),
    ("init", "localized"),
    ("accessibilityLabel", "label__never"),
    ("Tab", "title"),
    ("String.LocalizationValue", "stringLiteral"),
}
LOCALIZED_TYPES = {
    "LocalizedStringKey", "LocalizedStringResource", "String.LocalizationValue",
    "LocalizationValue",
}

# Etiquetas / llamadas cuyo literal String NUNCA es texto de interfaz.
NON_UI_LABELS = {
    "systemImage", "systemName", "named", "format", "forKey", "key", "id",
    "identifier", "kind", "suiteName", "withIdentifier", "name__img",
    "appGroup", "forResource", "withExtension", "separator", "of", "with",
    "hex", "bundleIdentifier", "category", "subsystem", "label__queue",
    "dateFormat", "specifier", "comment", "table", "url", "string",
    "symbol", "icon", "image", "imageName", "sfSymbol", "forInfoDictionaryKey",
    "ofType", "path", "pathExtension", "appendingPathComponent", "prefix",
    "suffix", "tag", "rawValue", "keyPath", "systemSymbol", "glyph",
    "localeIdentifier", "radix", "pattern", "activityType", "matching",
}
NON_UI_CALLEES = {
    "Image", "print", "debugPrint", "fatalError", "assertionFailure",
    "precondition", "preconditionFailure", "assert", "Logger", "URL",
    "NSPredicate", "UserDefaults", "Color", "UIImage", "Notification.Name",
    "DateFormatter", "Locale", "os_log", "NSError", "AppStorage",
    "SceneStorage", "Font", "UIColor", "Data", "CodingKeys", "TimeZone",
    "appendingPathComponent", "hasPrefix", "hasSuffix", "contains",
    "replacingOccurrences", "components", "joined", "setValue", "object",
    "string", "bool", "integer", "double", "removeObject", "set", "debug",
    "info", "error", "warning", "notice", "fault", "log", "trace",
    "localizedStandardContains", "range", "split", "init", "padding",
    "setLocalizedDateFormatFromTemplate", "dateFormat", "Calendar",
    "FetchDescriptor", "Predicate", "symbolEffect", "font", "custom",
    "matchedGeometryEffect", "coordinateSpace", "named", "accessibilityIdentifier",
    "Schema", "ModelConfiguration", "NSUbiquitousKeyValueStore", "DispatchQueue",
    "HKQuantityType", "HKObjectType", "Bundle", "NSClassFromString",
    "NSSelectorFromString", "addingPercentEncoding", "trimmingCharacters",
    "CharacterSet", "UTType", "Measurement", "NumberFormatter",
}

FORMAT_SPEC_RE = re.compile(
    r"%(?:(\d+)\$)?[-+ 0#']*(?:\d+|\*)?(?:\.(?:\d+|\*))?(?:hh|h|ll|l|q|L|z|t|j)?([@dDiuUxXoOfFeEgGcCsSpaA])"
)

# ---------------------------------------------------------------------------
# Lexer de Swift: comentarios y literales de cadena
# ---------------------------------------------------------------------------


class Literal:
    __slots__ = ("start", "end", "segments", "multiline", "raw", "line",
                 "file", "children", "has_error")

    def __init__(self):
        self.segments = []   # ("lit", str) | ("interp", expr_src)
        self.children = []   # literales dentro de interpolaciones
        self.multiline = False
        self.raw = 0
        self.has_error = False

    @property
    def has_interp(self):
        return any(k == "interp" for k, _ in self.segments)

    def plain_text(self):
        return "".join(v if k == "lit" else "\\(" + v + ")" for k, v in self.segments)


SIMPLE_ESC = {"n": "\n", "t": "\t", "r": "\r", "0": "\0", "\\": "\\",
              '"': '"', "'": "'"}


def _parse_string(text, i):
    """text[i] es el primer caracter del literal ('#' o '"'). Devuelve (Literal, fin)."""
    lit = Literal()
    lit.start = i
    n = len(text)
    hashes = 0
    while text[i] == "#":
        hashes += 1
        i += 1
    lit.raw = hashes
    multiline = text.startswith('"""', i)
    lit.multiline = multiline
    quote = '"""' if multiline else '"'
    i += len(quote)
    closer = quote + "#" * hashes
    esc = "\\" + "#" * hashes
    raw_parts = []  # ("lit", raw_text) | ("interp", expr) | ("esc", char) | ("cont", "")
    buf = []
    while i < n:
        if text.startswith(closer, i):
            break
        if text.startswith(esc, i):
            j = i + len(esc)
            c = text[j] if j < n else ""
            if c == "(":
                # interpolacion: buscar el parentesis de cierre
                depth = 1
                k = j + 1
                while k < n and depth:
                    ch = text[k]
                    if ch == '"' or (ch == "#" and re.match(r'#+"', text[k:k + 8])):
                        sub, k2 = _parse_string(text, k)
                        lit.children.append(sub)
                        k = k2
                        continue
                    if ch == "(":
                        depth += 1
                    elif ch == ")":
                        depth -= 1
                    k += 1
                if buf:
                    raw_parts.append(("lit", "".join(buf)))
                    buf = []
                raw_parts.append(("interp", text[j + 1:k - 1]))
                i = k
                continue
            if c in SIMPLE_ESC:
                if buf:
                    raw_parts.append(("lit", "".join(buf)))
                    buf = []
                raw_parts.append(("esc", SIMPLE_ESC[c]))
                i = j + 1
                continue
            if c == "u" and text[j + 1:j + 2] == "{":
                k = text.index("}", j)
                if buf:
                    raw_parts.append(("lit", "".join(buf)))
                    buf = []
                raw_parts.append(("esc", chr(int(text[j + 2:k], 16))))
                i = k + 1
                continue
            if multiline and c in " \t\n":
                # continuacion de linea: "\" + espacios + salto
                m = re.match(r"[ \t]*\n", text[j:])
                if m:
                    if buf:
                        raw_parts.append(("lit", "".join(buf)))
                        buf = []
                    raw_parts.append(("cont", ""))
                    i = j + m.end()
                    continue
            buf.append(text[i])
            i += 1
            continue
        if not multiline and text[i] == "\n":
            lit.has_error = True
            break
        buf.append(text[i])
        i += 1
    if buf:
        raw_parts.append(("lit", "".join(buf)))
    end = min(n, i + len(closer))
    lit.end = end

    if multiline:
        raw_parts = _strip_multiline(raw_parts)

    segs = []
    for kind, val in raw_parts:
        if kind == "interp":
            segs.append(("interp", val))
        elif kind == "cont":
            continue
        else:
            if segs and segs[-1][0] == "lit":
                segs[-1] = ("lit", segs[-1][1] + val)
            else:
                segs.append(("lit", val))
    lit.segments = segs
    return lit, end


def _strip_multiline(parts):
    """Aplica las reglas de Swift para literales \"\"\": quita el primer salto,
    el ultimo salto y la sangria marcada por el delimitador de cierre."""
    # Sangria = espacios tras el ultimo salto de linea del ultimo trozo literal.
    indent = ""
    if parts and parts[-1][0] == "lit":
        last = parts[-1][1]
        nl = last.rfind("\n")
        if nl >= 0 and last[nl + 1:].strip(" \t") == "":
            indent = last[nl + 1:]
            parts[-1] = ("lit", last[:nl])
        elif last.strip(" \t") == "" and len(parts) >= 2 and parts[-2][0] == "cont":
            indent = last
            parts[-1] = ("lit", "")
    out = []
    at_line_start = False
    first = True
    after_cont = False
    for kind, val in parts:
        if kind != "lit":
            out.append((kind, val))
            at_line_start = False
            after_cont = kind == "cont"
            first = False
            continue
        if first and val.startswith("\n"):
            val = val[1:]
            at_line_start = True
        elif first:
            at_line_start = True
        first = False
        lines = val.split("\n")
        new_lines = []
        for idx, line in enumerate(lines):
            starts_line = (idx > 0) or at_line_start or after_cont
            if starts_line and indent and line.startswith(indent):
                line = line[len(indent):]
            new_lines.append(line)
        out.append(("lit", "\n".join(new_lines)))
        at_line_start = False
        after_cont = False
    return out


def lex(text):
    """Devuelve (masked, literales de nivel superior). En `masked` los comentarios
    son espacios y el interior de cada literal es MASK (misma longitud)."""
    out = list(text)
    lits = []
    i = 0
    n = len(text)
    while i < n:
        c = text[i]
        if c == "/" and text.startswith("//", i):
            j = text.find("\n", i)
            if j < 0:
                j = n
            for k in range(i, j):
                out[k] = " "
            i = j
            continue
        if c == "/" and text.startswith("/*", i):
            depth = 1
            j = i + 2
            while j < n and depth:
                if text.startswith("/*", j):
                    depth += 1
                    j += 2
                elif text.startswith("*/", j):
                    depth -= 1
                    j += 2
                else:
                    j += 1
            for k in range(i, j):
                if out[k] != "\n":
                    out[k] = " "
            i = j
            continue
        if c == '"' or (c == "#" and re.match(r'#+"', text[i:i + 8])):
            lit, j = _parse_string(text, i)
            lits.append(lit)
            for k in range(i + 1, j - 1):
                out[k] = MASK
            out[i] = '"'
            out[j - 1] = '"'
            i = j
            continue
        i += 1
    return "".join(out), lits


# ---------------------------------------------------------------------------
# Indice de declaraciones (para deducir tipos y parametros localizables)
# ---------------------------------------------------------------------------

TYPE_RE = r"(?:\[[^\]=\n]+\]|[A-Za-z_][\w.]*(?:<[^>=\n]*>)?)[?!]?"
DECL_RE = re.compile(r"\b(let|var)\s+(\w+)\s*:\s*(" + TYPE_RE + r")")
UNTYPED_DECL_RE = re.compile(r"\b(?:(if|guard|while)\s+|,\s*)?(?:case\s+)?\b(let|var)\s+(\w+)\s*=\s*([^\n]+)")
FORIN_RE = re.compile(r"\bfor\s+(\w+)\s+in\s+([^{\n]+)\{")
CLOSURE_PARAMS_RE = re.compile(r"\{\s*(?:\[[^\]]*\]\s*)?\(([^(){}]*)\)\s*(?:->\s*[^\n{]*?)?\s*\bin\b")
TYPE_DECL_RE = re.compile(r"\b(struct|class|enum|actor|extension|protocol)\s+([\w.]+)([^{\n]*)\{")
FUNC_TAIL_RE = re.compile(r"\s*(?:async\s+)?(?:throws\s+|rethrows\s+)?(?:->\s*(" + TYPE_RE + r"|some\s+\w+(?:<[^>]*>)?|\([^\n{]*\))\s*)?(?:where[^{\n]*)?(\{)?")


def _match_paren(s, i, open_ch="(", close_ch=")"):
    depth = 0
    for k in range(i, len(s)):
        if s[k] == open_ch:
            depth += 1
        elif s[k] == close_ch:
            depth -= 1
            if depth == 0:
                return k
    return -1


def _trim_rhs(rhs, stop_at_brace=True):
    """Corta la expresion en la primera coma / llave / `else` de nivel superior."""
    depth = 0
    i = 0
    n = len(rhs)
    while i < n:
        ch = rhs[i]
        if ch in "([":
            depth += 1
        elif ch in ")]":
            depth -= 1
            if depth < 0:
                return rhs[:i].strip()
        elif ch == '"':
            j = rhs.find('"', i + 1)
            i = j if j > 0 else i
        elif depth == 0:
            if ch == "," or ch == ";" or (ch == "{" and stop_at_brace):
                return rhs[:i].strip()
            if rhs.startswith(" else", i):
                return rhs[:i].strip()
        i += 1
    return rhs.strip()


class Scopes:
    """Cadena de llaves abiertas en cada posicion de un fichero."""

    def __init__(self, masked):
        import bisect
        self._bisect = bisect
        self.positions = [0]
        self.chains = [()]
        stack = []
        for i, ch in enumerate(masked):
            if ch == "{":
                stack.append(i)
                self.positions.append(i + 1)
                self.chains.append(tuple(stack))
            elif ch == "}":
                if stack:
                    stack.pop()
                self.positions.append(i)
                self.chains.append(tuple(stack))

    def at(self, pos):
        k = self._bisect.bisect_right(self.positions, pos) - 1
        return self.chains[k]


class DeclIndex:
    def __init__(self):
        self.props = defaultdict(Counter)      # nombre -> Counter(tipo)  (global, por nombre)
        self.funcs = defaultdict(Counter)      # nombre -> Counter(tipo de retorno)
        self.file_decls = defaultdict(list)    # fichero -> [(pos, chain, nombre, tipo|None, rhs|None, modo)]
        self.scopes = {}                       # fichero -> Scopes
        self.type_braces = {}                  # fichero -> {pos llave: nombre de tipo}
        self.mprops = defaultdict(lambda: defaultdict(set))   # tipo -> miembro -> tipos
        self.mrhs = defaultdict(lambda: defaultdict(list))    # tipo -> miembro -> [(fichero, pos, rhs)]
        self.mfuncs = defaultdict(lambda: defaultdict(set))   # tipo -> funcion -> tipos de retorno
        self.raw_types = {}
        # llamada -> {"labels": {etiqueta: tipo}, "positional": {indice: tipo}}
        self.callables = defaultdict(lambda: {"labels": defaultdict(set), "positional": defaultdict(set)})

    def add_file(self, path, masked, collect_callables=True):
        scopes = Scopes(masked)
        self.scopes[path] = scopes
        tb = {}
        for m in TYPE_DECL_RE.finditer(masked):
            name = m.group(2).split(".")[-1]
            tb[m.end() - 1] = name
            inh = re.match(r"\s*:\s*([\w.]+)", m.group(3))
            if m.group(1) == "enum" and inh and inh.group(1) in ("Int", "String", "Double", "Int16", "Int32", "Int64"):
                self.raw_types[name] = inh.group(1)
        self.type_braces[path] = tb

        def owner(chain):
            return tb.get(chain[-1]) if chain else None

        decls = self.file_decls[path]
        for m in DECL_RE.finditer(masked):
            chain = scopes.at(m.start())
            t = m.group(3).strip()
            self.props[m.group(2)][t] += 1
            decls.append((m.start(), chain, m.group(2), t, None, "typed"))
            o = owner(chain)
            if o:
                self.mprops[o][m.group(2)].add(t)
        for m in UNTYPED_DECL_RE.finditer(masked):
            chain = scopes.at(m.start(2))
            line_start = masked.rfind("\n", 0, m.start(2)) + 1
            lead = masked[line_start:m.start(2)]
            optional_binding = bool(m.group(1)) or bool(re.search(r"\b(if|guard|while)\b", lead))
            rhs = _trim_rhs(m.group(4), stop_at_brace=optional_binding)
            decls.append((m.start(2), chain, m.group(3), None, rhs, "iflet" if optional_binding else "rhs"))
            o = owner(chain)
            if o and not optional_binding:
                self.mrhs[o][m.group(3)].append((path, m.start(2), rhs))
        for m in FORIN_RE.finditer(masked):
            chain = scopes.at(m.end())
            decls.append((m.end(), chain, m.group(1), None, m.group(2).strip(), "forin"))
        for m in CLOSURE_PARAMS_RE.finditer(masked):
            chain = scopes.at(m.end())
            for label, pname, ptype in self._split_params(m.group(1)):
                decls.append((m.end(), chain, pname, ptype, None, "typed"))
        # funciones e inicializadores
        for m in re.finditer(r"\b(func\s+(\w+)|init[?!]?)\s*(?:<[^>]*>)?\s*\(", masked):
            open_i = m.end() - 1
            close_i = _match_paren(masked, open_i)
            if close_i < 0:
                continue
            params = masked[open_i + 1:close_i]
            fname = m.group(2)
            tm = FUNC_TAIL_RE.match(masked, close_i + 1)
            ret = (tm.group(1) or "Void").strip() if tm else "Void"
            chain = scopes.at(m.start())
            plist = self._split_params(params)
            if tm and tm.group(2):
                body_pos = tm.end(2)
                body_chain = scopes.at(body_pos)
                for label, pname, ptype in plist:
                    decls.append((body_pos, body_chain, pname, ptype, None, "typed"))
            for label, pname, ptype in plist:
                self.props[pname][ptype] += 1
            if fname:
                self.funcs[fname][ret] += 1
                o = owner(chain)
                if o:
                    self.mfuncs[o][fname].add(ret)
                if collect_callables:
                    self._register(fname, plist)
            elif collect_callables:
                o = owner(chain)
                if o:
                    self._register(o, plist)
        # inicializador miembro a miembro de structs
        if collect_callables:
            for m in re.finditer(r"\bstruct\s+(\w+)[^{\n]*\{", masked):
                name = m.group(1)
                body_open = m.end() - 1
                body_close = _match_paren(masked, body_open, "{", "}")
                if body_close < 0:
                    continue
                body = masked[body_open + 1:body_close]
                depth = 0
                top = []
                for ch in body:
                    if ch == "{":
                        depth += 1
                        top.append(" ")
                    elif ch == "}":
                        depth -= 1
                        top.append(" ")
                    else:
                        top.append(ch if depth == 0 else ("\n" if ch == "\n" else " "))
                top = "".join(top)
                if re.search(r"\binit\s*\(", top):
                    continue  # ya registrado por su init explicito
                plist = []
                for line in top.split("\n"):
                    if re.search(r"@(Environment|State|StateObject|FocusState|Namespace|Query|AppStorage|SceneStorage|EnvironmentObject|GestureState|ScaledMetric|AccessibilityFocusState)\b", line):
                        continue
                    if re.search(r"\b(static|private\s+let|private\s+var|fileprivate\s+let|fileprivate\s+var)\b", line):
                        continue
                    dm = re.search(r"\b(let|var)\s+(\w+)\s*:\s*(" + TYPE_RE + r"|\([^\n]*\)\s*->\s*[\w.]+)", line)
                    if not dm:
                        continue
                    if dm.group(1) == "let" and "=" in line[dm.end(3):]:
                        continue  # let con valor: no entra en el init
                    plist.append((dm.group(2), dm.group(2), dm.group(3).strip()))
                self._register(name, plist)

    @staticmethod
    def _split_params(params):
        out = []
        depth = 0
        cur = []
        parts = []
        for ch in params:
            if ch in "([{<":
                depth += 1
            elif ch in ")]}>":
                depth -= 1
            if ch == "," and depth == 0:
                parts.append("".join(cur))
                cur = []
            else:
                cur.append(ch)
        if "".join(cur).strip():
            parts.append("".join(cur))
        for p in parts:
            p = re.sub(r"@\w+(\([^)]*\))?\s*", "", p.strip())
            m = re.match(r"(\w+)(?:\s+(\w+))?\s*:\s*(.+?)(?:\s*=.*)?$", p, re.S)
            if not m:
                continue
            label = m.group(1)
            pname = m.group(2) or m.group(1)
            ptype = re.sub(r"^(inout|borrowing|consuming)\s+", "", m.group(3).strip())
            out.append((label, pname, ptype))
        return out

    def _register(self, name, plist):
        entry = self.callables[name]
        pos = 0
        for label, pname, ptype in plist:
            if label == "_":
                entry["positional"][pos].add(ptype)
            else:
                entry["labels"][label].add(ptype)
            pos += 1


# ---------------------------------------------------------------------------
# Deduccion de tipos de las interpolaciones
# ---------------------------------------------------------------------------

INT_TYPES = {"Int": "%lld", "Int64": "%lld", "UInt": "%llu", "UInt64": "%llu",
             "Int32": "%d", "Int16": "%d", "Int8": "%d", "UInt32": "%u",
             "UInt16": "%u", "UInt8": "%u"}
FLOAT_TYPES = {"Double": "%lf", "CGFloat": "%lf", "TimeInterval": "%lf",
               "Float": "%f", "CLLocationDegrees": "%lf"}
INT_MEMBERS = {"count", "hashValue", "underestimatedCount"}
STRING_MEMBERS = {"description", "localized", "localizedDescription", "uppercased",
                  "lowercased", "capitalized", "formatted", "debugDescription",
                  "localizedCapitalized", "localizedUppercase", "localizedLowercase",
                  "trimmingCharacters", "replacingOccurrences", "joined",
                  "absoluteString", "lastPathComponent", "localizedName",
                  "localizedString", "uuidString"}
SAME_TYPE_MEMBERS = {"rounded", "magnitude", "clamped"}


def strip_opt(t):
    t = t.strip()
    while t.endswith("?") or t.endswith("!"):
        t = t[:-1]
    if t.startswith("Optional<") and t.endswith(">"):
        t = t[9:-1]
    return t


def spec_for_type(t):
    t = strip_opt(t)
    if t in INT_TYPES:
        return INT_TYPES[t]
    if t in FLOAT_TYPES:
        return FLOAT_TYPES[t]
    if t in ("Void", ""):
        return None
    return "%@"


def _split_top(expr, seps):
    """Divide `expr` por el primer separador de nivel superior; None si no hay."""
    depth = 0
    i = 0
    n = len(expr)
    while i < n:
        ch = expr[i]
        if ch in "([{":
            depth += 1
        elif ch in ")]}":
            depth -= 1
        elif ch == '"':
            j = expr.find('"', i + 1)
            i = j if j > 0 else i
        elif depth == 0:
            for s in seps:
                if expr.startswith(s, i):
                    return expr[:i], s, expr[i + len(s):]
        i += 1
    return None


def _components(e):
    """Divide una cadena de miembros `a.b(c).d[0]` en componentes de nivel superior."""
    comps = []
    depth = 0
    cur = []
    i = 0
    while i < len(e):
        ch = e[i]
        if ch in "([{":
            depth += 1
        elif ch in ")]}":
            depth -= 1
        elif ch == '"':
            j = e.find('"', i + 1)
            if j > 0:
                cur.append(e[i:j + 1])
                i = j + 1
                continue
        if ch == "." and depth == 0 and not (i + 1 < len(e) and e[i + 1] == ".") and not (i > 0 and e[i - 1] == "."):
            comps.append("".join(cur))
            cur = []
        else:
            cur.append(ch)
        i += 1
    comps.append("".join(cur))
    return comps


class TypeInferer:
    def __init__(self, index, overrides):
        self.index = index
        self.overrides = overrides
        self.ambiguous_log = []
        self.resolved_log = []

    def specs(self, expr, path, pos):
        """Lista de especificadores posibles para la interpolacion."""
        src = expr.strip()
        for k in (path + "::" + src, src):
            if k in self.overrides:
                v = self.overrides[k]
                return v if isinstance(v, list) else [v]
        # \(x, specifier: "%.1f") / \(x, format: ...) / \(date, style: ...)
        top = _split_top(src, [","])
        if top:
            rest = top[2].strip()
            m = re.match(r'specifier\s*:\s*"([^"]*)"', rest)
            if m:
                return [m.group(1)]
            return ["%@"]
        t = self.infer(src, path, pos, 0)
        spec = spec_for_type(t) if t else None
        if spec is None:
            self.ambiguous_log.append((path, src))
            return ["%lld", "%@"]
        self.resolved_log.append((path, src, t, spec))
        return [spec]

    # -- tipos ------------------------------------------------------------

    def infer(self, expr, path, pos, depth):
        e = expr.strip()
        if depth > 10 or not e:
            return None
        while e.startswith("(") and _match_paren(e, 0) == len(e) - 1:
            e = e[1:-1].strip()
        if re.fullmatch(r"-?\d[\d_]*", e):
            return "Int"
        if re.fullmatch(r"-?\d[\d_]*\.\d+(e-?\d+)?", e):
            return "Double"
        if e.startswith('"') and e.endswith('"'):
            return "String"
        if e in ("true", "false"):
            return "Bool"
        t = _split_top(e, [" ? "])
        if t:
            branches = _split_top(t[2], [" : "])
            if branches:
                a = self.infer(branches[0], path, pos, depth + 1)
                b = self.infer(branches[2], path, pos, depth + 1)
                return a or b
        t = _split_top(e, [" ?? "])
        if t:
            b = self.infer(t[2], path, pos, depth + 1)
            if b:
                return b
            a = self.infer(t[0], path, pos, depth + 1)
            return strip_opt(a) if a else None
        if ".." in e and _split_top(e, ["..<", "..."]):
            return "Range<Int>"
        for ops in ([" + ", " - "], [" * ", " / ", " % "]):
            t = _split_top(e, ops)
            if t and t[0].strip():
                a = self.infer(t[0], path, pos, depth + 1)
                b = self.infer(t[2], path, pos, depth + 1)
                if (a and strip_opt(a) in FLOAT_TYPES) or (b and strip_opt(b) in FLOAT_TYPES):
                    return "Double"
                return a or b
        if e.startswith("-") or e.startswith("!"):
            return self.infer(e[1:], path, pos, depth + 1)
        if e.startswith("try? ") or e.startswith("try! ") or e.startswith("try ") or e.startswith("await "):
            return self.infer(e.split(" ", 1)[1], path, pos, depth + 1)
        e = e.rstrip("!")
        comps = _components(e)
        cur = None
        known = True
        for idx, comp in enumerate(comps):
            comp = comp.strip()
            m = re.match(r"^([A-Za-z_$]\w*)?\s*([?!]?)\s*(.*)$", comp, re.S)
            name = m.group(1) or ""
            rest = (m.group(3) or "").strip()
            is_call = rest.startswith("(")
            subscripts = rest.count("[") if (rest.startswith("[") or (is_call and rest.endswith("]"))) else 0
            is_last = idx == len(comps) - 1
            if idx == 0:
                cur = self._first(name, is_call, rest, path, pos, depth)
            else:
                cur = self._member(cur, name, is_call, rest, path, pos, depth, is_last)
            if cur is not None and subscripts:
                base = strip_opt(cur)
                if base.startswith("[") and base.endswith("]") and ":" not in base:
                    cur = base[1:-1]
                elif base.startswith("[") and ":" in base:
                    cur = base[1:-1].split(":", 1)[1].strip() + "?"
                else:
                    cur = None
        return cur

    def _first(self, name, is_call, rest, path, pos, depth):
        if not name:
            return None
        if is_call:
            if name in INT_TYPES or name in FLOAT_TYPES or name in ("String", "Bool"):
                return name
            if name in ("abs", "min", "max"):
                args = rest[1:_match_paren(rest, 0)]
                first = _split_top(args, [","])
                a = self.infer(first[0] if first else args, path, pos, depth + 1)
                if a:
                    return a
                return self.infer(first[2], path, pos, depth + 1) if first else None
            if name[0].isupper():
                return name
            return self._func_return(self._enclosing_types(path, pos), name)
        if name == "self":
            types = self._enclosing_types(path, pos)
            return types[0] if types else None
        if name[0].isupper():
            return "meta:" + name
        return self._lookup_local(name, path, pos, depth)

    def _member(self, cur, name, is_call, rest, path, pos, depth, is_last):
        if not name:
            return None
        base = strip_opt(cur) if cur else None
        if is_call:
            if name in STRING_MEMBERS:
                return "String"
            if name in SAME_TYPE_MEMBERS:
                return base
            if base:
                tname = base[5:] if base.startswith("meta:") else base
                rets = self.index.mfuncs.get(tname, {}).get(name)
                if rets and len(rets) == 1:
                    return next(iter(rets))
                if base.startswith("meta:") and name == "init":
                    return tname
            return self._unique(self.index.funcs.get(name))
        if name in INT_MEMBERS:
            return "Int"
        if name in STRING_MEMBERS:
            return "String"
        if base:
            tname = base[5:] if base.startswith("meta:") else base
            if name == "rawValue" and tname in self.index.raw_types:
                return self.index.raw_types[tname]
            if name in ("first", "last") and tname.startswith("[") and ":" not in tname:
                return tname[1:-1] + "?"
            r = self._member_prop(tname, name, depth)
            if r:
                return r
        if name in ("first", "last", "rawValue", "value", "id"):
            return None
        return self._unique(self.index.props.get(name))

    def _member_prop(self, tname, name, depth):
        types = self.index.mprops.get(tname, {}).get(name)
        if types and len(types) == 1:
            return next(iter(types))
        if types:
            return None
        for (p, dpos, rhs) in self.index.mrhs.get(tname, {}).get(name, ()):
            r = self.infer(rhs, p, dpos, depth + 1)
            if r:
                return r
        return None

    @staticmethod
    def _unique(counter):
        """Tipo unico (por especificador) entre todas las declaraciones con ese nombre."""
        if not counter:
            return None
        by_spec = defaultdict(list)
        for t in counter:
            by_spec[spec_for_type(t)].append(t)
        by_spec.pop(None, None)
        if len(by_spec) == 1:
            return next(iter(by_spec.values()))[0]
        return None

    def _enclosing_types(self, path, pos):
        chain = self.index.scopes[path].at(pos)
        tb = self.index.type_braces[path]
        return [tb[b] for b in reversed(chain) if b in tb]

    def _func_return(self, types, name):
        for t in types:
            rets = self.index.mfuncs.get(t, {}).get(name)
            if rets and len(rets) == 1:
                return next(iter(rets))
        return self._unique(self.index.funcs.get(name))

    def _lookup_local(self, name, path, pos, depth):
        chain = self.index.scopes[path].at(pos)
        tb = self.index.type_braces[path]
        best = None
        for d in self.index.file_decls.get(path, ()):
            dpos, dchain, dname, dtype, rhs, mode = d
            if dname != name:
                continue
            if len(dchain) > len(chain) or chain[:len(dchain)] != dchain:
                continue
            member_level = (not dchain) or (dchain[-1] in tb)
            if not member_level and dpos > pos:
                continue
            rank = (len(dchain), dpos)
            if best is None or rank > best[0]:
                best = (rank, d)
        if best is not None:
            dpos, dchain, dname, dtype, rhs, mode = best[1]
            if dtype:
                return dtype
            if rhs and rhs.strip() != name:
                r = self.infer(rhs, path, max(dpos - 1, 0), depth + 1)
                if r:
                    if mode == "iflet":
                        return strip_opt(r)
                    if mode == "forin":
                        b = strip_opt(r)
                        if b.startswith("Range") or b.startswith("ClosedRange"):
                            return "Int"
                        if b.startswith("[") and b.endswith("]") and ":" not in b:
                            return b[1:-1]
                        return None
                    return r
            return None
        # miembro implicito de un tipo declarado en otro fichero (extension)
        for t in self._enclosing_types(path, pos):
            r = self._member_prop(t, name, depth)
            if r:
                return r
        return None


# ---------------------------------------------------------------------------
# Contexto de cada literal
# ---------------------------------------------------------------------------


class Context:
    __slots__ = ("kind", "callee", "label", "arg_index", "is_modifier", "ternary",
                 "decl_type", "reason")

    def __init__(self, kind, **kw):
        self.kind = kind          # "call" | "other" | "concat" | "expr"
        self.callee = kw.get("callee")
        self.label = kw.get("label")
        self.arg_index = kw.get("arg_index", 0)
        self.is_modifier = kw.get("is_modifier", False)
        self.ternary = kw.get("ternary", False)
        self.decl_type = kw.get("decl_type")
        self.reason = kw.get("reason", "")


def _prev_nonspace(s, i):
    i -= 1
    while i >= 0 and s[i] in " \t\n\r":
        i -= 1
    return i


def _next_nonspace(s, i):
    n = len(s)
    while i < n and s[i] in " \t\n\r":
        i += 1
    return i


def _walk_back(masked, pos):
    """Desde `pos` hacia atras: (indice del delimitador de apertura, inicio del
    argumento, numero de comas de nivel 0)."""
    depth = 0
    commas = 0
    arg_start = None
    i = pos - 1
    while i >= 0:
        c = masked[i]
        if c in ")]}":
            depth += 1
        elif c in "([{":
            if depth == 0:
                return i, (arg_start if arg_start is not None else i), commas
            depth -= 1
        elif c == "," and depth == 0:
            commas += 1
            if arg_start is None:
                arg_start = i
        i -= 1
    return -1, (arg_start if arg_start is not None else -1), commas


def _decl_type_for(masked, pos):
    """Tipo declarado que recibe el literal cuando no es argumento de una llamada:
    `let x: T = "..."`, `var x: T { "..." }`, `func f() -> T { ... return "..." }`."""
    line_start = masked.rfind("\n", 0, pos) + 1
    prefix = masked[line_start:pos]
    m = re.search(r"\b(?:let|var)\s+\w+\s*:\s*(" + TYPE_RE + r")\s*=\s*(?:[^=]*[?:]\s*)?$", prefix)
    if m:
        return m.group(1)
    i = pos
    hops = 0
    while hops < 12:
        hops += 1
        open_i, _, _ = _walk_back(masked, i)
        if open_i < 0:
            return None
        if masked[open_i] != "{":
            i = open_i
            continue
        ls = masked.rfind("\n", 0, open_i) + 1
        header = masked[ls:open_i].strip()
        h = re.sub(r"^(\}\s*)", "", header)
        h = re.sub(r"^(@\w+(\([^)]*\))?\s+|public\s+|private\s+|fileprivate\s+|internal\s+|static\s+|nonisolated\s+|override\s+|final\s+|mutating\s+|class\s+(?=func|var))*", "", h)
        if re.match(r"(switch|if|else|for|while|do|guard|case|default|catch|get|return\s+switch|return\s+if)\b", h) or h == "":
            i = open_i
            continue
        m = re.match(r"(?:var|let)\s+\w+\s*:\s*(" + TYPE_RE + r"|some\s+\w+)\s*$", h)
        if m:
            return m.group(1)
        if re.search(r"\bfunc\b", h) or h.startswith(")") or "->" in h:
            # firma (quiza en varias lineas)
            back = masked[max(0, open_i - 600):open_i]
            k = back.rfind("func ")
            sig = back[k:] if k >= 0 else h
            m = re.search(r"->\s*(" + TYPE_RE + r"|some\s+\w+)\s*(?:where[^{]*)?$", sig.strip())
            return m.group(1) if m else "Void"
        return None
    return None


def classify(masked, lit):
    s, e = lit.start, lit.end
    nxt = _next_nonspace(masked, e)
    after = masked[nxt] if nxt < len(masked) else ""
    after2 = masked[nxt:nxt + 2]
    prv = _prev_nonspace(masked, s)
    before = masked[prv] if prv >= 0 else ""
    if after == "+" or before == "+":
        if after2 != "+=" or before == "+":
            return Context("concat")
    if after == "." and masked[nxt:nxt + 2] != "..":
        return Context("expr", reason="member")
    if after2 in ("==", "!=", "??") or masked[max(0, prv - 1):prv + 1] in ("==", "!=", "??"):
        return Context("expr", reason="compare")

    pos = s
    ternary = False
    for _ in range(4):
        open_i, arg_start, commas = _walk_back(masked, pos)
        if open_i < 0 or masked[open_i] != "(":
            return Context("other", decl_type=_decl_type_for(masked, s), ternary=ternary)
        prefix = masked[arg_start + 1:pos]
        m = re.match(r"\s*(?:([A-Za-z_]\w*)\s*:(?!:))?\s*(.*)$", prefix, re.S)
        label = m.group(1)
        rest = m.group(2).strip()
        # Un `cond ? "a" : "b"` cuyo primer token parece etiqueta
        if label and re.match(r"^\s*\w+\s*:", prefix) and rest and not (rest.endswith("?") or rest.endswith(":")):
            pass
        if rest:
            if (rest.endswith("?") or rest.endswith(":")) and "?" in prefix:
                ternary = True
            else:
                return Context("expr", reason="nested")
        callee_m = re.search(r"(\.?[A-Za-z_][\w.]*)\s*$", masked[:open_i])
        if not callee_m:
            # parentesis de agrupacion: subir un nivel
            pos = open_i
            continue
        callee = callee_m.group(1)
        is_mod = callee.startswith(".")
        name = callee.lstrip(".")
        if is_mod:
            pb = _prev_nonspace(masked, callee_m.start(1))
            implicit = pb < 0 or not (masked[pb].isalnum() or masked[pb] in "_)]}?!\"")
        else:
            implicit = False
        if not is_mod and "." in name:
            head, tail = name.rsplit(".", 1)
            # Foo.bar("x") -> funcion estatica `bar`; SwiftUI.Text("x") -> Text
            if tail[0].islower():
                # x.navigationTitle("…") tras salto de linea ya empieza por "."
                is_mod = True
                name = tail
            else:
                name = tail
        ctx = Context("call", callee=name, label=label, arg_index=commas,
                      is_modifier=is_mod, ternary=ternary)
        ctx.reason = "implicit" if implicit else ""
        return ctx
    return Context("other", decl_type=_decl_type_for(masked, s), ternary=ternary)


# ---------------------------------------------------------------------------
# Extraccion
# ---------------------------------------------------------------------------


def has_letters(s):
    return any(ch.isalpha() for ch in s)


SPANISH_HINT_RE = re.compile(r"[áéíóúñ¿¡ÁÉÍÓÚÑ]|\s")


def looks_like_ui_text(text):
    """Heuristica para el informe "No localizado": texto natural, no identificador."""
    t = FORMAT_SPEC_RE.sub("", text)
    t = re.sub(r"\\\([^)]*\)", "", t)
    if not any(ch.isalpha() for ch in t):
        return False
    letters = re.sub(r"[^A-Za-zÁÉÍÓÚÜÑáéíóúüñ]", "", t)
    if len(letters) < 2:
        return False
    if re.fullmatch(r"[a-z0-9_.\-/:#]+", t.strip()) and not re.search(r"[áéíóúñ]", t):
        return False  # identificador / clave / simbolo SF
    if re.fullmatch(r"[A-Za-z0-9]+([A-Z][a-z0-9]+)+", t.strip()):
        return False  # camelCase
    return True


class Occurrence:
    __slots__ = ("file", "line", "keys", "context", "text")


class Extractor:
    def __init__(self, overrides):
        self.index = DeclIndex()
        self.inferer = TypeInferer(self.index, overrides)
        self.sources = {}  # target -> [(relpath, text, masked, lits)]

    def load(self):
        for tname, cfg in TARGETS.items():
            files = []
            base = os.path.join(ROOT, cfg["src"])
            for dp, dn, fn in os.walk(base):
                dn.sort()
                for f in sorted(fn):
                    if f.endswith(".swift"):
                        p = os.path.join(dp, f)
                        rel = os.path.relpath(p, ROOT)
                        text = open(p, encoding="utf-8").read()
                        masked, lits = lex(text)
                        files.append((rel, text, masked, lits))
                        self.index.add_file(rel, masked, collect_callables=True)
            self.sources[tname] = files
        for d in EXTRA_DECL_DIRS:
            base = os.path.join(ROOT, d)
            for dp, dn, fn in os.walk(base):
                for f in sorted(fn):
                    if f.endswith(".swift"):
                        p = os.path.join(dp, f)
                        text = open(p, encoding="utf-8").read()
                        masked, _ = lex(text)
                        self.index.add_file(os.path.relpath(p, ROOT), masked, collect_callables=False)

    # -- decision ---------------------------------------------------------

    def _custom_param_types(self, ctx):
        entry = self.index.callables.get(ctx.callee)
        if not entry:
            return set()
        if ctx.label:
            return set(entry["labels"].get(ctx.label, ()))
        return set(entry["positional"].get(ctx.arg_index, ()))

    def is_localizable(self, ctx):
        """-> (bool, motivo)"""
        if ctx.kind == "other":
            t = (ctx.decl_type or "").rstrip("?")
            if t in LOCALIZED_TYPES or t in ("[LocalizedStringKey]", "[LocalizedStringResource]"):
                return True, "typed"
            return False, "other"
        if ctx.kind != "call":
            return False, ctx.kind
        name = ctx.callee
        if name == "value":
            # Charts: `.value("Etiqueta", dato)` (PlottableValue) -> LocalizedStringKey.
            # Solo como miembro implicito; `Tipo.value(...)` es una funcion propia.
            if ctx.reason == "implicit" and ctx.label is None and ctx.arg_index == 0:
                return True, "chart"
            return False, "call"
        custom = self._custom_param_types(ctx)
        if custom:
            stripped = {t.rstrip("?") for t in custom}
            if stripped & LOCALIZED_TYPES:
                return True, "custom"
            return False, "custom-string"
        if ctx.label is None and ctx.arg_index == 0:
            if ctx.is_modifier and name in SYS_MODIFIER_FIRST_ARG:
                return True, "modifier"
            if not ctx.is_modifier and name in SYS_FIRST_ARG:
                return True, "init"
            if ctx.is_modifier and name in SYS_FIRST_ARG:
                return True, "init"
        if ctx.label is not None and (name, ctx.label) in SYS_LABELED:
            return True, "labeled"
        return False, "call"

    # -- claves -----------------------------------------------------------

    def keys_for(self, lit, path):
        """Lista de (clave, [especificadores]) - la primera es la primaria."""
        has_interp = lit.has_interp
        parts = []   # str | list[str] (alternativas)
        for kind, val in lit.segments:
            if kind == "lit":
                parts.append(val.replace("%", "%%") if has_interp else val)
            else:
                parts.append(self.inferer.specs(val, path, lit.start))
        variants = [""]
        for p in parts:
            if isinstance(p, str):
                variants = [v + p for v in variants]
            else:
                variants = [v + alt for v in variants for alt in p]
        seen = []
        for v in variants:
            if v not in seen:
                seen.append(v)
        return seen

    def run(self):
        result = OrderedDict()
        for tname, files in self.sources.items():
            entries = OrderedDict()   # clave primaria -> {"variants": [...], "occ": [...]}
            not_localized = []        # (file, line, literal, callee/label)
            concats = []
            other_spanish = []
            for rel, text, masked, lits in files:
                line_of = _line_index(text)

                def visit(lit, masked_ctx, top):
                    ctx = classify(masked_ctx, lit) if top else None
                    ok, why = self.is_localizable(ctx) if ctx else (False, "nested")
                    line = line_of(lit.start)
                    src = lit.plain_text()
                    if ok:
                        keys = self.keys_for(lit, rel)
                        primary = keys[0]
                        if has_letters(FORMAT_SPEC_RE.sub("", primary)):
                            ent = entries.setdefault(primary, {"variants": [], "occ": []})
                            for k in keys[1:]:
                                if k not in ent["variants"]:
                                    ent["variants"].append(k)
                            ent["occ"].append("%s:%d" % (rel, line))
                    elif ctx is not None:
                        if ctx.kind == "concat" and looks_like_ui_text(src):
                            concats.append((rel, line, src))
                        elif why == "custom-string" and looks_like_ui_text(src):
                            lbl = ctx.callee + ("(" + ctx.label + ":)" if ctx.label else "(_:)")
                            if not any(ch.islower() for ch in re.sub(r"\\\([^)]*\)", "", src)):
                                lbl += " · sigla/ingles fijo"
                            not_localized.append((rel, line, src, lbl))
                        elif looks_like_ui_text(src) and SPANISH_HINT_RE.search(src):
                            if ctx.kind == "call" and (ctx.label in NON_UI_LABELS or ctx.callee in NON_UI_CALLEES):
                                pass
                            else:
                                where = ctx.kind
                                if ctx.kind == "call":
                                    where = ctx.callee + ("(" + ctx.label + ":)" if ctx.label else "(_:)")
                                elif ctx.decl_type:
                                    where = "-> " + ctx.decl_type
                                other_spanish.append((rel, line, src, where))

                for lit in lits:
                    visit(lit, masked, True)
                    # literales dentro de interpolaciones: p.ej. \(String(localized: "x"))
                    stack = list(lit.children)
                    while stack:
                        child = stack.pop()
                        stack.extend(child.children)
                        # contexto: se analiza sobre el texto original sin enmascarar
                        # el literal padre (lexer local sobre la expresion)
                        sub_masked = _mask_except(text, child)
                        ctx = classify(sub_masked, child)
                        ok, why = self.is_localizable(ctx)
                        if ok:
                            keys = self.keys_for(child, rel)
                            if has_letters(FORMAT_SPEC_RE.sub("", keys[0])):
                                ent = entries.setdefault(keys[0], {"variants": [], "occ": []})
                                for k in keys[1:]:
                                    if k not in ent["variants"]:
                                        ent["variants"].append(k)
                                ent["occ"].append("%s:%d" % (rel, line_of(child.start)))
            result[tname] = {"entries": entries, "not_localized": not_localized,
                             "concats": concats, "other": other_spanish}
        return result


def _mask_except(text, child):
    """Enmascara solo el interior del literal hijo (el resto del texto original
    sirve de contexto: esta dentro de una interpolacion)."""
    return text[:child.start + 1] + MASK * (child.end - child.start - 2) + text[child.end - 1:]


def _line_index(text):
    starts = [0]
    for m in re.finditer("\n", text):
        starts.append(m.end())
    import bisect

    def line_of(pos):
        return bisect.bisect_right(starts, pos)
    return line_of


# ---------------------------------------------------------------------------
# Traducciones, validacion y salida
# ---------------------------------------------------------------------------


def spec_multiset(s):
    """Multiconjunto de especificadores (normalizados, sin posicion)."""
    out = Counter()
    for m in FORMAT_SPEC_RE.finditer(s.replace("%%", "")):
        out[_norm_spec(m.group(0))] += 1
    return out


def _norm_spec(spec):
    return re.sub(r"^%\d+\$", "%", spec)


def derive_variant_value(primary_key, variant_key, value):
    """Traduccion de una variante de tipo ambiguo a partir de la primaria:
    sustituye el n-esimo especificador por el de la variante."""
    pk = [m.group(0) for m in FORMAT_SPEC_RE.finditer(primary_key.replace("%%", "\x02\x02"))]
    vk = [m.group(0) for m in FORMAT_SPEC_RE.finditer(variant_key.replace("%%", "\x02\x02"))]
    if len(pk) != len(vk):
        return None
    counter = [0]

    def repl(m):
        if m.group(1):
            idx = int(m.group(1)) - 1
        else:
            idx = counter[0]
            counter[0] += 1
        if idx >= len(vk):
            return m.group(0)
        new = vk[idx]
        if m.group(1):
            return "%" + m.group(1) + "$" + new[1:]
        return new
    protected = value.replace("%%", "\x02\x02")
    return FORMAT_SPEC_RE.sub(repl, protected).replace("\x02\x02", "%%")


def build_catalog(entries, translations):
    strings = OrderedDict()
    missing = []
    dup_count = 0
    for key in sorted(entries.keys(), key=lambda k: (k.lower(), k)):
        ent = entries[key]
        value = translations.get(key)
        if value is None or value == "":
            missing.append(key)
            continue
        strings[key] = value
        for vk in ent["variants"]:
            dup_count += 1
            vv = translations.get(vk) or derive_variant_value(key, vk, value)
            if vv is None:
                missing.append(vk)
            else:
                strings[vk] = vv
    catalog = OrderedDict([("sourceLanguage", "es"), ("strings", OrderedDict()), ("version", "1.0")])
    for k in sorted(strings.keys(), key=lambda k: (k.lower(), k)):
        catalog["strings"][k] = {"localizations": {"en": {"stringUnit": {"state": "translated", "value": strings[k]}}}}
    return catalog, missing, dup_count


def validate_catalog(path):
    errors = []
    data = json.load(open(path, encoding="utf-8"))
    if data.get("sourceLanguage") != "es":
        errors.append("sourceLanguage != es")
    for key, body in data["strings"].items():
        try:
            val = body["localizations"]["en"]["stringUnit"]["value"]
        except (KeyError, TypeError):
            errors.append("sin valor en: %r" % key)
            continue
        if not isinstance(val, str) or not val.strip():
            errors.append("valor vacio: %r" % key)
            continue
        ks = spec_multiset(key)
        if ks:
            if spec_multiset(val) != ks:
                errors.append("especificadores distintos: %r -> %r" % (key, val))
            # posiciones validas
            positions = [int(m.group(1)) for m in FORMAT_SPEC_RE.finditer(val.replace("%%", "")) if m.group(1)]
            total = sum(ks.values())
            plain = sum(1 for m in FORMAT_SPEC_RE.finditer(val.replace("%%", "")) if not m.group(1))
            if positions and plain:
                errors.append("mezcla posicional/no posicional: %r -> %r" % (key, val))
            if positions and sorted(positions) != list(range(1, total + 1)):
                errors.append("posiciones invalidas: %r -> %r" % (key, val))
            if positions:
                key_specs = [_norm_spec(m.group(0)) for m in FORMAT_SPEC_RE.finditer(key.replace("%%", ""))]
                for m in FORMAT_SPEC_RE.finditer(val.replace("%%", "")):
                    if _norm_spec(m.group(0)) != key_specs[int(m.group(1)) - 1]:
                        errors.append("tipo posicional distinto: %r -> %r" % (key, val))
            if re.search(r"%(?![%\d@a-zA-Z$.+\- #'])", val):
                errors.append("%% suelto en valor con formato: %r -> %r" % (key, val))
    return len(data["strings"]), errors


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--check", action="store_true", help="no escribe los catalogos")
    ap.add_argument("--report", action="store_true", help="informe detallado")
    ap.add_argument("--dump-missing", action="store_true")
    ap.add_argument("--dump-keys", action="store_true")
    ap.add_argument("--cap", type=int, default=60)
    args = ap.parse_args()

    tr_path = os.path.join(HERE, "translations_en.json")
    translations = json.load(open(tr_path, encoding="utf-8")) if os.path.exists(tr_path) else {}
    ov_path = os.path.join(HERE, "type_overrides.json")
    overrides = json.load(open(ov_path, encoding="utf-8")) if os.path.exists(ov_path) else {}

    ex = Extractor(overrides)
    ex.load()
    res = ex.run()

    if args.dump_keys:
        out = OrderedDict()
        for t, r in res.items():
            for k, ent in r["entries"].items():
                out.setdefault(k, {"variants": ent["variants"], "occ": []})["occ"].extend(ent["occ"])
        json.dump(out, sys.stdout, ensure_ascii=False, indent=1)
        return 0

    all_missing = OrderedDict()
    status = 0
    used = set()
    for tname, cfg in TARGETS.items():
        r = res[tname]
        catalog, missing, dups = build_catalog(r["entries"], translations)
        used.update(r["entries"].keys())
        for k in missing:
            all_missing.setdefault(k, r["entries"].get(k, {"occ": []})["occ"][:2])
        out_path = os.path.join(ROOT, cfg["out"])
        if not args.check and not args.dump_missing:
            os.makedirs(os.path.dirname(out_path), exist_ok=True)
            with open(out_path, "w", encoding="utf-8") as fh:
                json.dump(catalog, fh, ensure_ascii=False, indent=2, separators=(",", " : "))
                fh.write("\n")
        n, errors = (len(catalog["strings"]), [])
        if not args.check and not args.dump_missing:
            n, errors = validate_catalog(out_path)
        if not args.dump_missing:
            print("[%s] %s: %d claves (%d primarias, %d duplicados por tipo ambiguo), %d sin traducir, %d errores"
                  % (tname, cfg["out"], n, len(r["entries"]), dups, len(missing), len(errors)))
            for e in errors[:40]:
                print("   ERROR " + e)
        if missing or errors:
            status = 1

    if args.dump_missing:
        json.dump(all_missing, sys.stdout, ensure_ascii=False, indent=1)
        return status

    stale = [k for k in translations if k not in used and not any(
        k in res[t]["entries"][p]["variants"] for t in res for p in res[t]["entries"])]
    if stale:
        print("Traducciones sin uso en translations_en.json: %d" % len(stale))
        if args.report:
            for k in stale:
                print("   " + repr(k))

    if args.report:
        amb = Counter(ex.inferer.ambiguous_log)
        print("\n== Interpolaciones de tipo ambiguo (%d expresiones) ==" % len(amb))
        for (p, e), c in sorted(amb.items()):
            print("   %s: \\(%s)" % (p, e))
        for title, field in (("No localizado (literal a parametro String de componente propio)", "not_localized"),
                             ("Concatenaciones con + (omitidas)", "concats"),
                             ("Otros literales en espanol fuera de contexto localizable", "other")):
            rows = [row for t in res for row in res[t][field]]
            print("\n== %s: %d ==" % (title, len(rows)))
            for row in rows[:args.cap]:
                extra = ("  [" + row[3] + "]") if len(row) > 3 else ""
                print("   %s:%d  %r%s" % (row[0], row[1], row[2], extra))
            if len(rows) > args.cap:
                print("   ... (%d mas)" % (len(rows) - args.cap))
    return status


if __name__ == "__main__":
    sys.exit(main())
