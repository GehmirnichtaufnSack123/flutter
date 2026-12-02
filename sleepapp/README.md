# SleepAI — Reset your sleep

Flutter-App zur Erfassung und Auswertung des Schlafs mit einem sanft
animierten, abstrahierten Waldhintergrund. Nächte und das Bettzeit-Ziel werden
lokal auf dem jeweiligen Gerät gespeichert.
Das Bettzeit-Ziel kann nur in 15-Minuten-Schritten erhöht werden. Nach jeder
Erhöhung sind sieben weitere Nächte mit einer durchschnittlichen
Schlafeffizienz über 85 % nötig, bevor der nächste Schritt möglich ist.
Uhrzeiten werden im 24-Stunden-Format mit getrennten Stunden- und Minutenfeldern eingegeben.

SleepAI bietet interaktive allgemeine Informationen zur kognitiven
Verhaltenstherapie bei Insomnie (CBT-I) und Schlafrestriktion. Die App ist ein
vereinfachtes Schlafprotokoll, keine Therapie oder individuelle medizinische
Empfehlung. Ein verkürztes Schlaffenster kann vorübergehend müder machen;
beachte den fachlichen Sicherheitshinweis in der App.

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
