# Mac Cleaner

App macOS nativa con SwiftUI per liberare spazio disco, disinstallare applicazioni
in modo completo e tenere sotto controllo lo stato del sistema.

## Requisiti

- macOS 14 (Sonoma) o superiore
- Xcode Command Line Tools oppure Xcode completo

## Avvio rapido

```bash
./run.sh
```

Oppure manualmente:

```bash
swift build -c release
.build/release/MacCleaner
```

## Le sei schede

| Scheda | Cosa fa |
|--------|---------|
| **Pulizia** | Scansione per categorie di cache, log, file temporanei e dati recuperabili |
| **Analisi Disco** | Albero di tutte le cartelle del volume dati (file nascosti inclusi) ordinato per dimensione; l'eliminazione passa da SafetyGuard e rispetta "Sposta nel Cestino" |
| **Spazio** | Cosa occupa lo spazio usato: il volume dati diviso in categorie che non si sovrappongono, la parte non leggibile e i volumi di macOS (Sistema, Preboot, VM, Recovery) |
| **App** | Disinstallazione completa: app + preferenze, container, cache, launch agent |
| **Sistema** | Monitor CPU/memoria/disco, processi, elementi di avvio, manutenzione |
| **Impostazioni** | Lingua, sicurezza, scanner opzionali, soglie, esclusioni, registro |

## Cosa pulisce

### Cache di sviluppo e applicazioni

| Categoria | Percorsi principali |
|-----------|---------------------|
| **VS Code / Cursor** | `Cache`, `CachedData`, `CachedExtensions`, `CachedExtensionVSIXs`, `logs`, `User/workspaceStorage`, `GPUCache` |
| **Xcode** | `DerivedData`, archivi, Device Support, cache SwiftUI Previews |
| **Simulatori** | Device e cache di CoreSimulator |
| **JetBrains / Android** | Cache e log degli IDE, dati dell'emulatore |
| **Homebrew** | `~/Library/Caches/Homebrew` |
| **Node / npm / yarn / bun** | `~/.npm/_cacache`, pnpm store, cache yarn e bun |
| **Python / pip** | `~/Library/Caches/pip`, `~/.cache/pip`, Poetry, conda |
| **Linguaggi dev** | Cache di Rust, Go, Gradle, Maven, Flutter, Composer |
| **Docker** | Immagini, container e volumi (solo se Docker Desktop è installato) |
| **Git** | File `tmp_pack_*` orfani lasciati da `gc`/`fetch` interrotti |

### Sistema e utente

| Categoria | Cosa trova |
|-----------|-----------|
| **Cache browser** | Safari, Chrome, Firefox, Brave, Arc |
| **Cache di sistema** | `~/Library/Caches`, `HTTPStorages` |
| **Log di sistema** | Log applicazioni, crash report, log di sistema |
| **Stato applicazioni** | Saved Application State, dati Resume |
| **Backup iOS** | Backup locali iPhone/iPad via Finder/iTunes |
| **Aggiornamenti macOS** | Installer e firmware già applicati |
| **App non utilizzate** | App non aperte da più di N mesi (soglia configurabile, vedi sotto) |
| **Dati orfani** | Cartelle di app rimosse in Application Support, Caches, Containers |
| **Cestino** | `~/.Trash` |

### Nuovi scanner (da mac-cleaner-cli)

| Categoria | Cosa trova | Attivo di default |
|-----------|-----------|-------------------|
| **File di lingua** | Localizzazioni `.lproj` inutilizzate nelle app installate | ✅ |
| **node_modules** | `node_modules` di progetti fermi da N giorni o senza `package.json` | ✅ |
| **Output di build** | `target` (Rust), `bin`/`obj` (.NET), `.build` (Swift), `Pods`, `.next`, Gradle, riconosciuti dal file di progetto accanto | ✅ |
| **Worktree Git** | Worktree obsoleti o orfani (branch di lavoro, agenti di coding) | ✅ |
| **File grandi** | File oltre la soglia in Documenti, Scrivania, Download, Filmati, Musica | ✅ |
| **File temporanei** | `/tmp` e `/private/var/folders/*/*/T`, solo elementi più vecchi di 2 giorni | ✅ |
| **Allegati Mail** | Copie degli allegati salvate fuori dall'archivio dei messaggi | ✅ |
| **Launch agent orfani** | Voci di login che puntano a un binario inesistente | ✅ |
| **Cloni di firma** | Copie `*.code_sign_clone` lasciate in `/private/var/folders/*/*/X` dagli aggiornamenti di Chrome, Edge e altre app (viene tenuta la più recente). Sono cloni APFS: conta solo lo spazio non condiviso, spesso molto meno della loro dimensione apparente | ✅ |
| **File duplicati** | File byte-identici in Download, Documenti, Scrivania (SHA-256) | ❌ opzionale |

I duplicati sono disattivati di default perché richiedono la lettura completa dei
file candidati. Ogni scanner opzionale si attiva o disattiva in **Impostazioni →
Scanner opzionali**.

## Come viene stabilito se un'app è inutilizzata

`kMDItemLastUsedDate` di Spotlight è la fonte più precisa, ma restituisce
`(null)` quando l'indice del volume è in sola lettura o il bundle non è mai
stato indicizzato — su alcune macchine vale per **tutte** le app. Per questo la
data viene calcolata prendendo la più recente fra:

- `kMDItemLastUsedDate` / `kMDItemLastOpenedDate` di Spotlight, quando disponibili;
- data di **accesso** dell'eseguibile in `Contents/MacOS/` (avviare un'app lo legge);
- data di modifica di `Preferences/<bundleID>.plist`, `Saved Application State`,
  `Containers`, `Application Support`, `Caches`, `HTTPStorages`, `WebKit`.

Se nessuna traccia esiste, l'app risulta **mai aperta**. Le date nel futuro
vengono scartate: sono artefatti di orologio o di ripristino.

## App di proprietà di root (Mac App Store)

Le app installate dal Mac App Store appartengono a `root:wheel` e il loro
contenuto non è scrivibile dall'utente: né `removeItem` né `trashItem` possono
toccarle, esattamente come nel Finder, che in quel caso chiede la password.

Quando una rimozione fallisce per permessi, i percorsi coinvolti vengono
raccolti e ritentati **insieme**, con **una sola** richiesta di autorizzazione
alla fine della pulizia, e vengono spostati nel Cestino (mai eliminati). Se la
richiesta viene annullata, gli elementi restano dove sono e compaiono fra quelli
saltati.

L'escalation vale solo per gli elementi rimossi per intero: una cartella di cui
si svuota solo il contenuto non viene mai spostata nel Cestino.

## Disinstallazione app (scheda App)

Trascinare un'app nel Cestino lascia sul disco preferenze, container, cache,
launch agent e stato salvato. La scheda **App** elenca le applicazioni installate
e, per quella selezionata, tutti i file collegati raggruppati per tipo:

Preferences · Application Support · Caches · HTTPStorages · Logs · Crash Reports ·
Saved State · Containers · Group Containers · Cookies · Launch Agents · WebKit

L'abbinamento avviene per **bundle ID** (criterio principale) e, solo per nomi
sufficientemente distintivi, per nome dell'app: un semplice `contains` farebbe
sparire i dati di app omonime.

- Container e Application Support partono **deselezionati**: possono contenere
  documenti dell'utente.
- Tutto viene **spostato nel Cestino**, mai eliminato: una disinstallazione resta
  sempre recuperabile.
- Le app di sistema Apple non sono disinstallabili.

## Sistema (scheda Sistema)

- **Monitor** — CPU (utente/sistema), memoria con ripartizione app/riservata/compressa,
  pressione memoria, swap, disco, uptime, load average, numero di processi.
  I dati vengono da Mach e sysctl, senza sottoprocessi.
- **Processi** — i più esigenti in CPU, con icona, PID, memoria; uscita normale o forzata.
- **Elementi di avvio** — launch agent e daemon di utente e di sistema. Quelli
  dell'utente si attivano, disattivano (rinomina in `.plist.disabled` +
  `launchctl`) o rimuovono; quelli di sistema sono in sola lettura.
- **Manutenzione** — svuota cache DNS, libera memoria inattiva, ricostruisce
  Spotlight e Launch Services, svuota cache font e appunti, cancella elementi
  recenti, riavvia Finder e Dock, riduce gli snapshot locali di Time Machine,
  chiude le app in background, svuota il Cestino.

Le operazioni contrassegnate **admin** passano dalla finestra di autorizzazione
standard di macOS: il comando è visibile e annullabile.

## Sicurezza

Ogni elemento è marcato con:
- 🟢 **Sicuro** — può sempre essere eliminato (si rigenera automaticamente)
- 🟠 **Attenzione** — potrebbe contenere stato importante

Oltre a questo:

- **SafetyGuard** — ogni percorso passa da un controllo prima di essere toccato.
  Sono protetti i percorsi di sistema (`/System`, `/usr`, `/bin`…), le credenziali
  (`~/.ssh`, `~/.gnupg`, Portachiavi, gestori di password), Mail, Messaggi, Note,
  Foto, iCloud Drive e i profili browser con le credenziali. Le cartelle di cache
  possono essere **svuotate** ma mai rimosse.
- **Esclusioni** — in Impostazioni si aggiungono percorsi che nessuna scansione
  deve considerare.
- **Sposta nel Cestino** — opzione che rende reversibile ogni pulizia (più lenta
  e riempie il Cestino, quindi è disattivata di default).
- **Registro eliminazioni** — cosa è stato rimosso, quando, quanto spazio ha
  liberato e se è finito nel Cestino. In
  `~/Library/Application Support/MacCleaner/deletion-log.json`.

⚠️ La rimozione delle localizzazioni `.lproj` invalida la firma del bundle
dell'app: alcune applicazioni chiederanno di essere reinstallate. Per questo la
categoria parte deselezionata.

## Richieste di permessi di macOS

Le scansioni automatiche **non entrano** nelle librerie protette da TCC
(`.photoslibrary`, `.musiclibrary`, `.tvlibrary`, `.imovielibrary`,
`.aplibrary`, `.theater`): il loro contenuto non è mai eliminabile, quindi
attraversarle servirebbe solo a far comparire una richiesta di permessi a ogni
avvio. I byte non vanno persi: nella scheda **Spazio** la voce *Non leggibili*
è la differenza tra lo spazio usato dal volume dati e quello misurato, quindi
li comprende.

Tutte le dimensioni contano una volta sola i dati condivisi: i cloni APFS
(copie del Finder, `cp -c`, i `code_sign_clone` di Chrome) e i file con più
hard link (le cartelle `target` di Rust). Le stime di pulizia mostrano lo
spazio che tornerebbe davvero libero, non la somma delle dimensioni apparenti.

Restano le richieste per **Documenti, Scrivania e Download**, che servono
davvero agli scanner "File grandi" e "File duplicati". `Info.plist` contiene le
descrizioni d'uso, così la finestra di macOS spiega perché vengono chieste.

### Firma del codice e permessi

I permessi TCC vengono legati da macOS al **requisito designato** della firma,
non al nome dell'app. Con la sola firma ad-hoc quel requisito è
`cdhash H"…"`, cioè l'hash del binario: ogni ricompilazione ne produce uno
diverso, macOS considera l'app come nuova e azzera i permessi concessi.

Firmando con un certificato reale il requisito diventa invece:

```
identifier "com.silviobalduzzi.maccleaner" and anchor apple generic
  and certificate leaf[subject.CN] = "Apple Development: …"
```

che **non cambia fra una build e l'altra**: i permessi si concedono una volta
sola.

`Support/signing.sh` sceglie l'identità automaticamente — prima un
`Developer ID Application`, poi un `Apple Development`, e in mancanza di
entrambi ripiega sulla firma ad-hoc avvisando che i permessi non saranno
persistenti. Per forzarne una specifica:

```bash
CODESIGN_IDENTITY="Developer ID Application: Nome (TEAMID)" ./run.sh
```

Sia `run.sh` sia `make_dmg.sh` usano questo script.

Un certificato **Apple Development** vale solo sulla macchina che lo possiede:
`spctl` rifiuta il bundle e su un altro Mac Gatekeeper lo bloccherebbe. In
locale non è un problema, perché l'app non ha l'attributo di quarantena. Per
distribuire il DMG servono un certificato **Developer ID Application** e la
notarizzazione.

## Modalità riga di comando

```bash
# Report leggibile
.build/release/MacCleaner --scan

# JSON, per script e integrazioni
.build/release/MacCleaner --scan --json
.build/release/MacCleaner --scan --json --verbose   # include i percorsi

# Solo alcuni scanner
.build/release/MacCleaner --scan --only=duplicates,large-files

# Esegue tutti gli scanner ignorando le impostazioni
.build/release/MacCleaner --scan --all
```

La modalità CLI **non elimina nulla**: produce solo un report.

Nomi validi per `--only`: `catalog`, `downloads`, `unused-apps`, `orphaned-data`,
`git-tmp-packs`, `mail-attachments`, `launch-agents`, `language-files`,
`node-modules`, `git-worktrees`, `large-files`, `temp-files`, `duplicates`.

## Struttura del progetto

```
Sources/MacCleaner/
├── main.swift                        # Entry point: CLI oppure app SwiftUI
├── MacCleanerApp.swift               # Scene SwiftUI + finestra About
├── ContentView.swift                 # Layout principale e selettore schede
├── CLI.swift                         # Report headless (--scan)
├── L10n.swift                        # Traduzioni EN/IT/FR/ES/DE
├── Models/
│   ├── CleanableItem.swift           # Categorie e item eliminabili
│   ├── FolderNode.swift              # Nodo dell'albero disco
│   ├── APFSVolume.swift              # Volume APFS
│   ├── AppSettings.swift             # Preferenze + snapshot ScanOptions
│   ├── InstalledApp.swift            # App installata, file residui
│   └── SystemStats.swift             # Statistiche, processi, avvio, manutenzione
├── Services/
│   ├── CleanerService.swift          # Catalogo, scan, clean, spazio disco
│   ├── CleanerService+Scanners.swift # Scanner portati da mac-cleaner-cli
│   ├── ScanCoordinator.swift         # Esecuzione concorrente degli scanner
│   ├── SafetyGuard.swift             # Percorsi protetti ed esclusioni
│   ├── ReclaimableSpace.swift        # Spazio recuperabile (cloni APFS, hard link)
│   ├── StorageAnalyzer.swift         # Ripartizione completa del volume dati
│   ├── DataVolume.swift              # Cartelle del volume dati, firmlink
│   ├── DeletionLogService.swift      # Registro eliminazioni
│   ├── AppUninstallService.swift     # App installate, residui, disinstallazione
│   ├── SystemMonitorService.swift    # CPU, memoria, swap, processi
│   ├── MaintenanceService.swift      # Task di manutenzione, elementi di avvio
│   └── DiskTreeService.swift         # Costruzione albero disco
├── ViewModels/
│   ├── AppScanStore.swift            # Stato condiviso Pulizia + Spazio
│   ├── CleanerViewModel.swift        # AppState + typealias
│   ├── SpaceTreeViewModel.swift      # Stato analisi disco
│   ├── StorageViewModel.swift        # Modelli categoria spazio
│   ├── UninstallerViewModel.swift    # Stato scheda App
│   └── SystemViewModel.swift         # Stato scheda Sistema
└── Views/
    ├── DiskSpaceBarView.swift        # Barra spazio disco
    ├── CategoryRowView.swift         # Riga sidebar categoria
    ├── ItemsListView.swift           # Lista elementi con ricerca e ordinamento
    ├── SupportViews.swift            # Welcome, progresso, schermata fine
    ├── SpaceTreeView.swift           # Albero disco
    ├── StorageView.swift             # Ripartizione spazio e volumi APFS
    ├── UninstallerView.swift         # Disinstallazione app
    ├── SystemView.swift              # Monitor, processi, avvio, manutenzione
    ├── SettingsView.swift            # Impostazioni
    └── AboutView.swift               # Informazioni
```

## Crediti

Le funzionalità aggiunte sono state portate da due progetti open source:

- [ddlmanus/MacOptimizer](https://github.com/ddlmanus/MacOptimizer) — disinstallazione
  con ricerca dei file residui, monitor di sistema, gestione elementi di avvio,
  task di manutenzione, idea del percorso protetto (`SafetyGuard`) e del registro
  eliminazioni.
- [guhcostan/mac-cleaner-cli](https://github.com/guhcostan/mac-cleaner-cli) —
  scanner per file di lingua, `node_modules`, worktree Git, allegati Mail, file
  temporanei, launch agent orfani, duplicati e file grandi; modalità di scansione
  headless con output JSON.
