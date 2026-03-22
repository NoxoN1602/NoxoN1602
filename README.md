# RecoverWindows

Holt alle Fenster von allen Monitoren auf den Hauptbildschirm zurueck.

Nuetzlich wenn:
- Externe Monitore abgetrennt wurden und Fenster "unsichtbar" sind
- Fenster ausserhalb des sichtbaren Bereichs gelandet sind
- Du schnell alle Fenster auf einem Bildschirm sammeln willst

## Voraussetzungen

- macOS 12+ (Monterey oder neuer)
- Xcode Command Line Tools (`xcode-select --install`)
- Bedienungshilfen-Berechtigung fuer die Terminal-App

## Installation

### Option 1: Direkt als Script ausfuehren

```bash
swift RecoverWindows.swift
```

### Option 2: Als Binary kompilieren

```bash
./build.sh
./RecoverWindows
```

## Bedienungshilfen-Berechtigung

Beim ersten Start fragt macOS nach der Berechtigung. Falls nicht:

1. **Systemeinstellungen** oeffnen
2. **Datenschutz & Sicherheit** > **Bedienungshilfen**
3. Deine Terminal-App (Terminal.app, iTerm2, etc.) hinzufuegen und aktivieren
4. Programm erneut starten

## Was passiert?

Das Programm:
1. Findet alle sichtbaren Fenster aller Apps
2. Verschiebt sie kaskadiert auf den Hauptbildschirm
3. Passt zu grosse Fenster an die Bildschirmgroesse an
4. Zeigt einen Bericht ueber verschobene Fenster an

## Tastenkuerzel einrichten (optional)

Du kannst das Programm mit Automator als Quick Action einrichten:

1. **Automator** oeffnen > **Schnellaktion** erstellen
2. **Shell-Skript ausfuehren** hinzufuegen
3. Pfad zum kompilierten Binary eingeben: `/pfad/zu/RecoverWindows`
4. In **Systemeinstellungen > Tastatur > Tastaturkuerzel > Dienste** ein Kuerzel zuweisen
