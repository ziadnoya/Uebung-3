# Übung 3: Code-Qualität und CI/CD

## Inhalt

| Datei | Aufgabe | Beschreibung |
|---|---|---|
| `NumberCalculator.java` | 3.2 | Klasse, die die Formatierungs-Richtlinien der Definition of Done einhält |
| `original/NumberCalculator.java` | 3.2 | Initiale Version, die die Richtlinien verletzt (Testfall für den Linter) |
| `linter.sh` | 3.3 | Bash-Linter für `.java`-Dateien |
| `.github/workflows/ci.yml` | 3.4 | Workflow: Java installieren, kompilieren, Linter ausführen |
| `.github/workflows/holiday-countdown.yml` | 3.5 | Workflow: Wochentag und Tage bis Weihnachten |

## Bash-Linter (`linter.sh`)

### Ausführen

```bash
chmod +x linter.sh                 # einmalig, falls das Skript nicht ausführbar ist
./linter.sh NumberCalculator.java  # Aufruf mit genau einer .java-Datei
```

Bei einem falschen Aufruf (kein Argument, Datei nicht vorhanden, keine `.java`-Datei) gibt das Skript
eine Fehlermeldung auf stderr aus und beendet sich mit Exit-Code 1. Nach einer erfolgreichen Analyse ist
der Exit-Code immer 0, auch wenn Verstöße gefunden wurden. So bleibt ein CI-Lauf grün und die
Ergebnisse stehen im Log.

### Was wird geprüft?

1. **Zeilen:** Anzahl der Zeilen der Datei (`awk 'END { print NR }'`).
2. **Methoden:** Anzahl der Methodendefinitionen, also Zeilen der Form `[Modifier] Rückgabetyp name(...)`
   mit `{` am Ende oder in der nächsten Zeile. Konstruktoren haben keinen Rückgabetyp und werden nicht mitgezählt.
   Kommentarzeilen werden ignoriert.
3. **`System.out.println`:** Anzahl aller Vorkommen des Textes in der Datei.
4. **Formatierungsrichtlinie (2):** Anzahl der Operatoren (`=`, `+`, `-`, `*`, `/` sowie daraus
   zusammengesetzte wie `==`, `+=`, `!=`), bei denen links oder rechts das Leerzeichen fehlt.
   Kommentare und Inhalte von String-Literalen werden vorher entfernt. Vorzeichen (`-1`),
   `++`/`--` und `import`-Zeilen zählen nicht als Verstoß.

### Beispielausgabe

```
$ ./linter.sh original/NumberCalculator.java
Zeilen: 27
Methoden: 2
System.out.println Vorkommen: 2
Verstöße gegen Formatierungsrichtlinie (2): 5

$ ./linter.sh NumberCalculator.java
Zeilen: 25
Methoden: 2
System.out.println Vorkommen: 2
Verstöße gegen Formatierungsrichtlinie (2): 0
```

### Grenzen

Der Linter arbeitet mit regulären Ausdrücken und nicht mit einem echten Java-Parser. Ungewöhnlich
formatierte Methodenköpfe (z. B. über mehrere Zeilen verteilt) oder Text-Blöcke (`"""`) erkennt er nicht zuverlässig.

## GitHub Workflows

- **`ci.yml`:** Läuft bei jedem Push auf `main`. Installiert Java 21 (Temurin) über `actions/setup-java`,
  schreibt die Java-Version in den Log, kompiliert die initiale und die verbesserte `NumberCalculator.java`
  und führt den Linter auf beiden Dateien aus.
- **`holiday-countdown.yml`:** Läuft bei jedem Push. Bestimmt Datum und Wochentag (Zeitzone Europe/Berlin),
  berechnet die Tage bis zum 24. Dezember und schreibt die zum Wochentag passende Nachricht in den Log.
  Ist Weihnachten schon vorbei, wird bis zum 24. Dezember des Folgejahres gezählt.

Hinweis: Die Workflows wurden auf einem privaten GitHub.com-Account getestet, weil die TIK-GitHub-Instanz keine Actions ausführt.
