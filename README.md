# Video Highlights Creator

Un'applicazione desktop per macOS che crea automaticamente video highlights da file video lunghi, perfetta per elaborare filmati di GoPro contenenti momenti familiari e sportivi.

## 🎯 Funzionalità Principali

- **Elaborazione Automatica**: Analizza automaticamente i video per identificare i momenti più interessanti
- **Interfaccia Intuitiva**: Timeline in tempo reale che mostra il progresso dell'elaborazione
- **Multi-algoritmo**: Utilizza rilevamento movimento, analisi audio e cambi di scena
- **Elaborazione Locale**: Tutto il processing avviene localmente sul Mac, nessun server esterno
- **Gestione Intelligente**: Monitora automaticamente le cartelle per nuovi video
- **Output Personalizzabile**: Controllo su qualità, durata e sensibilità degli highlights

## 🏗️ Architettura

L'applicazione è sviluppata in Flutter e utilizza:

- **FFmpeg**: Per l'analisi e manipolazione video
- **Riverpod**: Per la gestione dello stato reattivo
- **Material 3**: Per un'interfaccia moderna e accessibile

### Struttura del Progetto

```
lib/
├── main.dart                    # Entry point dell'applicazione
├── models/                      # Modelli dati
│   ├── video_file.dart         # Modello per file video e segmenti
│   └── app_settings.dart       # Configurazione dell'app
├── providers/                   # State management
│   └── app_providers.dart      # Provider Riverpod
├── services/                    # Logica di business
│   ├── video_processing_service.dart  # Elaborazione video
│   └── file_manager_service.dart      # Gestione file
├── screens/                     # Schermate principali
│   └── home_screen.dart        # Schermata principale
└── widgets/                     # Componenti UI
    ├── video_list_widget.dart  # Lista video
    ├── processing_panel.dart   # Pannello elaborazione
    └── settings_panel.dart     # Pannello impostazioni
```

## 🚀 Installazione e Setup

### Prerequisiti

1. **Flutter SDK** (versione 3.9.0 o superiore)
2. **Xcode** (per il supporto macOS)
3. **FFmpeg** installato sul sistema

### Installazione FFmpeg

```bash
# Usando Homebrew
brew install ffmpeg

# Oppure usando MacPorts
sudo port install ffmpeg
```

### Setup del Progetto

1. Clona il repository e naviga nella cartella:
```bash
cd videohighlights
```

2. Installa le dipendenze:
```bash
flutter pub get
```

3. Abilita il supporto macOS (se non già fatto):
```bash
flutter config --enable-macos-desktop
```

4. Esegui l'applicazione:
```bash
flutter run -d macos
```

## 📱 Utilizzo

### Primo Avvio

1. **Selezione Cartella Video**: All'avvio, seleziona la cartella contenente i tuoi video
2. **Configurazione Output**: L'app salverà automaticamente gli highlights nella cartella `~/Movies/VideoHighlights`
3. **Personalizzazione**: Regola le impostazioni nella sezione "Impostazioni"

### Workflow di Elaborazione

1. **Scansione**: L'app rileva automaticamente i video supportati (MP4, MOV, AVI, etc.)
2. **Selezione**: Clicca "Elabora" su un video per avviare l'analisi
3. **Monitoraggio**: Segui il progresso nella sezione "Processing" con timeline dettagliata
4. **Risultato**: Il video highlights viene salvato automaticamente

### Algoritmi di Rilevamento

#### Analisi del Movimento
- Estrae frame ogni 2 secondi
- Calcola le differenze tra frame consecutivi
- Identifica scene con movimento significativo

#### Analisi Audio
- Estrae traccia audio in formato PCM
- Rileva picchi di volume e variazioni dinamiche
- Identifica momenti con audio interessante

#### Rilevamento Cambi Scena
- Utilizza filtri FFmpeg per scene detection
- Identifica transizioni e cambi di inquadratura
- Cattura momenti di cambiamento visivo

## ⚙️ Configurazione

### Impostazioni Disponibili

- **Soglia Highlights**: Sensibilità nel rilevamento (30-100%)
- **Durata Segmenti**: Durata minima e massima dei singoli highlights
- **Qualità Output**: Bassa, Media, Alta, Originale
- **Algoritmi**: Abilita/disabilita singoli metodi di rilevamento

### Formati Supportati

**Input**: MP4, MOV, AVI, MKV, M4V, 3GP, WMV, FLV
**Output**: MP4 (H.264 + AAC)

## 🔧 Sviluppo

### Aggiungere Nuovi Algoritmi

1. Estendi `VideoProcessingService` con il nuovo metodo di analisi
2. Aggiungi il nuovo `SegmentType` in `VideoFile`
3. Integra nell'UI del `ProcessingPanel`

### Personalizzare l'Interfaccia

I widget sono modulari e facilmente personalizzabili:
- `VideoListWidget`: Gestisce la visualizzazione dei video
- `ProcessingPanel`: Mostra progresso e timeline
- `SettingsPanel`: Configura parametri di elaborazione

### Testing

```bash
# Esegui i test
flutter test

# Test specifici per macOS
flutter test integration_test/
```

## 📊 Performance

### Ottimizzazioni Implementate

- **Processing Asincrono**: Elaborazione non bloccante dell'UI
- **Memoria Gestita**: Pulizia automatica file temporanei
- **Batching Intelligente**: Elaborazione ottimizzata per video lunghi

### Requisiti di Sistema

- **RAM**: Minimo 8GB (consigliato 16GB per video 4K)
- **Storage**: Spazio libero equivalente a 2x la dimensione del video originale
- **CPU**: Processore multi-core (ottimizzato per Apple Silicon)

## 🐛 Troubleshooting

### Problemi Comuni

1. **FFmpeg non trovato**
   - Verifica installazione: `ffmpeg -version`
   - Reinstalla con Homebrew

2. **Errori di permessi**
   - Verifica accesso alle cartelle di input/output
   - Concedi permessi nelle Preferenze Sistema

3. **Video non supportato**
   - Verifica formato nell'elenco supportati
   - Converti in MP4 se necessario

### Log e Debug

I log sono disponibili nella console per debugging:
```bash
flutter run -d macos --verbose
```

## 🔄 Prossimi Sviluppi

### Versione 1.1 (Pianificata)
- [ ] Editor manuale per affinare gli highlights
- [ ] Batch processing multipli video
- [ ] Temi personalizzati

### Versione 1.2 (Futura)
- [ ] Riconoscimento oggetti con ML
- [ ] Export su social media
- [ ] Supporto Windows/Linux

## 📝 Licenza

Questo progetto è rilasciato sotto licenza MIT. Vedi il file `LICENSE` per i dettagli.

## 🤝 Contributi

I contributi sono benvenuti! Per contribuire:

1. Fork del repository
2. Crea un feature branch
3. Commit delle modifiche
4. Push al branch
5. Apri una Pull Request

## 📧 Supporto

Per bug report e richieste di feature, apri un issue su GitHub.

---

**Nota**: Questa è la versione 1.0 dell'applicazione. Il processing è completamente automatico e non prevede editing manuale degli highlights.
