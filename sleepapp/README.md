# SleepAI — Schlaf neu erleben

SleepAI ist eine Flutter-App mit Startseite, Schlaftagebuch, Schlafkurs und
Einstellungen. Die Oberfläche ist deutschsprachig und
spricht dich mit „du“ an. Das ruhige, helle Design ist Standard; der dunkle
Lavendel-Abendmodus ist eine augenschonende Alternative. Der Waldhintergrund
bewegt sich langsam und bleibt bei aktivierter Bewegungsreduktion statisch.
Nächte, Bettzeit-Ziel, Kursfortschritt und Kursnotizen werden lokal
auf dem jeweiligen Gerät gespeichert. Uhrzeiten werden im 24-Stunden-Format
mit getrennten Stunden- und Minutenfeldern eingegeben.

## Schlaftagebuch

Das Tagebuch folgt den Kernfragen des Consensus Sleep Diary (Carney u. a.,
2012): Zubettgehen, Licht aus, geschätzte Einschlafdauer, Anzahl und
geschätzte Gesamtdauer nächtlicher Wachphasen, endgültiges Aufwachen,
Aufstehen sowie Schlafqualität und Erholung (je 1–5). Optional kommen
Nickerchen, Koffein nach 14 Uhr, Alkohol am Abend und eine Notiz dazu.
Minutenwerte sind Schätzungen; nachts auf die Uhr zu schauen ist nicht nötig.
Das Formular übernimmt die Werte des letzten Eintrags. „Licht aus“
folgt dem Zubettgehen und „Aufgestanden“ dem Aufwachen, bis man das Feld im
Eintrag selbst einstellt; beim Bearbeiten bleiben abweichende Zeiten stehen. Pro Nacht gibt es einen
Eintrag; neue Nächte lassen sich bis drei Nächte rückwirkend eintragen,
vorhandene Einträge bleiben in der Historie bearbeitbar. Eine Nacht ist nach
ihrem Abend datiert („Nacht vom 8. auf 9.“).

Berechnung:

- Bettzeit = Aufstehen − Zubettgehen
- Schlafdauer = (Aufwachen − Licht aus) − Einschlafdauer − nächtliche Wachzeit
- Schlafeffizienz = Schlafdauer / Bettzeit

Die Uhrzeiten werden als echte Zeitpunkte gerechnet, deshalb ist die Nacht der
Zeitumstellung eine Stunde kürzer beziehungsweise länger.

Gespeichert wird unter einer Schema-Version (aktuell 2). Einträge aus der
früheren Version werden beim Laden übernommen: „Licht aus“ gleich
Zubettgehen, Aufstehen gleich Aufwachen, Qualität und Erholung als „nicht
erfasst“. Für diese Einträge bleiben Bettzeit, Schlafdauer und
Schlafeffizienz unverändert. Neue Einträge zählen die Zeit vor „Licht aus“ und
nach dem Aufwachen zur Bettzeit, aber nicht zum Schlaf; die Schlafeffizienz
fällt dadurch oft etwas niedriger aus als früher. Der Wochenrückblick weist
darauf hin, wenn eine Periode beide Arten von Einträgen enthält.

## Bettzeit-Ziel und Schlaffenster

Das Bettzeit-Ziel entsteht in Modul 5 gemeinsam mit Elli. Zuerst zeigt Elli
deine Ausgangswoche: die neuesten 7 gültigen Nächte aus den letzten 14 Tagen,
je Nacht Zeit im Bett und Schlafdauer. Dann folgen Sicherheitsfragen, etwa zu
beruflichem Fahren, bipolarer Störung, Epilepsie, Schlafwandeln,
Schwangerschaft, Schichtarbeit, Verdacht auf Schlafapnoe und starker
Tagesschläfrigkeit. Bei einem Ja empfiehlt Elli ärztliche Rücksprache und bietet den Weg ohne
Schlaffenster an: feste Aufstehzeit und Stimuluskontrolle. Wer das Schlaffenster
starten möchte, wählt eine feste Aufstehzeit, auch für das Wochenende.

Elli schlägt dann ein Ziel vor: die mittlere Schlafdauer der Ausgangswoche,
auf 15 Minuten gerundet, zwischen 5 und 10 Stunden. Daraus ergibt sich die
früheste Zubettgehzeit. Du bestätigst aktiv oder wählst mehr Zeit, nie
weniger. Ein Ziel aus einer früheren App-Version erscheint nur als Vergleich.

Im Schlaftagebuch wird das Ziel nur angezeigt. Dort und im Kurs lässt sich das
Schlaffenster pausieren, etwa bei Krankheit oder auf Reisen. Fortgesetzt wird
es mit einem kurzen Check-in, in dem du das Ziel bestätigst oder verlängerst.
Die Wochen-Check-ins zählen ab dem Fortsetzen neu.

Im Wochen-Check-in macht Elli einen Vorschlag; du entscheidest. Ohne Auswahl
bleibt das Ziel, wie es ist. Die Regeln gelten in dieser Reihenfolge:

1. Bei ungewolltem Einnicken am Tag schlägt Elli immer 30 Minuten mehr vor und
   rät zur ärztlichen Abklärung. Kürzer geht dann nicht.
2. Bei weniger als 5 eingetragenen Nächten in der Woche gibt es keine
   Anpassung, sondern die Bitte, weiter einzutragen.
3. Ab 90 % Schlafeffizienz schlägt Elli 15 Minuten mehr vor, höchstens bis
   10 Stunden.
4. Zwischen 85 und 90 % bleibt das Ziel.
5. Unter 85 % gibt es nur einen Hinweis auf die Grundregeln.

Verkürzen um 15 Minuten kannst du nur selbst wählen, nie unter 5 Stunden. Die
App ändert das Ziel nie von selbst. Die Schwellen sind Richtwerte aus Studien
(Kyle et al. 2014) und als fachlich zu prüfen markiert.

Wichtig für den Vergleich mit früheren Werten: Seit das Tagebuch Wachphasen in
der Nacht und die Aufstehzeit erfasst, fällt die berechnete Schlafeffizienz
niedriger aus als in früheren App-Versionen. Die Schwellen beziehen sich auf
die neue, vollständige Berechnung. Check-ins vergleichen mit der Ausgangswoche
aus Modul 5. Vor dem Schlaffenster dienen die ersten Tagebuchnächte als
Vergleich.

## Schlafkurs mit Elli

Der Schlafkurs folgt dem Ablauf einer kognitiven Verhaltenstherapie für
Insomnie (KVT-I): beobachten, verstehen, Schlaffenster planen und begleitend
weitere Werkzeuge nutzen. Er besteht aus zwölf Modulen und Check-ins. Neue
Schritte öffnen sich über Einträge im Schlaftagebuch; gesperrte Schritte sind
mit Vorschau und freundlichem Fortschritt sichtbar, und was einmal offen ist,
bleibt offen. Alle zwölf Module sind ausgearbeitet:

1. Willkommen: das Training im Überblick, Beispielverlauf „Maras Wochen“,
   sechs Fragen zum eigenen Schlaf, Sicherheitscheck, Schwerpunkt und Ziele
2. Schlaftagebuch mit geführtem Probe-Eintrag
3. Wie Schlaf funktioniert: Schlafdruck, innere Uhr, Schlafphasen,
   Mythen-Check zur Schlafdauer
4. Warum Schlafprobleme bleiben: 3-P-Modell, eigene aufrechterhaltende
   Faktoren, Kreislauf
5. Schlaffenster: Ausgangswoche, Einrichtung mit Sicherheitsfragen
6. Bett und Schlaf neu verbinden: müde oder schläfrig, ein Platz für wache
   Zeiten, Beispielnacht
7. Durch schwierige Tage: der Tag nach einer schlechten Nacht, Müdigkeit
   und Autofahren
8. Gedanken und Sorgen: Gedanken prüfen, Erholung nach kürzeren Nächten aus
   dem eigenen Tagebuch, Grübelzeit und Gedankenparkplatz
9. Runterkommen: Atemkreis, kurze Muskelentspannung, Pufferzeit
10. Schlafumgebung und Gewohnheiten: Schlafzimmer, Koffein-Rechner,
    Mythen-Check
11. Dranbleiben: eigener Verlauf, Stufen bei Rückschlägen,
    Erste-Hilfe-Karte
12. Mein Weg: vorher und jetzt, Rückblick auf die Ziele, Abschlussquiz

Dazu kommen die Check-ins „Erster Blick“ und die Wochen-Check-ins. Beispiele
begleiten drei Personen durch den Kurs: Mara grübelt nachts, Jonas schläft
seit einem Jobwechsel schlecht ein, und Helga (67) wacht zu früh auf. Jedes
Beispiel endet mit konkreten Lösungsschritten.

Die sechs Fragen in Modul 1 lassen sich einzeln überspringen. Aus den
Antworten leitet SleepAI höchstens zwei Schwerpunkte ab: Einschlafen,
Durchschlafen, Gedanken oder Tage. Passende Module tragen dann das Abzeichen
„Für dich wichtig“, und passende Tipps stehen im Check-in vorn. Der
Schwerpunkt sperrt nichts und ist keine Diagnose. Beim „Ersten Blick“ wird er
mit dem Schlaftagebuch verglichen und auf Wunsch angepasst.

Elli, eine Eule, führt durch jedes Modul. Ihr Text steht immer vollständig in
der Sprechblase. Auf Wunsch liest sie ihre Sätze vor
(siehe „Ellis Stimme“). Das ist ausgeschaltet, bis du in Modul 1, über den
Lautsprecher-Knopf oder in den Einstellungen zustimmst. Elli spricht nur,
solange ihre Seite sichtbar ist, und hört beim Blättern, Schließen und im
Hintergrund auf. Ohne deutsche Stimme bleibt sie beim Text. Sie stellt Fragen
mit Antwort-Chips, reagiert auf Antworten, erklärt auf Antippen einfacher und
bezieht sich ab drei eingetragenen Nächten auf deine eigenen Werte. Spät
abends wirkt sie in ruhigen Momenten schläfrig. Bei „Bewegung reduzieren“
zeigt sie statische Posen ohne Atmen, Blinzeln und Schnabelbewegung.

Jede Übung nennt ihr Lernziel. Die Animationen laufen nicht automatisch zum
nächsten Inhalt. Nach jedem Modul folgen Verständnisfragen mit unterstützendem
Feedback. Kursfortschritt, Antworten zum eigenen Schlaf, Ziele, eigene Faktoren aus Modul 4, Notizen
(Grübelzeit, Pufferzeit, Erste-Hilfe-Karte) und Vorlese-Einstellung werden
nur lokal gespeichert. Notizen auszufüllen ist freiwillig. Die Antworten im
Sicherheitscheck und im Rückblick auf die Ziele werden nicht gespeichert. Ein
laufendes Modul startet beim erneuten Öffnen wieder von vorn.

### Check-ins

In einem Check-in fragt Elli nach deinem Befinden und zeigt zwei bis drei
Kennzahlen als kleine Diagramme mit einem erklärenden Satz. Die Werte gibt es
auch als Liste. Danach kommen kurze Fragen zur Umsetzung, ein bis drei Tipps
und ein Ausblick. Die Tipps stammen aus einer festen Bibliothek. Einfache
Regeln über Tagebuchdaten und Antworten wählen sie aus, und jeder Tipp sagt,
warum er passt und woher er stammt. Bei Warnzeichen wie ungewolltem Einnicken
oder gedrückter Stimmung rät Elli zur ärztlichen Abklärung. Bei
Hoffnungslosigkeit erscheinen sofort die Krisennummern.

Angeboten wird höchstens ein Check-in in drei Tagen. Selbst starten kannst du
jederzeit über „Check-in starten“ im Kurs. Die Ergebnisse bleiben lokal, sind
unter „Deine Check-ins“ einsehbar und kommen nur auf Wunsch in den
PDF-Bericht. Dort sind sie standardmäßig abgewählt.

SleepAI vermittelt Schlafwissen und Selbsthilfeideen auf Grundlage von
Schlafforschung und CBT-I. Sie ersetzt keine ärztliche Diagnose oder
psychotherapeutische Behandlung. Bei starker Tagesschläfrigkeit, möglicher
Schlafapnoe, Beschwerden in den Beinen, depressiven Symptomen oder anhaltenden
Schlafproblemen nennt die App Hinweise, wann Unterstützung sinnvoll ist. Bei
einer seelischen Krise nennt sie die Telefonseelsorge (0800 111 0 111 oder
0800 111 0 222); bei unmittelbarer Gefahr den Notruf 112.

Die Lerntexte sind eigenständig formuliert. Zu den öffentlich zugänglichen
Fachquellen gehören:

- [AASM-Leitlinie zu CBT-I (Edinger u. a., 2021)](https://doi.org/10.5664/jcsm.8986)
- [AWMF: S3-Leitlinie Insomnie bei Erwachsenen (2025)](https://register.awmf.org/assets/guidelines/063-003l_S3_Insomnie-bei-Erwachsenen_2025-04.pdf)
- [Europäische Leitlinie zu Insomnie (Riemann u. a., 2023)](https://archive-ouverte.unige.ch/unige:174213)
- [AASM-Leitlinie zur Kombination von CBT-I und Medikamenten (Buysse u. a., 2026)](https://pmc.ncbi.nlm.nih.gov/articles/PMC13076838/)
- [IQWiG: Hilft eine kognitive Verhaltenstherapie bei Schlafstörungen?](https://www.gesundheitsinformation.de/hilft-eine-kognitive-verhaltenstherapie-bei-schlafstoerungen.html)
- [NHLBI/NIH: Behandlung von Insomnie](https://www.nhlbi.nih.gov/health/insomnia/treatment)
- [NHLBI/NIH: Schlafphasen](https://www.nhlbi.nih.gov/health/sleep/stages-of-sleep)
- [NHLBI/NIH: Schlaf-Wach-Rhythmus](https://www.nhlbi.nih.gov/health/sleep/sleep-wake-cycle)
- [Consensus Sleep Diary (Carney u. a., 2012)](https://doi.org/10.5665/sleep.1642)

Modul 12 enthält ein Abschlussquiz mit acht Fragen. Ab sechs richtigen
Antworten wird ein persönlicher Lernnachweis angezeigt und gespeichert; ein
späterer schwächerer Versuch nimmt ihn nicht weg. Das Modul gilt auch ohne
bestandenes Quiz als abgeschlossen. Lernnachweis und Erste-Hilfe-Karte stehen
auch in der Kursübersicht. Der Nachweis bestätigt nur den Abschluss des
Kurses und ist kein Therapie- oder Qualifikationsnachweis.

Der Schlafkurs ersetzt den früheren Lernbereich mit Merkzettel und
„Praktischen Tipps“. Beim ersten Start nach dem Update wird der alte
Lernfortschritt übernommen: Bereits bearbeitete Inhalte gelten im passenden
Modul als abgeschlossen oder freigeschaltet, ein früherer Lernnachweis bleibt
erhalten. Ein früheres Bettzeit-Ziel wird nicht übernommen, sondern in Modul 5
nur als Vorschlag gezeigt (nie unter 5 Stunden). Der alte Merkzettel wird nicht
übertragen.

## Ellis Stimme

Folien mit Vortrag (bisher Module 1 bis 9) gibt es zum Anhören und zum Lesen. Beim
Anhören trägt Elli den Inhalt in kurzen Abschnitten vor, und auf dem
Bildschirm steht die Kernaussage. Pause, Wiederholen und „Erklär's mir
einfacher“ gehören dazu; zur nächsten Folie geht es nur von Hand. Die Wahl
wird gespeichert. Ohne Stimme erscheint der volle Text, und mit Screenreader
startet Elli nicht von selbst.

Elli spielt zuerst mitgelieferte Aufnahmen ab (`assets/voice/`). Fehlt eine,
spricht die Sprachausgabe des Geräts. Das Tempo lässt sich in den
Einstellungen wählen. Zur Laufzeit geht kein Text ins Netz: Die Aufnahmen
werden vorab auf dem Entwicklungsrechner mit Google Cloud Text-to-Speech
erzeugt. Sätze mit eigenen Werten setzt Elli aus festen Stücken und
Bausteinen wie „82 Prozent“ zusammen.

```shell
flutter test tool/export_voice_script_test.dart
# nur ein Modul: --dart-define=MODULE=m3-how-sleep-works
dart run tool/generate_voice.dart --samples    # Hörproben
dart run tool/generate_voice.dart --dry-run    # zählt nur
dart run tool/generate_voice.dart --voice NAME --prune
```

Der API-Schlüssel liegt außerhalb des Repositorys in
`%USERPROFILE%\.sleepai\google_tts_api_key` oder in `GOOGLE_TTS_API_KEY`.

## Wochenrückblick und Datenschutz

Der Wochenrückblick fasst bis zu sieben zuletzt erfasste Nächte zusammen:
Schlafeffizienz, geschätzte Schlafdauer, Einschlafdauer und nächtliche
Wachzeit. Die Kennzahlen
basieren auf den eigenen Einträgen; sie sind Schätzungen und keine Diagnose.
Eine kurze CBT-I-Erklärung ist direkt beim Rückblick erreichbar.

In den Einstellungen kann ein PDF für die letzten 7 Nächte, die letzten
30 Nächte oder alle erfassten Nächte erstellt werden. Eigene Notizen sind
standardmäßig ausgeschlossen und können gezielt hinzugefügt werden. Das PDF
enthält die eingetragenen Uhrzeiten, das Bettzeit-Ziel sowie daraus berechnete
Schlafwerte. Auf Wunsch kommt ein persönlicher Plan aus den Kursnotizen dazu:
Erste-Hilfe-Karte, Pufferzeit und der Termin der Grübelzeit. Der
Gedankenparkplatz bleibt immer draußen, weil dort private Sorgen stehen. Das
PDF nutzt die mitgelieferte Schrift Roboto (Apache-2.0-Lizenz, siehe
`assets/fonts/LICENSE-Roboto.txt`), damit Umlaute, Gedankenstriche und
Anführungszeichen korrekt erscheinen. Erst nach der Erstellung wird die Teilen-/Speichern-Funktion des
Geräts geöffnet; SleepAI versendet den Bericht nicht automatisch.

SleepAI enthält keine Werbung. Schlafdaten werden lokal auf dem Gerät
gespeichert. Über die Einstellungen lassen sich Tagebucheinträge,
Bettzeit-Ziel, Kursfortschritt, Angaben zum eigenen Schlaf und Kursnotizen
nach Bestätigung dauerhaft löschen; die Design-Einstellung bleibt erhalten. Die lokale
Speicherung allein bedeutet nicht, dass die Daten auf dem Gerät verschlüsselt
sind.

SleepAI enthält keine Werbung, kein Tracking und keine Analysewerkzeuge von
Drittanbietern. Im PDF-Bericht sind eigene Notizen, Check-ins und der
persönliche Plan standardmäßig nicht enthalten; du kannst sie vor dem Export
gezielt auswählen.

## Barrierefreiheit

Die Oberfläche ist für große Systemschrift ausgelegt. Widget-Tests prüfen
alle zwölf Module im hellen und dunklen Modus sowie mit doppelter Schriftgröße
auf einem kleinen Bildschirm (360 × 780). Ebenfalls geprüft werden
Kursübersicht, Check-in, Schlaftagebuch mit Eintrag, Historie und Statistik sowie die
Einstellungen. Bei reduzierter Bewegung bleiben Hintergrund und Animationen
still, und nichts geht von selbst weiter. Diagramme haben eine Textalternative
als Liste.

## Starten

Im Verzeichnis `sleepapp`:

```shell
flutter pub get
flutter run
```

Unterstützte Plattformen: Android und iOS.

## Prüfen

```shell
flutter test
flutter analyze
```
