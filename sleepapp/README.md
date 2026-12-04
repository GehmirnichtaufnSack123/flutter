# SleepAI — Reset your sleep

SleepAI ist eine Flutter-App mit Startseite, Schlaftracker, Schlafwissen,
praktischen Tipps und Einstellungen. Das ruhige, helle Design ist Standard;
der bisherige dunkle Lavendel-Look ist als Nachtmodus verfügbar. Ein sanft
animierter, abstrahierter Wald bildet den Hintergrund. Nächte, Bettzeit-Ziel
und Darstellungsmodus werden lokal auf dem jeweiligen Gerät gespeichert.
Das Bettzeit-Ziel kann nur in 15-Minuten-Schritten erhöht werden. Nach jeder
Erhöhung sind sieben weitere Nächte mit einer durchschnittlichen
Schlafeffizienz über 85 % nötig, bevor der nächste Schritt möglich ist.
Uhrzeiten werden im 24-Stunden-Format mit getrennten Stunden- und Minutenfeldern eingegeben.

SleepAI bietet interaktive allgemeine Informationen zur kognitiven
Verhaltenstherapie bei Insomnie (CBT-I) und Schlafrestriktion. Die App ist ein
vereinfachtes Schlafprotokoll, keine Therapie oder individuelle medizinische
Empfehlung. Ein verkürztes Schlaffenster kann vorübergehend müder machen;
beachte den fachlichen Sicherheitshinweis in der App.

## Interaktives Schlafwissen

Der Lernpfad besteht aus elf aufeinander aufbauenden Modulen zu Einführung,
Schlaf, dem Insomnie-Kreislauf, Gedanken, Alltagsentscheidungen,
Schlafprotokoll, Schlafverhalten, Entspannung, Schlafzeiten und praktischen
Übungen. Elli, eine sprechende Eule, begleitet kurze Beispielszenen. In jedem
Modul wählt man eine Antwort und erhält erklärendes Feedback, bevor das
nächste Modul freigeschaltet wird. Der Fortschritt wird lokal gespeichert.

Nach allen Modulen folgt ein Quiz mit acht Fragen. Ab sechs richtigen Antworten
wird ein persönlicher Lernnachweis angezeigt und gespeichert. Er bestätigt
nur den Abschluss dieses Lernpfads und ist kein Therapie- oder
Qualifikationsnachweis.

## Wochenrückblick und Datenschutz

Der Wochenrückblick fasst bis zu sieben zuletzt erfasste Nächte zusammen:
Schlafeffizienz, geschätzte Schlafdauer und Einschlafzeit. Die Kennzahlen
basieren auf den eigenen Einträgen; sie sind Schätzungen und keine Diagnose.
Eine kurze CBT-I-Erklärung ist direkt beim Rückblick erreichbar.

In den Einstellungen kann ein PDF für die letzten 7 Nächte, die letzten
30 Nächte oder alle erfassten Nächte erstellt werden. Eigene Notizen sind
standardmäßig ausgeschlossen und können gezielt hinzugefügt werden. Das PDF
enthält die eingetragenen Uhrzeiten, das Bettzeit-Ziel sowie daraus berechnete
Schlafwerte. Erst nach der Erstellung wird die Teilen-/Speichern-Funktion des
Geräts geöffnet; SleepAI versendet den Bericht nicht automatisch.

SleepAI enthält keine Werbung. Schlafdaten werden lokal auf dem Gerät
gespeichert. Über die Einstellungen lassen sich Schlafprotokolle und
Bettzeit-Ziel sowie den Lernfortschritt im Schlafwissen nach Bestätigung
dauerhaft löschen; die Theme-Einstellung bleibt erhalten. Die lokale
Speicherung allein bedeutet nicht, dass die Daten auf dem Gerät verschlüsselt
sind.

## Starten

Im Verzeichnis `sleepapp`:

```shell
flutter pub get
flutter run
```

Unterstützte Targets: Android, iOS und Web.

## Prüfen

```shell
flutter test
flutter analyze
```
