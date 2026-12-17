#!/bin/bash
# Einfacher Linter für .java-Dateien.
# Nutzung: ./linter.sh <datei.java>

if [ $# -ne 1 ]; then
    echo "Nutzung: $0 <datei.java>" >&2
    exit 1
fi

FILE=$1

if [ ! -f "$FILE" ]; then
    echo "Fehler: Datei '$FILE' wurde nicht gefunden." >&2
    exit 1
fi

case "$FILE" in
    *.java) ;;
    *)
        echo "Fehler: '$FILE' ist keine .java-Datei." >&2
        exit 1
        ;;
esac

# (I) Anzahl der Zeilen (awk zählt auch eine letzte Zeile ohne Zeilenumbruch)
LINES=$(awk 'END { print NR }' "$FILE")

# (II) Anzahl der Methoden:
# Kommentarzeilen und Zeilenendkommentare entfernen, Zeilen finden, die wie "Modifier Rückgabetyp name(...)" aussehen
# (Konstruktoren haben keinen Rückgabetyp und werden daher nicht mitgezählt).
METHODS=$(grep -Ev '^[[:space:]]*(//|\*|/\*)' "$FILE" \
    | sed -E 's://.*$::' \
    | grep -E '\)[[:space:]]*(throws[[:space:]]+[A-Za-z0-9_., ]+)?[[:space:]]*\{?[[:space:]]*$' \
    | grep -Ev '[;=]' \
    | sed -E 's/^[[:space:]]*((public|private|protected|static|final|abstract|synchronized|native|default)[[:space:]]+)*//' \
    | grep -E '^[A-Za-z_<][]A-Za-z0-9_<>,.?[ ]*[[:space:]]+[A-Za-z_][A-Za-z0-9_]*[[:space:]]*\(' \
    | grep -Ev '^(else|return|new|throw|case|do)[[:space:]]' \
    | wc -l)

# (III) Vorkommen von System.out.println (jedes Vorkommen zählt, auch mehrere pro Zeile)
PRINTLNS=$(grep -o 'System\.out\.println' "$FILE" | wc -l)

# (IV) Verstöße gegen Regel (2): Leerzeichen um =, +, -, *, /
# awk entfernt zuerst Kommentare sowie Inhalte von Strings, sucht dann Operatoren
# und prüft, ob links und rechts ein Leerzeichen steht.
VIOLATIONS=$(awk '
function isop(c) { return index("=+-*/<>!&|%", c) > 0 }
BEGIN { incomment = 0; count = 0 }
{
    line = $0; n = length(line); code = ""; instr = ""
    for (i = 1; i <= n; i++) {
        c = substr(line, i, 1); d = substr(line, i, 2)
        if (incomment) { if (d == "*/") { incomment = 0; i++ } continue }
        if (instr != "") {
            if (c == "\\") { i++; continue }
            if (c == instr) { instr = ""; code = code c }
            continue
        }
        if (d == "//") break
        if (d == "/*") { incomment = 1; i++; continue }
        if (c == "\"" || c == "\047") { instr = c; code = code c; continue }
        code = code c
    }
    if (code ~ /^[ \t]*(import|package)[ \t]/) next

    m = length(code); i = 1
    while (i <= m) {
        if (!isop(substr(code, i, 1))) { i++; continue }
        j = i
        while (j < m && isop(substr(code, j + 1, 1))) j++
        op = substr(code, i, j - i + 1)
        start = i; i = j + 1

        if (op !~ /[-=+*\/]/) continue            # z.B. Generics (<, >)
        if (op == "++" || op == "--" || op == "->") continue
        # Vorzeichen direkt hinter einem Operator (z.B. "=-1") gehört nicht zur Operation
        if (length(op) > 1 && op ~ /[-+]$/ && op !~ /(\+\+|--)$/) { op = substr(op, 1, length(op) - 1); j-- }
        # Einzelnes + oder - kann ein Vorzeichen sein
        if (op == "+" || op == "-") {
            before = substr(code, 1, start - 1); sub(/[ \t]+$/, "", before)
            prev = substr(before, length(before), 1)
            if (before == "" || index("(,[{=<>!&|?:+-*/%", prev) > 0 || before ~ /(return|case)$/) continue
            if (prev ~ /[eE]/ && substr(before, length(before) - 1, 1) ~ /[0-9]/) continue   # 1e-5
        }
        left = (start == 1) ? " " : substr(code, start - 1, 1)
        right = (j == m) ? " " : substr(code, j + 1, 1)
        if ((left != " " && left != "\t") || (right != " " && right != "\t")) count++
    }
}
END { print count }' "$FILE")

echo "Zeilen: $LINES"
echo "Methoden: $METHODS"
echo "System.out.println Vorkommen: $PRINTLNS"
echo "Verstöße gegen Formatierungsrichtlinie (2): $VIOLATIONS"
