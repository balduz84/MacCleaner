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
    case doneTitle, doneTitleWarnings, doneFreedLabel, doneShowResults
    case doneTrashedFmt, doneFailedFmt   // use with String(format:, size / count)
    case failPermission, doneDiskFreeFmt   // doneDiskFreeFmt: before, after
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

    // ── Extended features (uninstaller, system, new scanners) ─────────────
    case tabApps, tabSystem, catLanguageFiles, catNodeModules
    case catGitWorktrees, catMailAttachments, catTempFiles, catLaunchAgents
    case catDuplicates, catLargeFiles, descLanguageFiles, descNodeModules
    case descGitWorktrees, descMailAttachments, descTempFiles, descLaunchAgents
    case descDuplicates, descLargeFiles, resApplication, resPreferences
    case resApplicationSupport, resCaches, resHTTPStorages, resLogs
    case resCrashReports, resSavedState, resContainers, resGroupContainers
    case resCookies, resLaunchAgents, resWebKit, launchScopeUser
    case launchScopeGlobal, launchScopeDaemon, maintFreeMemory, maintFreeMemoryDesc
    case maintFlushDNS, maintFlushDNSDesc, maintRebuildSpotlight, maintRebuildSpotlightDesc
    case maintRebuildLaunchServices, maintRebuildLaunchServicesDesc, maintClearFontCache, maintClearFontCacheDesc
    case maintClearClipboard, maintClearClipboardDesc, maintClearRecentItems, maintClearRecentItemsDesc
    case maintRestartFinder, maintRestartFinderDesc, maintRestartDock, maintRestartDockDesc
    case maintThinSnapshots, maintThinSnapshotsDesc, maintQuitBackgroundApps, maintQuitBackgroundAppsDesc
    case maintEmptyTrash, maintEmptyTrashDesc, uninTitle, uninSubtitle
    case uninSearch, uninScanning, uninSelectPrompt, uninResiduals
    case uninScanResiduals, uninUninstallFmt, uninConfirmTitle, uninConfirmMsgFmt
    case uninConfirm, uninCancel, uninDoneFmt, uninFailedFmt
    case uninSystemApp, uninVersion, uninLastUsed, uninShowInFinder
    case uninAppsFoundFmt, uninKeepApp, sysTitle, sysMonitor
    case sysProcesses, sysStartup, sysMaintenance, sysCPU
    case sysMemory, sysDisk, sysSwap, sysUptime
    case sysLoad, sysProcessCount, sysAppMemory, sysWired
    case sysCompressed, sysPressure, sysQuit, sysForceQuit
    case sysNoProcesses, sysOnlyApps, sysEnabled, sysDisabled
    case sysOrphaned, sysEnable, sysDisable, sysRemove
    case sysReadOnly, sysNoStartup, sysRun, sysAdminBadge
    case sysRunningTask, sysOrphanHint, settSafetySection, settMoveToTrash
    case settMoveToTrashDesc, settLogDeletions, settLogDeletionsDesc, settScannersSection
    case settScannersDesc, settThresholds, settThresholdsDesc, settExclusions
    case settExclusionsDesc, settAddExclusion, settNoExclusions, settLogSection
    case settOpenLog, settClearLog, settLogEmpty, settLogTotalFmt
    case settUnusedAppMonths, settDownloadMinMB, settLargeFileMinMB, settNodeModulesDays
    case settWorktreeDays, settDuplicateMinMB, settMonthsUnit, settDaysUnit
    case settMBUnit, settDuplicatesWarning

    // ── Clean flow: list, sidebar, action bar, confirmation ───────────
    case sortSizeDesc, sortSizeAsc, sortNameAsc, sortNameDesc, sortLastUsed
    case searchPlaceholder, searchNoResultsFmt
    case itemSafeHelp, itemReviewHelp, itemRevealInFinder, itemExclude
    case sideSelectedOfFmt
    case btnClean, barNothingSelected, barSelectedFmt, barModeTrash, barModePermanent
    case confirmTitleFmt, confirmMsgTrash, confirmMsgPermanent, confirmMsgTrashItem, confirmMsgReviewFmt

    // ── Storage breakdown, clean tab extras, dynamic item names ───────
    case storCloud, storHomeOther, storPendingUpdate, storUnreadable
    case storDescApps, storDescDocuments, storDescDeveloper, storDescAppData
    case storDescCloud, storDescCaches, storDescLogs, storDescPhotos
    case storDescMusic, storDescMovies, storDescBackups, storDescTrash
    case storDescSystem, storDescPendingUpdate, storDescHomeOther, storDescUnreadable
    case storDataSectionFmt, storMacOSSectionFmt, storMacOSNote, storMeasuringFmt
    case storOpenInAnalysis, storVolSystem, storVolSystemDesc, storVolPreboot
    case storVolPrebootDesc, storVolVM, storVolVMDesc, storVolRecovery
    case storVolRecoveryDesc, storVolOther, storVolOtherDesc, sideWhatUsesSpace
    case itemElementsOne, barSelectedOneFmt, confirmTitleOneFmt, dynLanguagesFmt
    case dynCodeSignFmt, dynCopyOfFmt, dynIdleFmt, dynOrphaned
    case dynDaysOldFmt, dynToday, dynMissingBinaryFmt, dynBuildOutputFmt
    case catBuildArtifacts, descBuildArtifacts, treeHint, treeTrashConfirmFmt
    case treeSizeLegend, treeAccessDenied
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

    /// Lookup for code that runs off the main actor, such as the scanners
    /// naming the items they find: reads the chosen language straight from
    /// `UserDefaults`, which is thread-safe.
    static func localized(_ key: LKey) -> String {
        let saved = UserDefaults.standard.string(forKey: "appLanguage") ?? "en"
        return L10nTable.string(for: key, lang: AppLanguage(rawValue: saved) ?? .english)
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
        .doneTitleWarnings:[.english: "Cleanup finished with warnings", .italian: "Pulizia completata con avvisi", .french: "Nettoyage terminé avec des avertissements", .spanish: "Limpieza completada con avisos", .german: "Bereinigung mit Warnungen abgeschlossen"],
        .doneShowResults:[.english: "Show Results",        .italian: "Mostra risultati",      .french: "Afficher les résultats", .spanish: "Mostrar resultados",   .german: "Ergebnisse anzeigen"],
        .doneTrashedFmt: [.english: "%@ moved to the Trash: empty it to get the space back.",
                          .italian: "%@ spostati nel Cestino: svuotalo per recuperare lo spazio.",
                          .french:  "%@ déplacés dans la Corbeille : videz-la pour récupérer l'espace.",
                          .spanish: "%@ movidos a la Papelera: vacíala para recuperar el espacio.",
                          .german:  "%@ in den Papierkorb verschoben: Leeren Sie ihn, um den Speicher freizugeben."],
        .doneFailedFmt:  [.english: "Not fully cleaned: %ld",
                          .italian: "Non puliti del tutto: %ld",
                          .french:  "Pas entièrement nettoyés : %ld",
                          .spanish: "No limpiados por completo: %ld",
                          .german:  "Nicht vollständig bereinigt: %ld"],
        .doneDiskFreeFmt:[.english: "Free space on disk: %@ → %@", .italian: "Spazio libero sul disco: %@ → %@", .french: "Espace libre sur le disque : %@ → %@", .spanish: "Espacio libre en disco: %@ → %@", .german: "Freier Speicher auf dem Volume: %@ → %@"],
        .failPermission: [.english: "Permission denied", .italian: "Permesso negato", .french: "Autorisation refusée", .spanish: "Permiso denegado", .german: "Zugriff verweigert"],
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

        // ── Extended features ─────────────────────────────────────────────
        .tabApps: [.english: "Apps", .italian: "App", .french: "Apps", .spanish: "Apps", .german: "Apps"],
        .tabSystem: [.english: "System", .italian: "Sistema", .french: "Système", .spanish: "Sistema", .german: "System"],
        .catLanguageFiles: [.english: "Language Files", .italian: "File di Lingua", .french: "Fichiers de Langue", .spanish: "Archivos de Idioma", .german: "Sprachdateien"],
        .catNodeModules: [.english: "node_modules", .italian: "node_modules", .french: "node_modules", .spanish: "node_modules", .german: "node_modules"],
        .catGitWorktrees: [.english: "Git Worktrees", .italian: "Worktree Git", .french: "Worktrees Git", .spanish: "Worktrees de Git", .german: "Git-Worktrees"],
        .catMailAttachments: [.english: "Mail Attachments", .italian: "Allegati Mail", .french: "Pièces jointes Mail", .spanish: "Adjuntos de Mail", .german: "Mail-Anhänge"],
        .catTempFiles: [.english: "Temporary Files", .italian: "File Temporanei", .french: "Fichiers Temporaires", .spanish: "Archivos Temporales", .german: "Temporäre Dateien"],
        .catLaunchAgents: [.english: "Orphaned Launch Agents", .italian: "Launch Agent Orfani", .french: "Agents de Lancement Orphelins", .spanish: "Agentes de Inicio Huérfanos", .german: "Verwaiste Launch Agents"],
        .catDuplicates: [.english: "Duplicate Files", .italian: "File Duplicati", .french: "Fichiers en Double", .spanish: "Archivos Duplicados", .german: "Doppelte Dateien"],
        .catLargeFiles: [.english: "Large Files", .italian: "File Grandi", .french: "Fichiers Volumineux", .spanish: "Archivos Grandes", .german: "Große Dateien"],
        .descLanguageFiles: [.english: "Unused localisations (.lproj) inside installed apps. English and your own languages are always kept, but removing them breaks the app signature — some apps then ask to be reinstalled.", .italian: "Localizzazioni inutilizzate (.lproj) nelle app installate. Inglese e le tue lingue restano sempre, ma rimuoverle invalida la firma dell'app: alcune app vanno reinstallate.", .french: "Localisations inutilisées (.lproj) dans les apps installées. L'anglais et vos langues sont conservés, mais leur suppression invalide la signature : certaines apps devront être réinstallées.", .spanish: "Localizaciones sin usar (.lproj) en las apps instaladas. El inglés y tus idiomas se conservan, pero eliminarlas invalida la firma: algunas apps habrá que reinstalarlas.", .german: "Ungenutzte Lokalisierungen (.lproj) in installierten Apps. Englisch und deine Sprachen bleiben erhalten, doch das Entfernen bricht die App-Signatur — manche Apps müssen neu installiert werden."],
        .descNodeModules: [.english: "node_modules of projects untouched for a long time — restore with npm install", .italian: "node_modules di progetti fermi da tempo — si ripristinano con npm install", .french: "node_modules de projets inactifs depuis longtemps — restaurés par npm install", .spanish: "node_modules de proyectos inactivos hace tiempo — se restauran con npm install", .german: "node_modules lange unberührter Projekte — mit npm install wiederherstellbar"],
        .descGitWorktrees: [.english: "Stale or orphaned Git worktrees left behind by feature branches and coding agents", .italian: "Worktree Git obsoleti o orfani lasciati da branch di lavoro e agenti di coding", .french: "Worktrees Git obsolètes ou orphelins laissés par des branches et des agents", .spanish: "Worktrees de Git obsoletos o huérfanos dejados por ramas y agentes", .german: "Veraltete oder verwaiste Git-Worktrees von Feature-Branches und Coding-Agents"],
        .descMailAttachments: [.english: "Attachment copies saved by Mail outside the message store — the messages stay intact", .italian: "Copie degli allegati salvate da Mail fuori dall'archivio — i messaggi restano intatti", .french: "Copies de pièces jointes hors de la base de Mail — les messages restent intacts", .spanish: "Copias de adjuntos fuera del almacén de Mail — los mensajes quedan intactos", .german: "Anhangkopien außerhalb des Mail-Speichers — die Nachrichten bleiben unberührt"],
        .descTempFiles: [.english: "Files in /tmp and /private/var/folders untouched for more than two days", .italian: "File in /tmp e /private/var/folders non toccati da più di due giorni", .french: "Fichiers dans /tmp et /private/var/folders inchangés depuis plus de deux jours", .spanish: "Archivos en /tmp y /private/var/folders sin tocar desde hace más de dos días", .german: "Dateien in /tmp und /private/var/folders, seit über zwei Tagen unberührt"],
        .descLaunchAgents: [.english: "Login items pointing at a binary that no longer exists — macOS retries them at every login", .italian: "Elementi di login che puntano a un binario inesistente — macOS li ritenta a ogni accesso", .french: "Éléments de connexion pointant vers un binaire absent — macOS réessaie à chaque ouverture", .spanish: "Elementos de inicio que apuntan a un binario inexistente — macOS lo reintenta en cada sesión", .german: "Login-Objekte, die auf eine fehlende Binärdatei zeigen — macOS versucht es bei jeder Anmeldung"],
        .descDuplicates: [.english: "Byte-identical files in Downloads, Documents and Desktop — the newest copy is always kept", .italian: "File identici in Download, Documenti e Scrivania — la copia più recente viene sempre mantenuta", .french: "Fichiers identiques dans Téléchargements, Documents et Bureau — la copie la plus récente est conservée", .spanish: "Archivos idénticos en Descargas, Documentos y Escritorio — se conserva la copia más reciente", .german: "Bytegleiche Dateien in Downloads, Dokumente und Schreibtisch — die neueste Kopie bleibt erhalten"],
        .descLargeFiles: [.english: "Files above the size threshold across your personal folders", .italian: "File oltre la soglia di dimensione nelle tue cartelle personali", .french: "Fichiers dépassant le seuil de taille dans vos dossiers personnels", .spanish: "Archivos por encima del umbral de tamaño en tus carpetas personales", .german: "Dateien über der Größenschwelle in deinen persönlichen Ordnern"],
        .resApplication: [.english: "Application", .italian: "Applicazione", .french: "Application", .spanish: "Aplicación", .german: "Programm"],
        .resPreferences: [.english: "Preferences", .italian: "Preferenze", .french: "Préférences", .spanish: "Preferencias", .german: "Einstellungen"],
        .resApplicationSupport: [.english: "Application Support", .italian: "Application Support", .french: "Application Support", .spanish: "Application Support", .german: "Application Support"],
        .resCaches: [.english: "Caches", .italian: "Cache", .french: "Caches", .spanish: "Cachés", .german: "Caches"],
        .resHTTPStorages: [.english: "Web Storage", .italian: "Storage Web", .french: "Stockage Web", .spanish: "Almacenamiento Web", .german: "Web-Speicher"],
        .resLogs: [.english: "Logs", .italian: "Log", .french: "Journaux", .spanish: "Registros", .german: "Protokolle"],
        .resCrashReports: [.english: "Crash Reports", .italian: "Report di Crash", .french: "Rapports de Plantage", .spanish: "Informes de Fallo", .german: "Absturzberichte"],
        .resSavedState: [.english: "Saved State", .italian: "Stato Salvato", .french: "État Enregistré", .spanish: "Estado Guardado", .german: "Gespeicherter Zustand"],
        .resContainers: [.english: "Containers", .italian: "Container", .french: "Conteneurs", .spanish: "Contenedores", .german: "Container"],
        .resGroupContainers: [.english: "Group Containers", .italian: "Group Container", .french: "Conteneurs de Groupe", .spanish: "Contenedores de Grupo", .german: "Gruppen-Container"],
        .resCookies: [.english: "Cookies", .italian: "Cookie", .french: "Cookies", .spanish: "Cookies", .german: "Cookies"],
        .resLaunchAgents: [.english: "Launch Agents", .italian: "Launch Agent", .french: "Agents de Lancement", .spanish: "Agentes de Inicio", .german: "Launch Agents"],
        .resWebKit: [.english: "WebKit Data", .italian: "Dati WebKit", .french: "Données WebKit", .spanish: "Datos de WebKit", .german: "WebKit-Daten"],
        .launchScopeUser: [.english: "User Agent", .italian: "Agent Utente", .french: "Agent Utilisateur", .spanish: "Agente de Usuario", .german: "Benutzer-Agent"],
        .launchScopeGlobal: [.english: "System Agent", .italian: "Agent di Sistema", .french: "Agent Système", .spanish: "Agente del Sistema", .german: "System-Agent"],
        .launchScopeDaemon: [.english: "System Daemon", .italian: "Daemon di Sistema", .french: "Démon Système", .spanish: "Demonio del Sistema", .german: "System-Daemon"],
        .maintFreeMemory: [.english: "Free Memory", .italian: "Libera Memoria", .french: "Libérer la Mémoire", .spanish: "Liberar Memoria", .german: "Speicher freigeben"],
        .maintFreeMemoryDesc: [.english: "Purge inactive RAM back to the system", .italian: "Restituisce al sistema la RAM inattiva", .french: "Rend la RAM inactive au système", .spanish: "Devuelve al sistema la RAM inactiva", .german: "Gibt inaktiven RAM an das System zurück"],
        .maintFlushDNS: [.english: "Flush DNS Cache", .italian: "Svuota Cache DNS", .french: "Vider le Cache DNS", .spanish: "Vaciar Caché DNS", .german: "DNS-Cache leeren"],
        .maintFlushDNSDesc: [.english: "Fixes stale name resolution after a network change", .italian: "Risolve i nomi non aggiornati dopo un cambio di rete", .french: "Corrige la résolution de noms obsolète", .spanish: "Corrige la resolución de nombres obsoleta", .german: "Behebt veraltete Namensauflösung"],
        .maintRebuildSpotlight: [.english: "Rebuild Spotlight Index", .italian: "Ricostruisci Indice Spotlight", .french: "Reconstruire l'Index Spotlight", .spanish: "Reconstruir Índice Spotlight", .german: "Spotlight-Index neu aufbauen"],
        .maintRebuildSpotlightDesc: [.english: "Fixes broken search results — reindexing takes a while", .italian: "Ripara la ricerca — la reindicizzazione richiede tempo", .french: "Répare la recherche — la réindexation prend du temps", .spanish: "Repara la búsqueda — la reindexación tarda", .german: "Repariert die Suche — die Neuindizierung dauert"],
        .maintRebuildLaunchServices: [.english: "Rebuild Launch Services", .italian: "Ricostruisci Launch Services", .french: "Reconstruire Launch Services", .spanish: "Reconstruir Launch Services", .german: "Launch Services neu aufbauen"],
        .maintRebuildLaunchServicesDesc: [.english: "Removes duplicate entries from the Open With menu", .italian: "Elimina i duplicati dal menu Apri con", .french: "Supprime les doublons du menu Ouvrir avec", .spanish: "Elimina duplicados del menú Abrir con", .german: "Entfernt Duplikate aus dem Menü „Öffnen mit“"],
        .maintClearFontCache: [.english: "Clear Font Cache", .italian: "Svuota Cache Font", .french: "Vider le Cache des Polices", .spanish: "Vaciar Caché de Fuentes", .german: "Schrift-Cache leeren"],
        .maintClearFontCacheDesc: [.english: "Fixes garbled or missing fonts — restart afterwards", .italian: "Ripara font corrotti o mancanti — poi riavvia", .french: "Répare les polices corrompues — redémarrez ensuite", .spanish: "Repara fuentes dañadas — reinicia después", .german: "Repariert fehlerhafte Schriften — danach neu starten"],
        .maintClearClipboard: [.english: "Clear Clipboard", .italian: "Svuota Appunti", .french: "Vider le Presse-papiers", .spanish: "Vaciar Portapapeles", .german: "Zwischenablage leeren"],
        .maintClearClipboardDesc: [.english: "Drops whatever was last copied", .italian: "Elimina l'ultimo contenuto copiato", .french: "Supprime le dernier contenu copié", .spanish: "Elimina lo último copiado", .german: "Verwirft den zuletzt kopierten Inhalt"],
        .maintClearRecentItems: [.english: "Clear Recent Items", .italian: "Cancella Elementi Recenti", .french: "Effacer les Éléments Récents", .spanish: "Borrar Elementos Recientes", .german: "Zuletzt benutzte Objekte löschen"],
        .maintClearRecentItemsDesc: [.english: "Empties the recent documents and servers lists", .italian: "Svuota le liste di documenti e server recenti", .french: "Vide les listes de documents et serveurs récents", .spanish: "Vacía las listas de documentos y servidores recientes", .german: "Leert die Listen zuletzt benutzter Dokumente und Server"],
        .maintRestartFinder: [.english: "Restart Finder", .italian: "Riavvia Finder", .french: "Redémarrer le Finder", .spanish: "Reiniciar Finder", .german: "Finder neu starten"],
        .maintRestartFinderDesc: [.english: "Clears a stuck or unresponsive Finder", .italian: "Sblocca un Finder bloccato o lento", .french: "Débloque un Finder figé", .spanish: "Desbloquea un Finder colgado", .german: "Behebt einen hängenden Finder"],
        .maintRestartDock: [.english: "Restart Dock", .italian: "Riavvia Dock", .french: "Redémarrer le Dock", .spanish: "Reiniciar Dock", .german: "Dock neu starten"],
        .maintRestartDockDesc: [.english: "Fixes missing or duplicated Dock icons", .italian: "Ripara icone del Dock mancanti o duplicate", .french: "Répare les icônes du Dock manquantes", .spanish: "Repara iconos del Dock ausentes o duplicados", .german: "Repariert fehlende oder doppelte Dock-Symbole"],
        .maintThinSnapshots: [.english: "Thin Local Snapshots", .italian: "Riduci Snapshot Locali", .french: "Alléger les Instantanés Locaux", .spanish: "Reducir Instantáneas Locales", .german: "Lokale Snapshots ausdünnen"],
        .maintThinSnapshotsDesc: [.english: "Releases the purgeable space held by Time Machine", .italian: "Libera lo spazio eliminabile occupato da Time Machine", .french: "Libère l'espace purgeable de Time Machine", .spanish: "Libera el espacio purgable de Time Machine", .german: "Gibt den von Time Machine belegten löschbaren Speicher frei"],
        .maintQuitBackgroundApps: [.english: "Quit Background Apps", .italian: "Chiudi App in Background", .french: "Quitter les Apps en Arrière-plan", .spanish: "Cerrar Apps en Segundo Plano", .german: "Hintergrund-Apps beenden"],
        .maintQuitBackgroundAppsDesc: [.english: "Asks every app except the front one to quit", .italian: "Chiede a tutte le app tranne quella in primo piano di uscire", .french: "Demande à toutes les apps sauf celle au premier plan de quitter", .spanish: "Pide salir a todas las apps salvo la activa", .german: "Bittet alle Apps außer der vordersten zu beenden"],
        .maintEmptyTrash: [.english: "Empty Trash", .italian: "Svuota Cestino", .french: "Vider la Corbeille", .spanish: "Vaciar Papelera", .german: "Papierkorb leeren"],
        .maintEmptyTrashDesc: [.english: "Permanently removes everything in the Trash", .italian: "Elimina definitivamente tutto il contenuto del Cestino", .french: "Supprime définitivement le contenu de la Corbeille", .spanish: "Elimina definitivamente todo lo de la Papelera", .german: "Löscht den gesamten Papierkorb-Inhalt endgültig"],
        .uninTitle: [.english: "App Uninstaller", .italian: "Disinstalla App", .french: "Désinstalleur d'Apps", .spanish: "Desinstalador de Apps", .german: "App-Deinstallation"],
        .uninSubtitle: [.english: "Remove an app together with every file it left behind", .italian: "Rimuove un'app insieme a tutti i file che ha lasciato", .french: "Supprime une app et tous les fichiers qu'elle a laissés", .spanish: "Elimina una app junto con todos los archivos que dejó", .german: "Entfernt eine App samt aller zurückgelassenen Dateien"],
        .uninSearch: [.english: "Search apps…", .italian: "Cerca app…", .french: "Rechercher des apps…", .spanish: "Buscar apps…", .german: "Apps suchen…"],
        .uninScanning: [.english: "Scanning applications…", .italian: "Scansione applicazioni…", .french: "Analyse des applications…", .spanish: "Escaneando aplicaciones…", .german: "Programme werden gescannt…"],
        .uninSelectPrompt: [.english: "Select an app to see what it leaves behind", .italian: "Seleziona un'app per vedere cosa lascia sul disco", .french: "Sélectionnez une app pour voir ce qu'elle laisse", .spanish: "Selecciona una app para ver qué deja atrás", .german: "Wähle eine App, um ihre Rückstände zu sehen"],
        .uninResiduals: [.english: "Leftover files", .italian: "File residui", .french: "Fichiers résiduels", .spanish: "Archivos residuales", .german: "Verbliebene Dateien"],
        .uninScanResiduals: [.english: "Looking for leftovers…", .italian: "Ricerca dei residui…", .french: "Recherche des résidus…", .spanish: "Buscando residuos…", .german: "Suche nach Rückständen…"],
        .uninUninstallFmt: [.english: "Uninstall (%@)", .italian: "Disinstalla (%@)", .french: "Désinstaller (%@)", .spanish: "Desinstalar (%@)", .german: "Deinstallieren (%@)"],
        .uninConfirmTitle: [.english: "Move these items to the Trash?", .italian: "Spostare questi elementi nel Cestino?", .french: "Déplacer ces éléments vers la Corbeille ?", .spanish: "¿Mover estos elementos a la Papelera?", .german: "Diese Objekte in den Papierkorb legen?"],
        .uninConfirmMsgFmt: [.english: "%d item(s), %@ in total. Everything goes to the Trash, so you can put it back.", .italian: "%d element(i), %@ in totale. Tutto finisce nel Cestino, puoi ripristinarlo.", .french: "%d élément(s), %@ au total. Tout va à la Corbeille, vous pouvez restaurer.", .spanish: "%d elemento(s), %@ en total. Todo va a la Papelera, puedes restaurarlo.", .german: "%d Objekt(e), insgesamt %@. Alles landet im Papierkorb und ist wiederherstellbar."],
        .uninConfirm: [.english: "Move to Trash", .italian: "Sposta nel Cestino", .french: "Mettre à la Corbeille", .spanish: "Mover a la Papelera", .german: "In den Papierkorb"],
        .uninCancel: [.english: "Cancel", .italian: "Annulla", .french: "Annuler", .spanish: "Cancelar", .german: "Abbrechen"],
        .uninDoneFmt: [.english: "Removed %d item(s) — %@ freed", .italian: "Rimossi %d element(i) — %@ liberati", .french: "%d élément(s) supprimé(s) — %@ libérés", .spanish: "%d elemento(s) eliminados — %@ liberados", .german: "%d Objekt(e) entfernt — %@ freigegeben"],
        .uninFailedFmt: [.english: "%d item(s) could not be removed", .italian: "%d element(i) non rimossi", .french: "%d élément(s) non supprimés", .spanish: "%d elemento(s) no eliminados", .german: "%d Objekt(e) konnten nicht entfernt werden"],
        .uninSystemApp: [.english: "Built into macOS — cannot be uninstalled", .italian: "Inclusa in macOS — non disinstallabile", .french: "Intégrée à macOS — non désinstallable", .spanish: "Incluida en macOS — no desinstalable", .german: "Teil von macOS — nicht deinstallierbar"],
        .uninVersion: [.english: "Version", .italian: "Versione", .french: "Version", .spanish: "Versión", .german: "Version"],
        .uninLastUsed: [.english: "Last used", .italian: "Ultimo utilizzo", .french: "Dernière utilisation", .spanish: "Último uso", .german: "Zuletzt benutzt"],
        .uninShowInFinder: [.english: "Show in Finder", .italian: "Mostra nel Finder", .french: "Afficher dans le Finder", .spanish: "Mostrar en Finder", .german: "Im Finder zeigen"],
        .uninAppsFoundFmt: [.english: "%d apps · %@", .italian: "%d app · %@", .french: "%d apps · %@", .spanish: "%d apps · %@", .german: "%d Apps · %@"],
        .uninKeepApp: [.english: "Leftovers only (keep the app)", .italian: "Solo residui (mantieni l'app)", .french: "Résidus seulement (garder l'app)", .spanish: "Solo residuos (conservar la app)", .german: "Nur Rückstände (App behalten)"],
        .sysTitle: [.english: "System", .italian: "Sistema", .french: "Système", .spanish: "Sistema", .german: "System"],
        .sysMonitor: [.english: "Monitor", .italian: "Monitor", .french: "Moniteur", .spanish: "Monitor", .german: "Monitor"],
        .sysProcesses: [.english: "Processes", .italian: "Processi", .french: "Processus", .spanish: "Procesos", .german: "Prozesse"],
        .sysStartup: [.english: "Start-up Items", .italian: "Elementi di Avvio", .french: "Éléments de Démarrage", .spanish: "Elementos de Inicio", .german: "Startobjekte"],
        .sysMaintenance: [.english: "Maintenance", .italian: "Manutenzione", .french: "Maintenance", .spanish: "Mantenimiento", .german: "Wartung"],
        .sysCPU: [.english: "CPU", .italian: "CPU", .french: "Processeur", .spanish: "CPU", .german: "CPU"],
        .sysMemory: [.english: "Memory", .italian: "Memoria", .french: "Mémoire", .spanish: "Memoria", .german: "Speicher"],
        .sysDisk: [.english: "Disk", .italian: "Disco", .french: "Disque", .spanish: "Disco", .german: "Festplatte"],
        .sysSwap: [.english: "Swap", .italian: "Swap", .french: "Swap", .spanish: "Swap", .german: "Auslagerung"],
        .sysUptime: [.english: "Uptime", .italian: "Acceso da", .french: "Temps de fonctionnement", .spanish: "Tiempo encendido", .german: "Betriebszeit"],
        .sysLoad: [.english: "Load average", .italian: "Carico medio", .french: "Charge moyenne", .spanish: "Carga media", .german: "Durchschnittslast"],
        .sysProcessCount: [.english: "Processes", .italian: "Processi", .french: "Processus", .spanish: "Procesos", .german: "Prozesse"],
        .sysAppMemory: [.english: "App", .italian: "App", .french: "Apps", .spanish: "Apps", .german: "Apps"],
        .sysWired: [.english: "Wired", .italian: "Riservata", .french: "Réservée", .spanish: "Reservada", .german: "Reserviert"],
        .sysCompressed: [.english: "Compressed", .italian: "Compressa", .french: "Compressée", .spanish: "Comprimida", .german: "Komprimiert"],
        .sysPressure: [.english: "Memory pressure", .italian: "Pressione memoria", .french: "Pression mémoire", .spanish: "Presión de memoria", .german: "Speicherdruck"],
        .sysQuit: [.english: "Quit", .italian: "Esci", .french: "Quitter", .spanish: "Salir", .german: "Beenden"],
        .sysForceQuit: [.english: "Force Quit", .italian: "Uscita forzata", .french: "Forcer à quitter", .spanish: "Forzar salida", .german: "Sofort beenden"],
        .sysNoProcesses: [.english: "No processes to show", .italian: "Nessun processo da mostrare", .french: "Aucun processus à afficher", .spanish: "No hay procesos que mostrar", .german: "Keine Prozesse"],
        .sysOnlyApps: [.english: "Apps only", .italian: "Solo app", .french: "Apps uniquement", .spanish: "Solo apps", .german: "Nur Apps"],
        .sysEnabled: [.english: "Enabled", .italian: "Attivo", .french: "Activé", .spanish: "Activado", .german: "Aktiv"],
        .sysDisabled: [.english: "Disabled", .italian: "Disattivato", .french: "Désactivé", .spanish: "Desactivado", .german: "Deaktiviert"],
        .sysOrphaned: [.english: "Broken", .italian: "Non valido", .french: "Cassé", .spanish: "Roto", .german: "Defekt"],
        .sysEnable: [.english: "Enable", .italian: "Attiva", .french: "Activer", .spanish: "Activar", .german: "Aktivieren"],
        .sysDisable: [.english: "Disable", .italian: "Disattiva", .french: "Désactiver", .spanish: "Desactivar", .german: "Deaktivieren"],
        .sysRemove: [.english: "Remove", .italian: "Rimuovi", .french: "Supprimer", .spanish: "Eliminar", .german: "Entfernen"],
        .sysReadOnly: [.english: "System-managed — read only", .italian: "Gestito dal sistema — sola lettura", .french: "Géré par le système — lecture seule", .spanish: "Gestionado por el sistema — solo lectura", .german: "Systemverwaltet — schreibgeschützt"],
        .sysNoStartup: [.english: "No start-up items found", .italian: "Nessun elemento di avvio", .french: "Aucun élément de démarrage", .spanish: "Sin elementos de inicio", .german: "Keine Startobjekte gefunden"],
        .sysRun: [.english: "Run", .italian: "Esegui", .french: "Exécuter", .spanish: "Ejecutar", .german: "Ausführen"],
        .sysAdminBadge: [.english: "admin", .italian: "admin", .french: "admin", .spanish: "admin", .german: "Admin"],
        .sysRunningTask: [.english: "Running…", .italian: "In corso…", .french: "En cours…", .spanish: "Ejecutando…", .german: "Läuft…"],
        .sysOrphanHint: [.english: "Points at a binary that no longer exists", .italian: "Punta a un binario che non esiste più", .french: "Pointe vers un binaire inexistant", .spanish: "Apunta a un binario inexistente", .german: "Zeigt auf eine nicht mehr vorhandene Binärdatei"],
        .settSafetySection: [.english: "Safety", .italian: "Sicurezza", .french: "Sécurité", .spanish: "Seguridad", .german: "Sicherheit"],
        .settMoveToTrash: [.english: "Move deleted files to the Trash", .italian: "Sposta i file eliminati nel Cestino", .french: "Déplacer les fichiers supprimés vers la Corbeille", .spanish: "Mover los archivos eliminados a la Papelera", .german: "Gelöschte Dateien in den Papierkorb legen"],
        .settMoveToTrashDesc: [.english: "Slower and it fills the Trash, but every clean-up stays reversible", .italian: "Più lento e riempie il Cestino, ma ogni pulizia resta reversibile", .french: "Plus lent et remplit la Corbeille, mais chaque nettoyage reste réversible", .spanish: "Más lento y llena la Papelera, pero cada limpieza es reversible", .german: "Langsamer und füllt den Papierkorb, aber jede Bereinigung bleibt umkehrbar"],
        .settLogDeletions: [.english: "Keep a deletion log", .italian: "Registra le eliminazioni", .french: "Tenir un journal des suppressions", .spanish: "Registrar las eliminaciones", .german: "Löschprotokoll führen"],
        .settLogDeletionsDesc: [.english: "Records what was removed, when and how much space it freed", .italian: "Registra cosa è stato rimosso, quando e quanto spazio ha liberato", .french: "Enregistre ce qui a été supprimé, quand et l'espace libéré", .spanish: "Registra qué se eliminó, cuándo y cuánto espacio liberó", .german: "Hält fest, was wann entfernt wurde und wie viel Platz das brachte"],
        .settScannersSection: [.english: "Optional scanners", .italian: "Scanner opzionali", .french: "Scanners optionnels", .spanish: "Escáneres opcionales", .german: "Optionale Scanner"],
        .settScannersDesc: [.english: "Turn off the ones you do not need — each adds time to a scan", .italian: "Disattiva quelli che non ti servono — ognuno allunga la scansione", .french: "Désactivez ceux dont vous n'avez pas besoin — chacun rallonge l'analyse", .spanish: "Desactiva los que no necesites — cada uno alarga el escaneo", .german: "Schalte ab, was du nicht brauchst — jeder verlängert den Scan"],
        .settThresholds: [.english: "Thresholds", .italian: "Soglie", .french: "Seuils", .spanish: "Umbrales", .german: "Schwellenwerte"],
        .settThresholdsDesc: [.english: "What counts as large, old or stale", .italian: "Cosa considerare grande, vecchio o inattivo", .french: "Ce qui compte comme volumineux, ancien ou inactif", .spanish: "Qué se considera grande, antiguo o inactivo", .german: "Was als groß, alt oder inaktiv gilt"],
        .settExclusions: [.english: "Never touch these paths", .italian: "Percorsi da non toccare mai", .french: "Chemins à ne jamais toucher", .spanish: "Rutas que nunca se tocan", .german: "Diese Pfade nie anfassen"],
        .settExclusionsDesc: [.english: "Anything at or below these paths is excluded from every scan and clean-up", .italian: "Tutto ciò che si trova in questi percorsi è escluso da scansioni e pulizie", .french: "Tout ce qui se trouve sous ces chemins est exclu des analyses et nettoyages", .spanish: "Todo lo que esté en estas rutas queda excluido de escaneos y limpiezas", .german: "Alles unter diesen Pfaden ist von Scans und Bereinigungen ausgenommen"],
        .settAddExclusion: [.english: "Add folder…", .italian: "Aggiungi cartella…", .french: "Ajouter un dossier…", .spanish: "Añadir carpeta…", .german: "Ordner hinzufügen…"],
        .settNoExclusions: [.english: "No exclusions yet", .italian: "Nessuna esclusione", .french: "Aucune exclusion", .spanish: "Sin exclusiones", .german: "Noch keine Ausnahmen"],
        .settLogSection: [.english: "Deletion log", .italian: "Registro eliminazioni", .french: "Journal des suppressions", .spanish: "Registro de eliminaciones", .german: "Löschprotokoll"],
        .settOpenLog: [.english: "Reveal log file", .italian: "Mostra il file di registro", .french: "Afficher le fichier journal", .spanish: "Mostrar el archivo de registro", .german: "Protokolldatei anzeigen"],
        .settClearLog: [.english: "Clear log", .italian: "Svuota registro", .french: "Effacer le journal", .spanish: "Borrar registro", .german: "Protokoll leeren"],
        .settLogEmpty: [.english: "Nothing has been deleted yet", .italian: "Non è ancora stato eliminato nulla", .french: "Rien n'a encore été supprimé", .spanish: "Aún no se ha eliminado nada", .german: "Es wurde noch nichts gelöscht"],
        .settLogTotalFmt: [.english: "%@ freed in total", .italian: "%@ liberati in totale", .french: "%@ libérés au total", .spanish: "%@ liberados en total", .german: "Insgesamt %@ freigegeben"],
        .settUnusedAppMonths: [.english: "An app counts as unused after", .italian: "Un'app è inutilizzata dopo", .french: "Une app est inutilisée après", .spanish: "Una app está sin usar tras", .german: "Eine App gilt als ungenutzt nach"],
        .settDownloadMinMB: [.english: "Large download from", .italian: "Download grande da", .french: "Téléchargement volumineux à partir de", .spanish: "Descarga grande desde", .german: "Großer Download ab"],
        .settLargeFileMinMB: [.english: "Large file from", .italian: "File grande da", .french: "Fichier volumineux à partir de", .spanish: "Archivo grande desde", .german: "Große Datei ab"],
        .settNodeModulesDays: [.english: "node_modules is stale after", .italian: "node_modules è inattivo dopo", .french: "node_modules est inactif après", .spanish: "node_modules está inactivo tras", .german: "node_modules gilt als alt nach"],
        .settWorktreeDays: [.english: "A worktree is stale after", .italian: "Un worktree è obsoleto dopo", .french: "Un worktree est obsolète après", .spanish: "Un worktree está obsoleto tras", .german: "Ein Worktree gilt als alt nach"],
        .settDuplicateMinMB: [.english: "Only compare files from", .italian: "Confronta solo file da", .french: "Ne comparer que les fichiers à partir de", .spanish: "Comparar solo archivos desde", .german: "Nur Dateien vergleichen ab"],
        .settMonthsUnit: [.english: "months", .italian: "mesi", .french: "mois", .spanish: "meses", .german: "Monate"],
        .settDaysUnit: [.english: "days", .italian: "giorni", .french: "jours", .spanish: "días", .german: "Tage"],
        .settMBUnit: [.english: "MB", .italian: "MB", .french: "Mo", .spanish: "MB", .german: "MB"],
        .settDuplicatesWarning: [.english: "Reads every candidate file to compare them — expect a slower scan", .italian: "Legge ogni file candidato per confrontarli — la scansione sarà più lenta", .french: "Lit chaque fichier candidat pour les comparer — analyse plus lente", .spanish: "Lee cada archivo candidato para compararlos — el escaneo será más lento", .german: "Liest jede Kandidatendatei zum Vergleich — der Scan dauert länger"],

        // ── Clean flow ────────────────────────────────────────────────────
        .sortSizeDesc: [.english: "Largest first", .italian: "Più grandi prima", .french: "Plus gros d'abord", .spanish: "Más grandes primero", .german: "Größte zuerst"],
        .sortSizeAsc: [.english: "Smallest first", .italian: "Più piccoli prima", .french: "Plus petits d'abord", .spanish: "Más pequeños primero", .german: "Kleinste zuerst"],
        .sortNameAsc: [.english: "Name A→Z", .italian: "Nome A→Z", .french: "Nom A→Z", .spanish: "Nombre A→Z", .german: "Name A→Z"],
        .sortNameDesc: [.english: "Name Z→A", .italian: "Nome Z→A", .french: "Nom Z→A", .spanish: "Nombre Z→A", .german: "Name Z→A"],
        .sortLastUsed: [.english: "Least recently used", .italian: "Usati meno di recente", .french: "Les moins récemment utilisés", .spanish: "Usados hace más tiempo", .german: "Am längsten unbenutzt"],
        .searchPlaceholder: [.english: "Search", .italian: "Cerca", .french: "Rechercher", .spanish: "Buscar", .german: "Suchen"],
        .searchNoResultsFmt: [.english: "No results for “%@”", .italian: "Nessun risultato per “%@”", .french: "Aucun résultat pour « %@ »", .spanish: "Sin resultados para “%@”", .german: "Keine Ergebnisse für „%@“"],
        .itemSafeHelp: [.english: "Safe to delete: regenerated automatically when needed", .italian: "Sicuro da eliminare: viene rigenerato quando serve", .french: "Sans risque : régénéré automatiquement si nécessaire", .spanish: "Seguro de eliminar: se regenera cuando hace falta", .german: "Sicher zu löschen: wird bei Bedarf neu erstellt"],
        .itemReviewHelp: [.english: "Review before deleting: it may contain data you still need", .italian: "Da verificare prima di eliminare: può contenere dati che ti servono", .french: "À vérifier avant suppression : peut contenir des données utiles", .spanish: "Revisar antes de eliminar: puede contener datos que necesitas", .german: "Vor dem Löschen prüfen: kann noch benötigte Daten enthalten"],
        .itemRevealInFinder: [.english: "Show in Finder", .italian: "Mostra nel Finder", .french: "Afficher dans le Finder", .spanish: "Mostrar en el Finder", .german: "Im Finder zeigen"],
        .itemExclude: [.english: "Exclude from Future Scans", .italian: "Escludi dalle prossime scansioni", .french: "Exclure des prochaines analyses", .spanish: "Excluir de próximos análisis", .german: "Von künftigen Scans ausschließen"],
        .sideSelectedOfFmt: [.english: "%@ of %@", .italian: "%@ di %@", .french: "%@ sur %@", .spanish: "%@ de %@", .german: "%@ von %@"],
        .btnClean: [.english: "Clean", .italian: "Pulisci", .french: "Nettoyer", .spanish: "Limpiar", .german: "Bereinigen"],
        .barNothingSelected: [.english: "Select the items to clean", .italian: "Seleziona gli elementi da pulire", .french: "Sélectionnez les éléments à nettoyer", .spanish: "Selecciona los elementos a limpiar", .german: "Wählen Sie die zu bereinigenden Elemente"],
        .barSelectedFmt: [.english: "%ld items selected · %@", .italian: "%ld elementi selezionati · %@", .french: "%ld éléments sélectionnés · %@", .spanish: "%ld elementos seleccionados · %@", .german: "%ld Elemente ausgewählt · %@"],
        .barModeTrash: [.english: "Moved to the Trash: the space is freed when you empty it", .italian: "Spostati nel Cestino: lo spazio si libera quando lo svuoti", .french: "Déplacés dans la Corbeille : l'espace est libéré quand vous la videz", .spanish: "Se mueven a la Papelera: el espacio se libera al vaciarla", .german: "In den Papierkorb: Speicher wird beim Entleeren frei"],
        .barModePermanent: [.english: "Deleted permanently", .italian: "Eliminazione definitiva", .french: "Suppression définitive", .spanish: "Eliminación definitiva", .german: "Endgültiges Löschen"],
        .confirmTitleFmt: [.english: "Clean %ld items (%@)?", .italian: "Pulire %ld elementi (%@)?", .french: "Nettoyer %ld éléments (%@) ?", .spanish: "¿Limpiar %ld elementos (%@)?", .german: "%ld Elemente (%@) bereinigen?"],
        .confirmMsgTrash: [.english: "The items will be moved to the Trash. The space is freed only after the Trash is emptied.", .italian: "Gli elementi verranno spostati nel Cestino. Lo spazio sarà liberato solo dopo averlo svuotato.", .french: "Les éléments seront déplacés dans la Corbeille. L'espace ne sera libéré qu'après l'avoir vidée.", .spanish: "Los elementos se moverán a la Papelera. El espacio se liberará solo después de vaciarla.", .german: "Die Elemente werden in den Papierkorb verschoben. Der Speicher wird erst nach dem Entleeren frei."],
        .confirmMsgPermanent: [.english: "The items will be deleted permanently. This cannot be undone.", .italian: "Gli elementi verranno eliminati definitivamente. L'operazione non è reversibile.", .french: "Les éléments seront supprimés définitivement. Cette action est irréversible.", .spanish: "Los elementos se eliminarán definitivamente. Esta acción no se puede deshacer.", .german: "Die Elemente werden endgültig gelöscht. Dies kann nicht rückgängig gemacht werden."],
        .confirmMsgTrashItem: [.english: "The Trash itself is always emptied permanently.", .italian: "Il Cestino viene sempre svuotato in modo definitivo.", .french: "La Corbeille est toujours vidée définitivement.", .spanish: "La Papelera siempre se vacía definitivamente.", .german: "Der Papierkorb selbst wird immer endgültig geleert."],
        .confirmMsgReviewFmt: [.english: "%ld selected items should be reviewed: make sure you no longer need them.", .italian: "%ld elementi selezionati sono da verificare: assicurati che non ti servano più.", .french: "%ld éléments sélectionnés sont à vérifier : assurez-vous de ne plus en avoir besoin.", .spanish: "%ld elementos seleccionados deben revisarse: asegúrate de que ya no los necesitas.", .german: "%ld ausgewählte Elemente sollten geprüft werden: Stellen Sie sicher, dass Sie sie nicht mehr benötigen."],
        // ── Storage breakdown, clean tab extras, dynamic item names ───────
        .storCloud: [.english: "Cloud (iCloud, OneDrive…)", .italian: "Cloud (iCloud, OneDrive…)", .french: "Cloud (iCloud, OneDrive…)", .spanish: "Nube (iCloud, OneDrive…)", .german: "Cloud (iCloud, OneDrive…)"],
        .storHomeOther: [.english: "Other files in Home", .italian: "Altri file nella Home", .french: "Autres fichiers du dossier personnel", .spanish: "Otros archivos de la carpeta personal", .german: "Weitere Dateien im Benutzerordner"],
        .storPendingUpdate: [.english: "Downloaded macOS update", .italian: "Aggiornamento macOS scaricato", .french: "Mise à jour macOS téléchargée", .spanish: "Actualización de macOS descargada", .german: "Geladenes macOS-Update"],
        .storUnreadable: [.english: "Not readable", .italian: "Non leggibili", .french: "Non lisibles", .spanish: "No legibles", .german: "Nicht lesbar"],
        .storDescApps: [.english: "Installed apps", .italian: "Le app installate", .french: "Applications installées", .spanish: "Apps instaladas", .german: "Installierte Apps"],
        .storDescDocuments: [.english: "Documents, Desktop and Downloads", .italian: "Documenti, Scrivania e Download", .french: "Documents, Bureau et Téléchargements", .spanish: "Documentos, Escritorio y Descargas", .german: "Dokumente, Schreibtisch und Downloads"],
        .storDescDeveloper: [.english: "Repositories, Homebrew, SDKs and packages (npm, NuGet, Cargo…)", .italian: "Repository, Homebrew, SDK e pacchetti (npm, NuGet, Cargo…)", .french: "Dépôts, Homebrew, SDK et paquets (npm, NuGet, Cargo…)", .spanish: "Repositorios, Homebrew, SDK y paquetes (npm, NuGet, Cargo…)", .german: "Repositorys, Homebrew, SDKs und Pakete (npm, NuGet, Cargo…)"],
        .storDescAppData: [.english: "What apps keep in your Library: settings, databases, offline content", .italian: "Ciò che le app salvano nella Libreria: impostazioni, database, contenuti offline", .french: "Ce que les apps gardent dans la Bibliothèque : réglages, bases de données, contenus hors ligne", .spanish: "Lo que las apps guardan en la Biblioteca: ajustes, bases de datos, contenido sin conexión", .german: "Was Apps in der Library speichern: Einstellungen, Datenbanken, Offline-Inhalte"],
        .storDescCloud: [.english: "iCloud Drive and cloud service files kept on this Mac", .italian: "File di iCloud Drive e dei servizi cloud tenuti su questo Mac", .french: "Fichiers iCloud Drive et des services cloud conservés sur ce Mac", .spanish: "Archivos de iCloud Drive y servicios en la nube guardados en este Mac", .german: "Dateien von iCloud Drive und Cloud-Diensten auf diesem Mac"],
        .storDescCaches: [.english: "Caches and temporary files, rebuilt when needed", .italian: "Cache e file temporanei, ricreati quando servono", .french: "Caches et fichiers temporaires, recréés au besoin", .spanish: "Cachés y archivos temporales, se recrean cuando hace falta", .german: "Caches und temporäre Dateien, werden bei Bedarf neu erstellt"],
        .storDescLogs: [.english: "App and system logs, crash reports", .italian: "Log di app e di sistema, rapporti di crash", .french: "Journaux des apps et du système, rapports de plantage", .spanish: "Registros de apps y del sistema, informes de fallos", .german: "App- und Systemprotokolle, Absturzberichte"],
        .storDescPhotos: [.english: "The Pictures folder and the Photos library", .italian: "Cartella Immagini e libreria Foto", .french: "Dossier Images et photothèque", .spanish: "Carpeta Imágenes y fototeca", .german: "Bilder-Ordner und Fotos-Mediathek"],
        .storDescMusic: [.english: "The Music folder", .italian: "Cartella Musica", .french: "Dossier Musique", .spanish: "Carpeta Música", .german: "Musik-Ordner"],
        .storDescMovies: [.english: "The Movies folder", .italian: "Cartella Filmati", .french: "Dossier Vidéos", .spanish: "Carpeta Películas", .german: "Filme-Ordner"],
        .storDescBackups: [.english: "iPhone and iPad backups made by the Finder", .italian: "Backup di iPhone e iPad fatti dal Finder", .french: "Sauvegardes d'iPhone et d'iPad faites par le Finder", .spanish: "Copias de iPhone y iPad hechas por el Finder", .german: "iPhone- und iPad-Backups aus dem Finder"],
        .storDescTrash: [.english: "Deleted files, still on disk until the Trash is emptied", .italian: "File eliminati, ancora sul disco finché non svuoti il Cestino", .french: "Fichiers supprimés, encore sur le disque tant que la Corbeille n'est pas vidée", .spanish: "Archivos eliminados, siguen en el disco hasta vaciar la Papelera", .german: "Gelöschte Dateien, bis zum Entleeren des Papierkorbs noch belegt"],
        .storDescSystem: [.english: "System assets (simulators, Siri, languages), /Library and /private", .italian: "Asset di sistema (simulatori, Siri, lingue), /Library e /private", .french: "Ressources système (simulateurs, Siri, langues), /Library et /private", .spanish: "Recursos del sistema (simuladores, Siri, idiomas), /Library y /private", .german: "Systemressourcen (Simulatoren, Siri, Sprachen), /Library und /private"],
        .storDescPendingUpdate: [.english: "Install it from System Settings → General → Software Update: it is removed afterwards", .italian: "Installalo da Impostazioni di Sistema → Generali → Aggiornamento Software: dopo viene rimosso", .french: "Installez-la depuis Réglages Système → Général → Mise à jour de logiciels : elle est ensuite supprimée", .spanish: "Instálala desde Ajustes del Sistema → General → Actualización de software: después se elimina", .german: "Unter Systemeinstellungen → Allgemein → Softwareupdate installieren: danach wird es entfernt"],
        .storDescHomeOther: [.english: "Hidden folders and other files in your Home (~/.…)", .italian: "Cartelle nascoste e altri file nella Home (~/.…)", .french: "Dossiers masqués et autres fichiers du dossier personnel (~/.…)", .spanish: "Carpetas ocultas y otros archivos de la carpeta personal (~/.…)", .german: "Versteckte Ordner und weitere Dateien im Benutzerordner (~/.…)"],
        .storDescUnreadable: [.english: "What this app cannot measure: other apps' protected data, the Photos library, iCloud Drive and OneDrive files kept on the Mac, system folders. Full Disk Access makes most of it visible.", .italian: "Ciò che l'app non può misurare: dati protetti di altre app, libreria Foto, file di iCloud Drive e OneDrive tenuti sul Mac, cartelle di sistema. Con l'Accesso completo al disco quasi tutto diventa visibile.", .french: "Ce que l'app ne peut pas mesurer : données protégées d'autres apps, photothèque, fichiers iCloud Drive et OneDrive gardés sur le Mac, dossiers système. Avec l'accès complet au disque, la plupart deviennent visibles.", .spanish: "Lo que la app no puede medir: datos protegidos de otras apps, fototeca, archivos de iCloud Drive y OneDrive guardados en el Mac, carpetas del sistema. Con acceso completo al disco casi todo se vuelve visible.", .german: "Was die App nicht messen kann: geschützte Daten anderer Apps, Fotos-Mediathek, lokal gehaltene iCloud-Drive- und OneDrive-Dateien, Systemordner. Mit vollem Festplattenzugriff wird das meiste sichtbar."],
        .storDataSectionFmt: [.english: "Your data · %@", .italian: "I tuoi dati · %@", .french: "Vos données · %@", .spanish: "Tus datos · %@", .german: "Ihre Daten · %@"],
        .storMacOSSectionFmt: [.english: "macOS · %@", .italian: "macOS · %@", .french: "macOS · %@", .spanish: "macOS · %@", .german: "macOS · %@"],
        .storMacOSNote: [.english: "Managed by macOS: it cannot be cleaned by hand.", .italian: "Gestito da macOS: non si può pulire a mano.", .french: "Géré par macOS : ne peut pas être nettoyé à la main.", .spanish: "Gestionado por macOS: no se puede limpiar a mano.", .german: "Von macOS verwaltet: kann nicht manuell bereinigt werden."],
        .storMeasuringFmt: [.english: "Measuring… %@ of %@", .italian: "Analisi in corso… %@ di %@", .french: "Analyse… %@ sur %@", .spanish: "Analizando… %@ de %@", .german: "Analyse… %@ von %@"],
        .storOpenInAnalysis: [.english: "Show in Disk Analysis", .italian: "Apri in Analisi Disco", .french: "Afficher dans Analyse Disque", .spanish: "Ver en Análisis Disco", .german: "In Festplattenanalyse zeigen"],
        .storVolSystem: [.english: "macOS system", .italian: "Sistema macOS", .french: "Système macOS", .spanish: "Sistema macOS", .german: "macOS-System"],
        .storVolSystemDesc: [.english: "The sealed, read-only copy of macOS", .italian: "La copia di macOS sigillata, in sola lettura", .french: "La copie scellée de macOS, en lecture seule", .spanish: "La copia sellada de macOS, de solo lectura", .german: "Die versiegelte, schreibgeschützte macOS-Kopie"],
        .storVolPreboot: [.english: "Startup and updates", .italian: "Avvio e aggiornamenti", .french: "Démarrage et mises à jour", .spanish: "Arranque y actualizaciones", .german: "Start und Updates"],
        .storVolPrebootDesc: [.english: "Startup files and macOS components kept apart (cryptexes); it grows while an update is being prepared", .italian: "File di avvio e componenti di macOS tenuti a parte (cryptex); cresce mentre si prepara un aggiornamento", .french: "Fichiers de démarrage et composants de macOS (cryptex) ; grandit pendant la préparation d'une mise à jour", .spanish: "Archivos de arranque y componentes de macOS (cryptex); crece mientras se prepara una actualización", .german: "Startdateien und separate macOS-Komponenten (Cryptexe); wächst, während ein Update vorbereitet wird"],
        .storVolVM: [.english: "Virtual memory", .italian: "Memoria virtuale", .french: "Mémoire virtuelle", .spanish: "Memoria virtual", .german: "Virtueller Speicher"],
        .storVolVMDesc: [.english: "Swap files: they grow when apps need more memory than the Mac has and shrink after a restart", .italian: "File di swap: crescono quando le app chiedono più memoria di quella disponibile e si riducono dopo un riavvio", .french: "Fichiers d'échange : ils grandissent quand les apps demandent plus de mémoire et diminuent après un redémarrage", .spanish: "Archivos de intercambio: crecen cuando las apps piden más memoria y se reducen tras reiniciar", .german: "Auslagerungsdateien: wachsen bei Speichermangel und schrumpfen nach einem Neustart"],
        .storVolRecovery: [.english: "Recovery", .italian: "Recovery", .french: "Récupération", .spanish: "Recuperación", .german: "Wiederherstellung"],
        .storVolRecoveryDesc: [.english: "The system used to reinstall or repair macOS", .italian: "Il sistema usato per reinstallare o riparare macOS", .french: "Le système servant à réinstaller ou réparer macOS", .spanish: "El sistema para reinstalar o reparar macOS", .german: "Das System zum Neuinstallieren oder Reparieren von macOS"],
        .storVolOther: [.english: "Other volume", .italian: "Altro volume", .french: "Autre volume", .spanish: "Otro volumen", .german: "Anderes Volume"],
        .storVolOtherDesc: [.english: "Another volume in the same container", .italian: "Un altro volume nello stesso contenitore", .french: "Un autre volume du même conteneur", .spanish: "Otro volumen del mismo contenedor", .german: "Ein weiteres Volume im selben Container"],
        .sideWhatUsesSpace: [.english: "What is using the space?", .italian: "Cosa occupa lo spazio?", .french: "Qu'est-ce qui occupe l'espace ?", .spanish: "¿Qué ocupa el espacio?", .german: "Was belegt den Speicher?"],
        .itemElementsOne: [.english: "%d item", .italian: "%d elemento", .french: "%d élément", .spanish: "%d elemento", .german: "%d Element"],
        .barSelectedOneFmt: [.english: "1 item selected · %@", .italian: "1 elemento selezionato · %@", .french: "1 élément sélectionné · %@", .spanish: "1 elemento seleccionado · %@", .german: "1 Element ausgewählt · %@"],
        .confirmTitleOneFmt: [.english: "Clean 1 item (%@)?", .italian: "Pulire 1 elemento (%@)?", .french: "Nettoyer 1 élément (%@) ?", .spanish: "¿Limpiar 1 elemento (%@)?", .german: "1 Element (%@) bereinigen?"],
        .dynLanguagesFmt: [.english: "%@ — %ld languages", .italian: "%@ — %ld lingue", .french: "%@ — %ld langues", .spanish: "%@ — %ld idiomas", .german: "%@ — %ld Sprachen"],
        .dynCodeSignFmt: [.english: "%@ — %ld code-signing clones", .italian: "%@ — %ld cloni di firma", .french: "%@ — %ld clones de signature", .spanish: "%@ — %ld clones de firma", .german: "%@ — %ld Signatur-Klone"],
        .dynCopyOfFmt: [.english: "%@ — copy of %@", .italian: "%@ — copia di %@", .french: "%@ — copie de %@", .spanish: "%@ — copia de %@", .german: "%@ — Kopie von %@"],
        .dynIdleFmt: [.english: "%@ (idle for %ld days)", .italian: "%@ (inattivo da %ld giorni)", .french: "%@ (inactif depuis %ld jours)", .spanish: "%@ (inactivo desde hace %ld días)", .german: "%@ (seit %ld Tagen unbenutzt)"],
        .dynOrphaned: [.english: "orphaned", .italian: "orfano", .french: "orphelin", .spanish: "huérfano", .german: "verwaist"],
        .dynDaysOldFmt: [.english: "unchanged for %ld days", .italian: "fermo da %ld giorni", .french: "inchangé depuis %ld jours", .spanish: "sin cambios desde hace %ld días", .german: "seit %ld Tagen unverändert"],
        .dynToday: [.english: "today", .italian: "oggi", .french: "aujourd'hui", .spanish: "hoy", .german: "heute"],
        .dynMissingBinaryFmt: [.english: "%@ → missing program", .italian: "%@ → programma mancante", .french: "%@ → programme manquant", .spanish: "%@ → programa ausente", .german: "%@ → Programm fehlt"],
        .dynBuildOutputFmt: [.english: "%@ — %@ build output", .italian: "%@ — output di build %@", .french: "%@ — sortie de compilation %@", .spanish: "%@ — salida de compilación %@", .german: "%@ — Build-Ausgabe %@"],
        .catBuildArtifacts: [.english: "Build Output", .italian: "Output di Build", .french: "Sorties de compilation", .spanish: "Salidas de compilación", .german: "Build-Ausgaben"],
        .descBuildArtifacts: [.english: "Compiler output in your projects (Rust target, .NET bin/obj, Swift .build, Pods): rebuilt at the next build", .italian: "Output dei compilatori nei tuoi progetti (target di Rust, bin/obj di .NET, .build di Swift, Pods): viene ricreato alla prossima compilazione", .french: "Sorties de compilation de vos projets (target Rust, bin/obj .NET, .build Swift, Pods) : recréées à la prochaine compilation", .spanish: "Salidas de compilación de tus proyectos (target de Rust, bin/obj de .NET, .build de Swift, Pods): se recrean en la próxima compilación", .german: "Compiler-Ausgaben Ihrer Projekte (Rust target, .NET bin/obj, Swift .build, Pods): werden beim nächsten Build neu erstellt"],
        .treeHint: [.english: "Click a folder to see what it contains", .italian: "Fai clic su una cartella per vedere cosa contiene", .french: "Cliquez sur un dossier pour voir son contenu", .spanish: "Haz clic en una carpeta para ver qué contiene", .german: "Klicken Sie auf einen Ordner, um den Inhalt zu sehen"],
        .treeTrashConfirmFmt: [.english: "Move “%@” (%@) to the Trash?", .italian: "Spostare “%@” (%@) nel Cestino?", .french: "Placer « %@ » (%@) dans la Corbeille ?", .spanish: "¿Mover “%@” (%@) a la Papelera?", .german: "„%@“ (%@) in den Papierkorb legen?"],
        .treeSizeLegend: [.english: "Size:", .italian: "Dimensione:", .french: "Taille :", .spanish: "Tamaño:", .german: "Größe:"],
        .treeAccessDenied: [.english: "🔒 = access denied", .italian: "🔒 = accesso negato", .french: "🔒 = accès refusé", .spanish: "🔒 = acceso denegado", .german: "🔒 = Zugriff verweigert"],
    ]
}
