import Foundation
import Combine

// MARK: - AppLanguage

enum AppLanguage: String, CaseIterable, Identifiable {
    case english = "en"
    case italian = "it"
    case french  = "fr"
    case spanish = "es"
    case german  = "de"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .english: return "English"
        case .italian: return "Italiano"
        case .french:  return "Français"
        case .spanish: return "Español"
        case .german:  return "Deutsch"
        }
    }

    var flag: String {
        switch self {
        case .english: return "🇬🇧"
        case .italian: return "🇮🇹"
        case .french:  return "🇫🇷"
        case .spanish: return "🇪🇸"
        case .german:  return "🇩🇪"
        }
    }
}

// MARK: - Localization Keys

enum LKey: String {
    // ── Tabs ──────────────────────────────────────────────────────────────
    case tabClean, tabAnalyze, tabStorage, tabSettings

    // ── Toolbar ───────────────────────────────────────────────────────────
    case btnScan, btnRescan, btnCleanFmt   // btnCleanFmt: use with String(format:, sizeString)
    case statusScanning, statusCleaning

    // ── Sidebar ───────────────────────────────────────────────────────────
    case sideAllFiles, sideCategories, sideDiskPrimary
    case sideScanning, sideNoData

    // ── Disk bar ──────────────────────────────────────────────────────────
    case diskUsed, diskFree, diskToFree

    // ── Items list ────────────────────────────────────────────────────────
    case itemElements, itemFound, itemSelected
    case itemSelectAll, itemDeselectAll
    case itemNeverOpened

    // ── Welcome ───────────────────────────────────────────────────────────
    case welcomeTitle, welcomeSubtitle, welcomeStartScan
    case welcomeFeatureBrowserSub, welcomeFeatureDownloadsSub
    case welcomeFeatureLogsSub, welcomeFeatureUnusedSub
    case welcomeFeatureBackupsSub, welcomeFeaturePkgManagerSub
    case welcomeFeatureTrashSub

    // ── Permission banner ─────────────────────────────────────────────────
    case permTitle, permSubtitle, permOpenSettings

    // ── Cleaning progress ─────────────────────────────────────────────────
    case cleanTitle, cleanFreedSoFar

    // ── Done view ─────────────────────────────────────────────────────────
    case doneTitle, doneFreedLabel, doneNewScan
    case doneSkippedFmt       // use with String(format:, count)
    case doneOpenFullDisk

    // ── Error ─────────────────────────────────────────────────────────────
    case errorTitle, errorRetry

    // ── Categories names ──────────────────────────────────────────────────
    case catVSCode, catCursor, catXcode, catSimulators, catHomebrew
    case catNodeNpm, catPython, catBrowserCache, catDownloads
    case catSystemLogs, catiOSBackups, catUnusedApps, catOrphanedData
    case catSystemCache, catTrash, catDocker, catMacOSUpdates, catAppState
    case catJetBrains, catDevLanguages, catGitTmpPack

    // ── Category descriptions ─────────────────────────────────────────────
    case descVSCode, descCursor, descXcode, descSimulators, descHomebrew
    case descNodeNpm, descPython, descBrowserCache, descDownloads
    case descSystemLogs, desciOSBackups, descUnusedApps, descOrphanedData
    case descSystemCache, descTrash, descDocker, descMacOSUpdates, descAppState
    case descJetBrains, descDevLanguages, descGitTmpPack

    // ── Settings ──────────────────────────────────────────────────────────
    case settTitle, settLanguageSection, settLanguageDesc

    // ── Storage view ──────────────────────────────────────────────────────
    case storTitle, storScanning, storDiskLabel
    case storApps, storDeveloper, storDocuments, storPhotosVideos
    case storMusic, storMovies, storCaches, storLogs
    case storiOSBackups, storTrash, storOther, storSystem, storAppData, storFree
    case storTotalUsed, storTotalFree

    // ── About ─────────────────────────────────────────────────────────────
    case aboutDeveloped, aboutVersion

    // ── SpaceTree ─────────────────────────────────────────────────────────
    case treeTitle, treeScanning, treeNoData, treeHomeVolume, treeFreeSpace
    case treeDeleteConfirmTitle, treeDeleteConfirmFmt, treeDeleteConfirmMsg
    case treeDeleteBtn, treeCancelBtn, treeDeletedFmt, treeDeleteErrorFmt
}

// MARK: - LanguageManager

final class LanguageManager: ObservableObject {
    static let shared = LanguageManager()

    @Published var language: AppLanguage {
        didSet {
            UserDefaults.standard.set(language.rawValue, forKey: "appLanguage")
        }
    }

    private init() {
        let saved = UserDefaults.standard.string(forKey: "appLanguage") ?? "en"
        language = AppLanguage(rawValue: saved) ?? .english
    }

    subscript(_ key: LKey) -> String {
        L10nTable.string(for: key, lang: language)
    }
}

// MARK: - Translation table

private enum L10nTable {

    static func string(for key: LKey, lang: AppLanguage) -> String {
        table[key]?[lang] ?? table[key]?[.english] ?? key.rawValue
    }

    // swiftlint:disable function_body_length
    // All locale strings keyed by LKey × AppLanguage
    static let table: [LKey: [AppLanguage: String]] = [

        // ── Tabs ──────────────────────────────────────────────────────────
        .tabClean:    [.english: "Clean",        .italian: "Pulizia",         .french: "Nettoyage",   .spanish: "Limpiar",     .german: "Bereinigen"],
        .tabAnalyze:  [.english: "Disk Analysis", .italian: "Analisi Disco",  .french: "Analyse Disque", .spanish: "Análisis Disco", .german: "Festplattenanalyse"],
        .tabStorage:  [.english: "Storage",       .italian: "Spazio",         .french: "Stockage",    .spanish: "Almacenamiento", .german: "Speicher"],
        .tabSettings: [.english: "Settings",      .italian: "Impostazioni",   .french: "Réglages",    .spanish: "Ajustes",     .german: "Einstellungen"],

        // ── Toolbar ───────────────────────────────────────────────────────
        .btnScan:       [.english: "Scan",       .italian: "Scansiona",      .french: "Analyser",    .spanish: "Escanear",    .german: "Scannen"],
        .btnRescan:     [.english: "Re-Scan",    .italian: "Riscansiona",    .french: "Rescanner",   .spanish: "Reescanear",  .german: "Erneut scannen"],
        .btnCleanFmt:   [.english: "Clean (%@)", .italian: "Pulisci (%@)",   .french: "Nettoyer (%@)", .spanish: "Limpiar (%@)", .german: "Bereinigen (%@)"],
        .statusScanning:[.english: "Scanning…",  .italian: "Scansione…",     .french: "Analyse…",    .spanish: "Escaneando…", .german: "Wird gescannt…"],
        .statusCleaning:[.english: "Cleaning…",  .italian: "Pulizia…",       .french: "Nettoyage…",  .spanish: "Limpiando…",  .german: "Wird bereinigt…"],

        // ── Sidebar ───────────────────────────────────────────────────────
        .sideAllFiles:   [.english: "All Files",       .italian: "Tutti i file",       .french: "Tous les fichiers", .spanish: "Todos los archivos", .german: "Alle Dateien"],
        .sideCategories: [.english: "Categories",      .italian: "Categorie",          .french: "Catégories",        .spanish: "Categorías",         .german: "Kategorien"],
        .sideDiskPrimary:[.english: "Main Disk",       .italian: "Disco Principale",   .french: "Disque Principal",  .spanish: "Disco Principal",    .german: "Hauptlaufwerk"],
        .sideScanning:   [.english: "Scanning…",       .italian: "Analisi in corso…",  .french: "Analyse en cours…", .spanish: "Analizando…",        .german: "Wird analysiert…"],
        .sideNoData:     [.english: "No data found",   .italian: "Nessun dato trovato",.french: "Aucune donnée",     .spanish: "Sin datos",          .german: "Keine Daten"],

        // ── Disk bar ──────────────────────────────────────────────────────
        .diskUsed:   [.english: "Used: %@",      .italian: "Usato: %@",      .french: "Utilisé : %@",  .spanish: "Usado: %@",    .german: "Belegt: %@"],
        .diskFree:   [.english: "Free: %@",      .italian: "Libero: %@",     .french: "Libre : %@",    .spanish: "Libre: %@",    .german: "Frei: %@"],
        .diskToFree: [.english: "To free: ~%@",  .italian: "Da liberare: ~%@",.french: "À libérer : ~%@",.spanish: "A liberar: ~%@",.german: "Freizugeben: ~%@"],

        // ── Items list ────────────────────────────────────────────────────
        .itemElements:   [.english: "%d items",        .italian: "%d elementi",       .french: "%d éléments",    .spanish: "%d elementos",    .german: "%d Elemente"],
        .itemFound:      [.english: "%@ found",        .italian: "%@ trovati",        .french: "%@ trouvés",     .spanish: "%@ encontrado",   .german: "%@ gefunden"],
        .itemSelected:   [.english: "Selected: %@",    .italian: "Selezionati: %@",   .french: "Sélectionné : %@",.spanish: "Selec.: %@",     .german: "Ausgewählt: %@"],
        .itemSelectAll:  [.english: "Select All",      .italian: "Seleziona tutto",   .french: "Tout sélect.",   .spanish: "Sel. todo",       .german: "Alle auswählen"],
        .itemDeselectAll:[.english: "Deselect All",    .italian: "Deseleziona tutto", .french: "Tout désélect.", .spanish: "Desel. todo",     .german: "Alle abwählen"],
        .itemNeverOpened:[.english: "Never opened",    .italian: "Mai aperta",        .french: "Jamais ouverte", .spanish: "Nunca abierta",   .german: "Nie geöffnet"],

        // ── Welcome ───────────────────────────────────────────────────────
        .welcomeTitle:    [.english: "Mac Cleaner",   .italian: "Mac Cleaner",    .french: "Mac Cleaner",   .spanish: "Mac Cleaner",       .german: "Mac Cleaner"],
        .welcomeSubtitle: [.english: "Free up disk space by removing temporary files,\ncache and unnecessary data.",
                           .italian: "Libera spazio disco eliminando file temporanei,\ncache e dati non necessari.",
                           .french:  "Libérez de l'espace disque en supprimant les fichiers temporaires,\nle cache et les données inutiles.",
                           .spanish: "Libera espacio en disco eliminando archivos temporales,\ncaché y datos innecesarios.",
                           .german:  "Gib Speicherplatz frei, indem du temporäre Dateien,\nCache und unnötige Daten entfernst."],
        .welcomeStartScan:[.english: "Start Scan",    .italian: "Avvia Scansione", .french: "Démarrer l'analyse", .spanish: "Iniciar escaneo", .german: "Scan starten"],

        .welcomeFeatureBrowserSub:   [.english: "Cache from Safari, Chrome, Firefox, Brave, Arc",
                                      .italian: "Cache di Safari, Chrome, Firefox, Brave, Arc",
                                      .french:  "Cache de Safari, Chrome, Firefox, Brave, Arc",
                                      .spanish: "Caché de Safari, Chrome, Firefox, Brave, Arc",
                                      .german:  "Cache von Safari, Chrome, Firefox, Brave, Arc"],
        .welcomeFeatureDownloadsSub: [.english: "Files > 100 MB in Downloads folder",
                                      .italian: "File > 100 MB nella cartella Download",
                                      .french:  "Fichiers > 100 Mo dans le dossier Téléchargements",
                                      .spanish: "Archivos > 100 MB en la carpeta Descargas",
                                      .german:  "Dateien > 100 MB im Download-Ordner"],
        .welcomeFeatureLogsSub:      [.english: "App logs, crash reports, system logs",
                                      .italian: "Log app utente, crash report, log iOS pairing",
                                      .french:  "Journaux app, rapports de plantage, journaux système",
                                      .spanish: "Registros de app, informes de fallo, registros de sistema",
                                      .german:  "App-Protokolle, Absturzberichte, Systemprotokolle"],
        .welcomeFeatureUnusedSub:    [.english: "Apps not opened in more than 6 months",
                                      .italian: "Applicazioni non aperte da oltre 6 mesi",
                                      .french:  "Applications non ouvertes depuis plus de 6 mois",
                                      .spanish: "Aplicaciones no abiertas en más de 6 meses",
                                      .german:  "Apps, die seit mehr als 6 Monaten nicht geöffnet wurden"],
        .welcomeFeatureBackupsSub:   [.english: "iPhone/iPad backups via Finder/iTunes",
                                      .italian: "Backup iPhone/iPad locali tramite Finder/iTunes",
                                      .french:  "Sauvegardes iPhone/iPad via Finder/iTunes",
                                      .spanish: "Copias de seguridad de iPhone/iPad via Finder/iTunes",
                                      .german:  "iPhone/iPad Backups über Finder/iTunes"],
        .welcomeFeaturePkgManagerSub:[.english: "Homebrew, npm, pnpm, yarn and pip cache",
                                      .italian: "Cache dei package manager",
                                      .french:  "Cache des gestionnaires de paquets",
                                      .spanish: "Caché de gestores de paquetes",
                                      .german:  "Cache der Paketverwaltungen"],
        .welcomeFeatureTrashSub:     [.english: "Files in the macOS Trash",
                                      .italian: "File nel Cestino di macOS",
                                      .french:  "Fichiers dans la Corbeille macOS",
                                      .spanish: "Archivos en la Papelera de macOS",
                                      .german:  "Dateien im macOS-Papierkorb"],

        // ── Permission banner ─────────────────────────────────────────────
        .permTitle:       [.english: "Some files require Full Disk Access",
                           .italian: "Alcuni file richiedono Accesso Completo al Disco",
                           .french:  "Certains fichiers nécessitent l'accès complet au disque",
                           .spanish: "Algunos archivos requieren Acceso Completo al Disco",
                           .german:  "Einige Dateien erfordern vollständigen Festplattenzugriff"],
        .permSubtitle:    [.english: "Items marked with 🔒 cannot be read. Grant access in System Settings.",
                           .italian: "Gli elementi con 🔒 non possono essere letti. Concedi l'accesso in Impostazioni di Sistema.",
                           .french:  "Les éléments avec 🔒 ne peuvent pas être lus. Accordez l'accès dans Réglages Système.",
                           .spanish: "Los elementos con 🔒 no se pueden leer. Otorga acceso en Configuración del Sistema.",
                           .german:  "Elemente mit 🔒 können nicht gelesen werden. Zugriff in den Systemeinstellungen gewähren."],
        .permOpenSettings:[.english: "Open Settings",     .italian: "Apri Impostazioni",   .french: "Ouvrir Réglages", .spanish: "Abrir Configuración", .german: "Einstellungen öffnen"],

        // ── Cleaning progress ─────────────────────────────────────────────
        .cleanTitle:     [.english: "Cleaning…",           .italian: "Pulizia in corso…",    .french: "Nettoyage en cours…",  .spanish: "Limpiando…",           .german: "Wird bereinigt…"],
        .cleanFreedSoFar:[.english: "Freed so far: ~%@",   .italian: "Liberati finora: ~%@", .french: "Libéré jusqu'ici : ~%@",.spanish: "Liberado hasta ahora: ~%@",.german: "Bisher freigegeben: ~%@"],

        // ── Done view ─────────────────────────────────────────────────────
        .doneTitle:      [.english: "Cleanup Complete!",   .italian: "Pulizia completata!",  .french: "Nettoyage terminé !",  .spanish: "¡Limpieza completada!", .german: "Bereinigung abgeschlossen!"],
        .doneFreedLabel: [.english: "Space freed:",        .italian: "Spazio liberato:",      .french: "Espace libéré :",      .spanish: "Espacio liberado:",      .german: "Freigegebener Speicher:"],
        .doneNewScan:    [.english: "New Scan",            .italian: "Nuova scansione",       .french: "Nouvelle analyse",     .spanish: "Nuevo escaneo",          .german: "Neuer Scan"],
        .doneSkippedFmt: [.english: "%d item(s) skipped due to missing permissions",
                          .italian: "%d element%@ saltati per mancanza di permessi",
                          .french:  "%d élément(s) ignoré(s) pour cause de permissions manquantes",
                          .spanish: "%d elemento(s) omitido(s) por falta de permisos",
                          .german:  "%d Element(e) übersprungen wegen fehlender Berechtigungen"],
        .doneOpenFullDisk:[.english: "Open System Settings → Full Disk Access",
                           .italian: "Apri Impostazioni di Sistema → Accesso completo al disco",
                           .french:  "Ouvrir Réglages Système → Accès complet au disque",
                           .spanish: "Abrir Configuración → Acceso completo al disco",
                           .german:  "Systemeinstellungen öffnen → Vollständiger Festplattenzugriff"],

        // ── Error ─────────────────────────────────────────────────────────
        .errorTitle: [.english: "Error",   .italian: "Errore",  .french: "Erreur",  .spanish: "Error", .german: "Fehler"],
        .errorRetry: [.english: "Retry",   .italian: "Riprova", .french: "Réessayer",.spanish: "Reintentar", .german: "Erneut versuchen"],

        // ── Category names ────────────────────────────────────────────────
        .catVSCode:       [.english: "VS Code",             .italian: "VS Code",              .french: "VS Code",              .spanish: "VS Code",             .german: "VS Code"],
        .catCursor:       [.english: "Cursor",              .italian: "Cursor",               .french: "Cursor",               .spanish: "Cursor",              .german: "Cursor"],
        .catXcode:        [.english: "Xcode",               .italian: "Xcode",                .french: "Xcode",                .spanish: "Xcode",               .german: "Xcode"],
        .catSimulators:   [.english: "Xcode Simulators",    .italian: "Simulatori Xcode",     .french: "Simulateurs Xcode",    .spanish: "Simuladores Xcode",   .german: "Xcode-Simulatoren"],
        .catHomebrew:     [.english: "Homebrew",            .italian: "Homebrew",             .french: "Homebrew",             .spanish: "Homebrew",            .german: "Homebrew"],
        .catNodeNpm:      [.english: "Node / npm / yarn",   .italian: "Node / npm / yarn",    .french: "Node / npm / yarn",    .spanish: "Node / npm / yarn",   .german: "Node / npm / yarn"],
        .catPython:       [.english: "Python / pip",        .italian: "Python / pip",         .french: "Python / pip",         .spanish: "Python / pip",        .german: "Python / pip"],
        .catBrowserCache: [.english: "Browser Cache",       .italian: "Cache Browser",        .french: "Cache Navigateur",     .spanish: "Caché del Navegador", .german: "Browser-Cache"],
        .catDownloads:    [.english: "Large Downloads",     .italian: "Download Grandi",      .french: "Téléchargements Volumineux", .spanish: "Descargas Grandes", .german: "Große Downloads"],
        .catSystemLogs:   [.english: "System Logs",         .italian: "Log di Sistema",       .french: "Journaux Système",     .spanish: "Registros del Sistema",.german: "Systemprotokolle"],
        .catiOSBackups:   [.english: "iOS Backups",         .italian: "Backup iOS",           .french: "Sauvegardes iOS",      .spanish: "Copias de seguridad iOS",.german: "iOS-Backups"],
        .catUnusedApps:   [.english: "Unused Apps",         .italian: "App Non Utilizzate",   .french: "Apps Inutilisées",     .spanish: "Apps sin usar",       .german: "Ungenutzte Apps"],
        .catOrphanedData: [.english: "Orphaned Data",       .italian: "Dati Orfani",          .french: "Données Orphelines",   .spanish: "Datos Huérfanos",     .german: "Verwaiste Daten"],
        .catSystemCache:  [.english: "System Cache",        .italian: "Cache di Sistema",     .french: "Cache Système",        .spanish: "Caché del Sistema",   .german: "Systemcache"],
        .catTrash:        [.english: "Trash",               .italian: "Cestino",              .french: "Corbeille",            .spanish: "Papelera",            .german: "Papierkorb"],
        .catDocker:       [.english: "Docker",              .italian: "Docker",               .french: "Docker",               .spanish: "Docker",              .german: "Docker"],
        .catMacOSUpdates: [.english: "macOS Updates",       .italian: "Aggiornamenti macOS",  .french: "Mises à jour macOS",   .spanish: "Actualizaciones macOS",.german: "macOS-Updates"],
        .catAppState:     [.english: "App State",           .italian: "Stato Applicazioni",   .french: "État des Apps",        .spanish: "Estado de las Apps",  .german: "App-Zustand"],
        .catJetBrains:    [.english: "JetBrains / Android",   .italian: "JetBrains / Android",   .french: "JetBrains / Android",   .spanish: "JetBrains / Android",  .german: "JetBrains / Android"],
        .catDevLanguages: [.english: "Dev Languages Cache",    .italian: "Cache Linguaggi Dev",   .french: "Cache Langages Dev",    .spanish: "Caché Lenguajes Dev",  .german: "Dev-Sprachen-Cache"],
        .catGitTmpPack:   [.english: "Git Temp Files",         .italian: "File Temp Git",         .french: "Fichiers Temp Git",      .spanish: "Archivos Temp Git",    .german: "Git-Temp-Dateien"],

        // ── Category descriptions ─────────────────────────────────────────
        .descVSCode:       [.english: "HTTP cache, compiled extension data, logs, workspace storage",
                            .italian: "Cache HTTP, dati compilati estensioni, log, storage workspace",
                            .french:  "Cache HTTP, données d'extensions compilées, journaux, stockage workspace",
                            .spanish: "Caché HTTP, datos de extensiones compiladas, registros, almacenamiento workspace",
                            .german:  "HTTP-Cache, kompilierte Erweiterungsdaten, Logs, Workspace-Speicher"],
        .descCursor:       [.english: "Cache and logs from Cursor (VS Code fork)",
                            .italian: "Cache e log di Cursor (fork VS Code)",
                            .french:  "Cache et journaux de Cursor (fork VS Code)",
                            .spanish: "Caché y registros de Cursor (fork de VS Code)",
                            .german:  "Cache und Protokolle von Cursor (VS Code Fork)"],
        .descXcode:        [.english: "DerivedData, build archives and unused simulators",
                            .italian: "DerivedData, archivi build e simulatori non utilizzati",
                            .french:  "DerivedData, archives de build et simulateurs inutilisés",
                            .spanish: "DerivedData, archivos de build y simuladores no utilizados",
                            .german:  "DerivedData, Build-Archive und nicht verwendete Simulatoren"],
        .descSimulators:   [.english: "Xcode simulator devices no longer needed",
                            .italian: "Dispositivi simulatori Xcode non più necessari",
                            .french:  "Appareils simulateurs Xcode dont vous n'avez plus besoin",
                            .spanish: "Dispositivos de simulador Xcode que ya no son necesarios",
                            .german:  "Nicht mehr benötigte Xcode-Simulatorgeräte"],
        .descHomebrew:     [.english: "Homebrew downloaded packages and cache",
                            .italian: "Download e pacchetti Homebrew in cache",
                            .french:  "Packages téléchargés et cache de Homebrew",
                            .spanish: "Paquetes descargados y caché de Homebrew",
                            .german:  "Heruntergeladene Pakete und Cache von Homebrew"],
        .descNodeNpm:      [.english: "npm cache, pnpm store and yarn cache",
                            .italian: "Cache npm, pnpm store e cache yarn",
                            .french:  "Cache npm, dépôt pnpm et cache yarn",
                            .spanish: "Caché de npm, almacén de pnpm y caché de yarn",
                            .german:  "npm-Cache, pnpm-Store und yarn-Cache"],
        .descPython:       [.english: "pip cache and downloaded packages",
                            .italian: "Cache pip e pacchetti scaricati",
                            .french:  "Cache pip et paquets téléchargés",
                            .spanish: "Caché de pip y paquetes descargados",
                            .german:  "pip-Cache und heruntergeladene Pakete"],
        .descBrowserCache: [.english: "Cache from Safari, Chrome, Firefox and Brave",
                            .italian: "Cache di Safari, Chrome, Firefox e Brave",
                            .french:  "Cache de Safari, Chrome, Firefox et Brave",
                            .spanish: "Caché de Safari, Chrome, Firefox y Brave",
                            .german:  "Cache von Safari, Chrome, Firefox und Brave"],
        .descDownloads:    [.english: "Files > 100 MB in the Downloads folder",
                            .italian: "File > 100 MB nella cartella Download",
                            .french:  "Fichiers > 100 Mo dans le dossier Téléchargements",
                            .spanish: "Archivos > 100 MB en la carpeta Descargas",
                            .german:  "Dateien > 100 MB im Download-Ordner"],
        .descSystemLogs:   [.english: "Application logs, crash reports, system logs",
                            .italian: "Log applicazioni, crash report, log di sistema",
                            .french:  "Journaux d'applications, rapports de plantage, journaux système",
                            .spanish: "Registros de aplicaciones, informes de fallos, registros del sistema",
                            .german:  "Anwendungsprotokolle, Absturzberichte, Systemprotokolle"],
        .desciOSBackups:   [.english: "Local iPhone/iPad backups via Finder/iTunes",
                            .italian: "Backup iPhone/iPad locali tramite Finder/iTunes",
                            .french:  "Sauvegardes locales iPhone/iPad via Finder/iTunes",
                            .spanish: "Copias de seguridad locales de iPhone/iPad via Finder/iTunes",
                            .german:  "Lokale iPhone/iPad-Backups über Finder/iTunes"],
        .descUnusedApps:   [.english: "Apps in /Applications not opened for more than 6 months",
                            .italian: "App in /Applications non aperte da oltre 6 mesi",
                            .french:  "Apps dans /Applications non ouvertes depuis plus de 6 mois",
                            .spanish: "Apps en /Applications no abiertas en más de 6 meses",
                            .german:  "Apps in /Applications, die seit mehr als 6 Monaten nicht geöffnet wurden"],
        .descOrphanedData: [.english: "Folders from removed apps remaining in Application Support, Caches and Containers",
                            .italian: "Cartelle di app rimosse rimaste in Application Support, Caches e Containers",
                            .french:  "Dossiers d'apps supprimées restant dans Application Support, Caches et Conteneurs",
                            .spanish: "Carpetas de apps eliminadas que quedaron en Application Support, Caches y Containers",
                            .german:  "Ordner entfernter Apps in Application Support, Caches und Containers"],
        .descSystemCache:  [.english: "System and application cache",
                            .italian: "Cache di sistema e delle applicazioni",
                            .french:  "Cache système et des applications",
                            .spanish: "Caché del sistema y de las aplicaciones",
                            .german:  "System- und Anwendungs-Cache"],
        .descTrash:        [.english: "Files in the macOS Trash",
                            .italian: "File nel Cestino di macOS",
                            .french:  "Fichiers dans la Corbeille macOS",
                            .spanish: "Archivos en la Papelera de macOS",
                            .german:  "Dateien im macOS-Papierkorb"],
        .descDocker:       [.english: "Docker images, containers and volumes",
                            .italian: "Immagini, container e volumi Docker",
                            .french:  "Images, conteneurs et volumes Docker",
                            .spanish: "Imágenes, contenedores y volúmenes de Docker",
                            .german:  "Docker-Images, Container und Volumes"],
        .descMacOSUpdates: [.english: "macOS installer files and firmware already applied",
                            .italian: "File installer macOS e firmware già applicati",
                            .french:  "Fichiers d'installation macOS et firmware déjà appliqués",
                            .spanish: "Archivos instaladores de macOS y firmware ya aplicados",
                            .german:  "macOS-Installationsdateien und bereits angewendete Firmware"],
        .descAppState:     [.english: "Saved application state and Resume data",
                            .italian: "Stato salvato delle applicazioni e dati Resume",
                            .french:  "État des applications sauvegardé et données de reprise",
                            .spanish: "Estado guardado de las aplicaciones y datos de reanudación",
                            .german:  "Gespeicherte Anwendungszustände und Resume-Daten"],
        .descJetBrains:    [.english: "JetBrains IDEs cache and logs, Android emulator AVDs and Gradle caches",
                            .italian: "Cache e log IDE JetBrains, AVD emulatore Android e cache Gradle",
                            .french:  "Cache et journaux des IDE JetBrains, AVD émulateur Android et caches Gradle",
                            .spanish: "Caché y registros de IDEs JetBrains, AVDs del emulador Android y cachés de Gradle",
                            .german:  "JetBrains-IDE-Cache und -Logs, Android-Emulator-AVDs und Gradle-Caches"],
        .descDevLanguages: [.english: "Rust (cargo), Go modules, Maven, Flutter pub-cache and Composer cache",
                            .italian: "Cache Rust (cargo), moduli Go, Maven, Flutter pub-cache e Composer",
                            .french:  "Cache Rust (cargo), modules Go, Maven, pub-cache Flutter et cache Composer",
                            .spanish: "Caché Rust (cargo), módulos Go, Maven, pub-cache de Flutter y Composer",
                            .german:  "Rust-Cache (cargo), Go-Module, Maven, Flutter-pub-Cache und Composer-Cache"],
        .descGitTmpPack:   [.english: "Orphaned tmp_pack_* files left in .git/objects/pack by interrupted gc or fetch operations",
                            .italian: "File tmp_pack_* orfani rimasti in .git/objects/pack da operazioni gc o fetch interrotte",
                            .french:  "Fichiers tmp_pack_* orphelins laissés dans .git/objects/pack par des opérations gc ou fetch interrompues",
                            .spanish: "Archivos tmp_pack_* huérfanos en .git/objects/pack dejados por operaciones gc o fetch interrumpidas",
                            .german:  "Verwaiste tmp_pack_*-Dateien in .git/objects/pack von unterbrochenen gc- oder fetch-Operationen"],

        // ── Settings ──────────────────────────────────────────────────────
        .settTitle:           [.english: "Settings",    .italian: "Impostazioni", .french: "Réglages",           .spanish: "Ajustes",       .german: "Einstellungen"],
        .settLanguageSection: [.english: "Language",    .italian: "Lingua",       .french: "Langue",             .spanish: "Idioma",        .german: "Sprache"],
        .settLanguageDesc:    [.english: "Choose the display language for Mac Cleaner.",
                               .italian: "Scegli la lingua di visualizzazione di Mac Cleaner.",
                               .french:  "Choisissez la langue d'affichage de Mac Cleaner.",
                               .spanish: "Elige el idioma de visualización de Mac Cleaner.",
                               .german:  "Wähle die Anzeigesprache von Mac Cleaner."],

        // ── Storage view ──────────────────────────────────────────────────
        .storTitle:       [.english: "Storage",            .italian: "Spazio di Archiviazione", .french: "Stockage",         .spanish: "Almacenamiento",    .german: "Speicher"],
        .storScanning:    [.english: "Calculating…",       .italian: "Calcolo…",                .french: "Calcul…",          .spanish: "Calculando…",       .german: "Berechnen…"],
        .storDiskLabel:   [.english: "Macintosh HD",       .italian: "Macintosh HD",            .french: "Macintosh HD",     .spanish: "Macintosh HD",      .german: "Macintosh HD"],
        .storApps:        [.english: "Applications",       .italian: "Applicazioni",            .french: "Applications",     .spanish: "Aplicaciones",      .german: "Programme"],
        .storDeveloper:   [.english: "Developer",          .italian: "Sviluppo",                .french: "Développement",    .spanish: "Desarrollo",        .german: "Entwicklung"],
        .storDocuments:   [.english: "Documents",          .italian: "Documenti",               .french: "Documents",        .spanish: "Documentos",        .german: "Dokumente"],
        .storPhotosVideos:[.english: "Photos & Videos",    .italian: "Foto e Video",            .french: "Photos et Vidéos", .spanish: "Fotos y Videos",    .german: "Fotos & Videos"],
        .storMusic:       [.english: "Music",              .italian: "Musica",                  .french: "Musique",          .spanish: "Música",            .german: "Musik"],
        .storMovies:      [.english: "Movies",             .italian: "Film e Filmati",          .french: "Films",            .spanish: "Películas",         .german: "Filme"],
        .storCaches:      [.english: "Caches",             .italian: "Cache",                   .french: "Caches",           .spanish: "Cachés",            .german: "Caches"],
        .storLogs:        [.english: "Logs",               .italian: "Log",                     .french: "Journaux",         .spanish: "Registros",         .german: "Protokolle"],
        .storiOSBackups:  [.english: "iOS Backups",        .italian: "Backup iOS",              .french: "Sauvegardes iOS",  .spanish: "Copias Seg. iOS",   .german: "iOS-Backups"],
        .storTrash:       [.english: "Trash",              .italian: "Cestino",                 .french: "Corbeille",        .spanish: "Papelera",          .german: "Papierkorb"],
        .storOther:       [.english: "Other",              .italian: "Altro",                   .french: "Autre",            .spanish: "Otro",              .german: "Sonstige"],
        .storSystem:      [.english: "System",             .italian: "Sistema",                 .french: "Système",          .spanish: "Sistema",           .german: "System"],
        .storAppData:     [.english: "App Data",           .italian: "Dati App",                .french: "Données App",      .spanish: "Datos de Apps",     .german: "App-Daten"],
        .storFree:        [.english: "Free",               .italian: "Libero",                  .french: "Libre",            .spanish: "Libre",             .german: "Frei"],
        .storTotalUsed:   [.english: "%@ of %@ used",     .italian: "%@ di %@ utilizzati",     .french: "%@ sur %@ utilisé",.spanish: "%@ de %@ utilizados",.german: "%@ von %@ belegt"],
        .storTotalFree:   [.english: "%@ available",       .italian: "%@ disponibili",           .french: "%@ disponibles",   .spanish: "%@ disponibles",    .german: "%@ verfügbar"],

        // ── About ─────────────────────────────────────────────────────────
        .aboutDeveloped:  [.english: "Developed by",      .italian: "Sviluppato da",    .french: "Développé par",   .spanish: "Desarrollado por",  .german: "Entwickelt von"],
        .aboutVersion:    [.english: "Version",           .italian: "Versione",         .french: "Version",         .spanish: "Versión",           .german: "Version"],

        // ── SpaceTree ─────────────────────────────────────────────────────
        .treeTitle:              [.english: "Disk Analysis",       .italian: "Analisi Disco",           .french: "Analyse Disque",           .spanish: "Análisis de Disco",       .german: "Festplattenanalyse"],
        .treeScanning:           [.english: "Scanning disk…",      .italian: "Scansione disco…",        .french: "Analyse du disque…",       .spanish: "Analizando disco…",       .german: "Festplatte wird gescannt…"],
        .treeNoData:             [.english: "Run scan to see disk usage", .italian: "Avvia la scansione per vedere l'utilizzo del disco", .french: "Lancez l'analyse pour voir l'utilisation", .spanish: "Inicia el escaneo para ver el uso del disco", .german: "Scan starten, um die Festplattennutzung anzuzeigen"],
        .treeHomeVolume:         [.english: "Home Volume",         .italian: "Volume Home",             .french: "Volume Home",              .spanish: "Volumen Home",            .german: "Home-Volume"],
        .treeFreeSpace:          [.english: "Free Space",          .italian: "Spazio Libero",           .french: "Espace Libre",             .spanish: "Espacio Libre",           .german: "Freier Speicher"],
        .treeDeleteConfirmTitle: [.english: "Delete",              .italian: "Elimina",                 .french: "Supprimer",                .spanish: "Eliminar",                .german: "Löschen"],
        .treeDeleteConfirmFmt:   [.english: "Are you sure you want to permanently delete \"%@\" (%@)?",
                                  .italian: "Vuoi eliminare definitivamente \"%@\" (%@)?",
                                  .french:  "Voulez-vous vraiment supprimer définitivement « %@ » (%@) ?",
                                  .spanish: "¿Seguro que quieres eliminar permanentemente \"%@\" (%@)?",
                                  .german:  "Möchtest du \"%@\" (%@) wirklich endgültig löschen?"],
        .treeDeleteConfirmMsg:   [.english: "This action cannot be undone.",
                                  .italian: "Questa azione non può essere annullata.",
                                  .french:  "Cette action est irréversible.",
                                  .spanish: "Esta acción no se puede deshacer.",
                                  .german:  "Diese Aktion kann nicht rückgängig gemacht werden."],
        .treeDeleteBtn:          [.english: "Delete",     .italian: "Elimina",   .french: "Supprimer",  .spanish: "Eliminar", .german: "Löschen"],
        .treeCancelBtn:          [.english: "Cancel",     .italian: "Annulla",   .french: "Annuler",    .spanish: "Cancelar", .german: "Abbrechen"],
        .treeDeletedFmt:         [.english: "Deleted \"%@\"",  .italian: "Eliminato \"%@\"", .french: "Supprimé « %@ »", .spanish: "Eliminado \"%@\"", .german: "\"%@\" gelöscht"],
        .treeDeleteErrorFmt:     [.english: "Error deleting \"%@\"", .italian: "Errore nell'eliminare \"%@\"", .french: "Erreur lors de la suppression de « %@ »", .spanish: "Error al eliminar \"%@\"", .german: "Fehler beim Löschen von \"%@\""],
    ]
}
