# Mac Cleaner

App macOS nativa con SwiftUI per liberare spazio disco eliminando file temporanei, cache e dati non necessari.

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

## Cosa pulisce

| Categoria         | Percorsi principali |
|-------------------|---------------------|
| **VS Code**       | `~/Library/Application Support/Code/Cache`, `CachedData`, `CachedExtensions`, `CachedExtensionVSIXs`, `logs`, `User/workspaceStorage`, `GPUCache`, cache in `~/Library/Caches/com.microsoft.VSCode*` |
| **Cursor**        | Cache e log analoghi a VS Code |
| **Xcode**         | `~/Library/Developer/Xcode/DerivedData`, cache app |
| **Homebrew**      | `~/Library/Caches/Homebrew` |
| **Node / npm**    | `~/.npm/_cacache`, pnpm store, cache yarn |
| **Python / pip**  | `~/Library/Caches/pip`, `~/.cache/pip` |
| **Cestino**       | `~/.Trash` |
| **Docker**        | vm-data (solo se Docker Desktop è installato) |

## Sicurezza

Ogni elemento è marcato con:
- 🟢 **Sicuro** — può sempre essere eliminato (si rigenera automaticamente)
- 🟠 **Attenzione** — potrebbe contenere stato importante (es. `workspaceStorage` conserva la storia di apertura workspace)

## Struttura del progetto

```
Sources/MacCleaner/
├── MacCleanerApp.swift          # Entry point (@main)
├── ContentView.swift            # Layout principale (NavigationSplitView)
├── Models/
│   └── CleanableItem.swift      # Modelli dati
├── Services/
│   └── CleanerService.swift     # Logica scan/clean/disk
├── ViewModels/
│   └── CleanerViewModel.swift   # State management (@MainActor)
└── Views/
    ├── DiskSpaceBarView.swift   # Barra spazio disco
    ├── CategoryRowView.swift    # Riga sidebar categoria
    ├── ItemsListView.swift      # Lista elementi con selezione
    └── SupportViews.swift       # Welcome, progresso, schermata fine
```
