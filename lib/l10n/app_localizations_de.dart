// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'GapLingo';

  @override
  String get navLibrary => 'Bibliothek';

  @override
  String get navDiscover => 'Entdecken';

  @override
  String get navProgress => 'Fortschritt';

  @override
  String get navSettings => 'Einstellungen';

  @override
  String get onboardingTitle => 'Mit echten Texten lernen';

  @override
  String get onboardingSubtitle =>
      'Verwandle Artikel, Geschichten und Fabeln in interaktive Übungen – komplett offline.';

  @override
  String get onboardingUiLanguage => 'Sprache der App-Oberfläche';

  @override
  String get onboardingTargetLanguage => 'Welche Sprache möchtest du üben?';

  @override
  String get onboardingCefrLevel => 'Dein aktuelles Niveau';

  @override
  String get onboardingExerciseMode => 'Übungsmodus';

  @override
  String get exerciseModeSimple => 'Einfach';

  @override
  String get exerciseModeAdvanced => 'Erweitert';

  @override
  String get exerciseModeSimpleDesc =>
      '4 Basisübungen: Artikel, Präpositionen, Sätze vervollständigen, Wörter ordnen';

  @override
  String get exerciseModeAdvancedDesc =>
      'Alle 9 Übungen, in den Einstellungen anpassbar';

  @override
  String get onboardingGetStarted => 'Jetzt starten';

  @override
  String get cefrAll => 'Alle';

  @override
  String get cefrA1 => 'A1';

  @override
  String get cefrA2 => 'A2';

  @override
  String get cefrB1 => 'B1';

  @override
  String get cefrB2 => 'B2';

  @override
  String get cefrC1 => 'C1';

  @override
  String get cefrC2 => 'C2';

  @override
  String get librarySearchHint => 'Titel oder Text durchsuchen...';

  @override
  String get libraryFavoritesOnly => 'Favoriten';

  @override
  String get favoriteAddTooltip => 'Zu Favoriten hinzufügen';

  @override
  String get favoriteRemoveTooltip => 'Aus Favoriten entfernen';

  @override
  String get libraryEmptyTitle => 'Keine passenden Texte gefunden';

  @override
  String get libraryEmptyBody =>
      'Wähle ein anderes GER-Niveau, lösche die Suche oder füge einen eigenen Text ein.';

  @override
  String get libraryAddText => 'Text einfügen';

  @override
  String libraryWordCount(int count) {
    return '$count Wörter';
  }

  @override
  String libraryReadMinutes(int minutes) {
    return '$minutes Min. Lesezeit';
  }

  @override
  String libraryBestScore(int percent) {
    return 'Beste $percent%';
  }

  @override
  String get importTitle => 'Eigenen Text einfügen';

  @override
  String get importTitleField => 'Titel';

  @override
  String get importLanguageField => 'Sprache des Artikels';

  @override
  String get importTitleRequired => 'Bitte gib einen Titel ein';

  @override
  String get importBodyField => 'Textinhalt';

  @override
  String importBodyHint(String language) {
    return 'Füge einen Text auf $language ein (mindestens 40 Zeichen)...';
  }

  @override
  String get importBodyTooShort => 'Bitte gib mindestens 40 Zeichen ein';

  @override
  String get importSourceField => 'Quelle (optional)';

  @override
  String get importUrlField => 'Quell-URL (optional)';

  @override
  String get importEstimatedLevel => 'Geschätztes GER-Niveau';

  @override
  String get importSaveButton => 'In Bibliothek speichern';

  @override
  String get importSavedSuccess => 'Text in der Bibliothek gespeichert';

  @override
  String get readerPracticeButton => 'Text üben';

  @override
  String get readerTypography => 'Leseansicht';

  @override
  String get readerFontSize => 'Schriftgröße';

  @override
  String get readerTheme => 'Design';

  @override
  String get readerThemeSystem => 'System';

  @override
  String get readerThemeLight => 'Hell';

  @override
  String get readerThemeSepia => 'Sepia';

  @override
  String get readerThemeDark => 'Dunkel';

  @override
  String get readerHighlightLabel => 'Lern-Markierung:';

  @override
  String get readerHighlightOff => 'Aus';

  @override
  String get readerHighlightArticles => 'Artikel';

  @override
  String get readerHighlightPrepositions => 'Präpositionen';

  @override
  String get readerHighlightConjunctions => 'Konjunktionen';

  @override
  String get readerHighlightAuxiliaries => 'Hilfsverben';

  @override
  String get readerTestHighlighted => 'Markierte Wörter testen';

  @override
  String readerSourceAttribution(String source, String license) {
    return 'Quelle: $source ($license)';
  }

  @override
  String get pickerTitle => 'Übung wählen';

  @override
  String get pickerExerciseArticles => 'Artikel einsetzen';

  @override
  String get pickerExerciseArticlesDesc =>
      'Fehlende Artikel im Kontext ergänzen';

  @override
  String get pickerExercisePrepositions => 'Präpositionen einsetzen';

  @override
  String get pickerExercisePrepositionsDesc =>
      'Präpositionen in echten Sätzen üben';

  @override
  String get pickerExerciseConjunctions => 'Konjunktionen & Verbinder';

  @override
  String get pickerExerciseConjunctionsDesc =>
      'Sätze mit dem passenden Bindewort verbinden';

  @override
  String get pickerExerciseAuxiliaries => 'Hilfs- & Modalverben';

  @override
  String get pickerExerciseAuxiliariesDesc =>
      'Zeitformen, Passiv und Modalverben üben';

  @override
  String get pickerExerciseMissingWords => 'Sätze vervollständigen';

  @override
  String get pickerExerciseMissingWordsDesc =>
      'Schlüsselwörter zurück in den Text setzen';

  @override
  String get pickerExerciseCTest => 'C-Test (Wortenden)';

  @override
  String get pickerExerciseCTestDesc => 'Zweite Worthälfte im Kontext ergänzen';

  @override
  String get pickerExerciseParagraphOrder => 'Abschnitte ordnen';

  @override
  String get pickerExerciseParagraphOrderDesc =>
      'Gemischte Absätze in die richtige Reihenfolge bringen';

  @override
  String get pickerExerciseSentenceOrder => 'Sätze ordnen';

  @override
  String get pickerExerciseSentenceOrderDesc =>
      'Gemischte Sätze in die richtige Reihenfolge bringen';

  @override
  String get pickerExerciseWordOrder => 'Wörter ordnen';

  @override
  String get pickerExerciseWordOrderDesc =>
      'Jeden Satz Wort für Wort wieder aufbauen';

  @override
  String pickerItemsCount(int count) {
    return '$count Aufgaben';
  }

  @override
  String get pickerNeedsMoreParagraphs => 'Mindestens 2 Absätze erforderlich';

  @override
  String get pickerNeedsMoreSentences => 'Mindestens 2 Sätze erforderlich';

  @override
  String get pickerNotEnoughItems => 'Nicht genügend passende Wörter im Text';

  @override
  String get pickerInputMode => 'Eingabemodus';

  @override
  String get pickerModeMultipleChoice => 'Leicht (Auswahl)';

  @override
  String get pickerModeWordBank => 'Mittel (Wortbank)';

  @override
  String get pickerModeTypeIn => 'Schwer (Tippen)';

  @override
  String get pickerDensity => 'Lückendichte';

  @override
  String get pickerDensityLight => 'Wenig';

  @override
  String get pickerDensityStandard => 'Standard';

  @override
  String get pickerDensityFull => 'Alle';

  @override
  String get pickerInstantFeedback => 'Sofortiges Feedback';

  @override
  String get pickerCaseSensitive => 'Groß-/Kleinschreibung prüfen';

  @override
  String get pickerStartExercise => 'Übung starten';

  @override
  String exerciseProgress(int done, int total) {
    return '$done / $total';
  }

  @override
  String get exerciseShowOriginal => 'Original';

  @override
  String get exerciseShowTest => 'Übung';

  @override
  String get exerciseHint => 'Hinweis';

  @override
  String get exerciseReveal => 'Aufdecken';

  @override
  String get exerciseCheck => 'Prüfen';

  @override
  String get exerciseFinish => 'Abschließen';

  @override
  String get exerciseNext => 'Weiter';

  @override
  String get exercisePrev => 'Zurück';

  @override
  String get exerciseTypeAnswerHint => 'Fehlendes Wort eingeben...';

  @override
  String get exerciseTypeEndingHint => 'Fehlendes Wortende eingeben...';

  @override
  String get exerciseTapBlankHint => 'Tippe auf eine Lücke';

  @override
  String get exerciseWordBankEmpty => 'Alle Wörter eingesetzt!';

  @override
  String get exerciseParagraphInstruction =>
      'Ziehe die Absätze oder nutze die Pfeile für die richtige Reihenfolge.';

  @override
  String get exerciseParagraphPerfect =>
      'Alle Absätze sind in der richtigen Reihenfolge!';

  @override
  String exerciseParagraphWrongCount(int wrong, int total) {
    return '$wrong von $total Absätzen sind noch falsch platziert.';
  }

  @override
  String get exerciseSentenceOrderInstruction =>
      'Ziehe die Sätze oder nutze die Pfeile für die richtige Reihenfolge.';

  @override
  String get exerciseSentenceOrderPerfect =>
      'Alle Sätze sind in der richtigen Reihenfolge!';

  @override
  String exerciseSentenceOrderWrongCount(int wrong, int total) {
    return '$wrong von $total Sätzen sind noch falsch platziert.';
  }

  @override
  String exerciseSentenceProgress(int current, int total) {
    return 'Satz $current von $total';
  }

  @override
  String get exerciseSentenceInstruction =>
      'Tippe auf die Wörter unten, um die Lücken zu füllen, oder ziehe Wörter zum Verschieben:';

  @override
  String get exerciseExitTitle => 'Übung verlassen?';

  @override
  String get exerciseExitBody =>
      'Dein aktueller Fortschritt wird gespeichert, sodass du später weitermachen kannst.';

  @override
  String get exerciseExitLeave => 'Verlassen';

  @override
  String get exerciseExitStay => 'Weiter üben';

  @override
  String get resultsTitle => 'Ergebnis';

  @override
  String get resultsFirstTry => 'Erster Versuch';

  @override
  String get resultsFinalScore => 'Endergebnis';

  @override
  String get resultsDuration => 'Dauer';

  @override
  String get resultsHintsUsed => 'Hinweise';

  @override
  String get resultsMistakesTitle => 'Fehler ansehen';

  @override
  String get resultsNoMistakes => 'Perfekt! Keine Fehler in diesem Durchlauf.';

  @override
  String resultsYourAnswer(String answer) {
    return 'Deine Antwort: $answer';
  }

  @override
  String resultsCorrectAnswer(String answer) {
    return 'Richtig: $answer';
  }

  @override
  String get resultsEmptyAnswer => '(leer)';

  @override
  String resultsAttemptsCount(int count) {
    return 'In $count Versuchen gelöst';
  }

  @override
  String get resultsRetry => 'Übung wiederholen';

  @override
  String get resultsTryAnother => 'Andere Übung';

  @override
  String get resultsBackToLibrary => 'Zur Bibliothek';

  @override
  String resultsContinuePart(int next, int total) {
    return 'Weiter zu Teil $next von $total';
  }

  @override
  String resultsReadNextPart(int next) {
    return 'Teil $next lesen';
  }

  @override
  String partIndicator(int current, int total) {
    return 'Teil $current von $total';
  }

  @override
  String discoverPartsSummary(int paragraphs, int parts) {
    return '$paragraphs Absätze · $parts Teile';
  }

  @override
  String get discoverTitle => 'Offene Texte entdecken';

  @override
  String discoverSubtitle(String language) {
    return 'Entdecke frei lizenzierte Artikel auf $language und speichere sie für Offline-Übungen.';
  }

  @override
  String discoverSearchHint(String source) {
    return '$source durchsuchen...';
  }

  @override
  String get discoverRefresh => 'Neue Artikel laden';

  @override
  String get discoverSavedBadge => 'Gespeichert';

  @override
  String get discoverOpenInReader => 'Im Reader öffnen';

  @override
  String get discoverEmptyTitle => 'Keine passenden Artikel gefunden';

  @override
  String get discoverEmptyBody =>
      'Probiere einen anderen Suchbegriff oder lade zufällige Artikel neu.';

  @override
  String get discoverErrorBody =>
      'Artikel konnten gerade nicht geladen werden. Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get discoverRetry => 'Erneut versuchen';

  @override
  String get discoverLoadingArticle => 'Artikel wird geladen...';

  @override
  String discoverExcerptLabel(int words) {
    return 'Auszug ($words W.)';
  }

  @override
  String discoverFullTextLabel(int words) {
    return 'Volltext ($words W.)';
  }

  @override
  String get discoverSaveOffline => 'Offline speichern';

  @override
  String get discoverSaveAndRead => 'Speichern & Lesen';

  @override
  String get discoverSavedSnackbar =>
      'In deiner Offline-Bibliothek gespeichert';

  @override
  String get discoverPasteCta => 'Text einfügen';

  @override
  String get progressTitle => 'Dein Fortschritt';

  @override
  String get progressTestsCompleted => 'Übungen gelöst';

  @override
  String get progressAvgAccuracy => 'Ø Genauigkeit';

  @override
  String get progressStreakDays => 'Tage-Serie';

  @override
  String get progressTextsPracticed => 'Texte geübt';

  @override
  String get progressByExercise => 'Genauigkeit nach Übungstyp';

  @override
  String get progressByLevel => 'Genauigkeit nach GER-Niveau';

  @override
  String get progressRecentSessions => 'Letzte Übungen';

  @override
  String get progressEmpty =>
      'Schließe deine erste Übung ab, um hier Statistiken und Verlauf zu sehen.';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get settingsUiLanguage => 'App-Sprache';

  @override
  String get settingsTargetLanguage => 'Standard-Lernsprache';

  @override
  String get settingsCefrLevel => 'Standard-GER-Niveau';

  @override
  String get settingsParagraphsPerPart => 'Absätze pro Abschnitt';

  @override
  String get settingsParagraphsAll => 'Alle (nicht teilen)';

  @override
  String get settingsReadingTheme => 'Lesedesign';

  @override
  String get settingsFontSize => 'Standard-Schriftgröße';

  @override
  String get settingsFontSizeDescription => 'Gilt für Lesetexte und Übungen.';

  @override
  String get settingsFontSizePreviewLabel => 'Vorschau';

  @override
  String get settingsFontSizePreviewText =>
      'Kurze Texte täglich zu lesen hilft, neue Wörter natürlich im Kontext zu lernen.';

  @override
  String get settingsLanguagePacks => 'Installierte Sprachpakete';

  @override
  String settingsLanguagePacksSubtitle(int count, String codes) {
    return '$count Pakete geladen ($codes)';
  }

  @override
  String get settingsAbout => 'Über GapLingo & Open-Source-Lizenzen';

  @override
  String settingsVersion(String version) {
    return 'GapLingo $version (MIT-Lizenz)';
  }

  @override
  String get settingsCurrentVersion => 'Installierte Version';

  @override
  String get settingsLatestRelease => 'Neuestes Release';

  @override
  String get settingsLatestReleaseChecking => 'Suche nach GitHub-Releases…';

  @override
  String settingsLatestReleaseUpToDate(String version) {
    return '$version · Aktuell';
  }

  @override
  String settingsLatestReleaseUpdateAvailable(String version) {
    return '$version · Update verfügbar';
  }

  @override
  String get settingsLatestReleaseUnavailable =>
      'Offline nicht verfügbar · Tippen für GitHub Releases';

  @override
  String get settingsLatestReleaseRefresh => 'Nach neuestem Release suchen';

  @override
  String get settingsRepository => 'Quellcode (GitHub)';

  @override
  String get settingsRepositorySubtitle => 'github.com/AntoninSlejska/gaplingo';

  @override
  String get settingsReportIssue =>
      'Problem melden oder Verbesserung vorschlagen';

  @override
  String get settingsReportIssueSubtitle =>
      'GitHub Issues für Fehlermeldungen und Ideen öffnen';

  @override
  String get settingsPrivacyPolicy => 'Datenschutzerklärung';

  @override
  String get settingsPrivacyPolicySubtitle =>
      'slejska.eu/gaplingo/privacy.html';

  @override
  String get settingsExerciseSection => 'Übungen';

  @override
  String get settingsExerciseMode => 'Übungsmodus';

  @override
  String get settingsAvailableExercises => 'Verfügbare Übungen';

  @override
  String get settingsAvailableExercisesHint =>
      'Wähle mindestens einen Übungstyp aus';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get save => 'Speichern';

  @override
  String get delete => 'Löschen';

  @override
  String get readerTapWordHint =>
      'Tippe auf ein Wort für die Wiktionary-Definition';

  @override
  String get dictionaryLoading => 'Definition wird geladen…';

  @override
  String dictionaryNotFound(String word) {
    return 'Keine Wiktionary-Definition für „$word“ gefunden.';
  }

  @override
  String get dictionaryError =>
      'Definition konnte nicht von Wiktionary geladen werden.';

  @override
  String get dictionaryRetry => 'Erneut versuchen';

  @override
  String get dictionaryBack => 'Zurück';

  @override
  String get dictionaryOpenWiktionary => 'Auf Wiktionary öffnen';

  @override
  String get dictionaryAttribution =>
      'Definitionen aus Wiktionary (CC BY-SA 4.0)';

  @override
  String get sourceOpenLink => 'Quellenlink öffnen';

  @override
  String get sourceCopyLink => 'Quellenlink kopieren';

  @override
  String get sourceLinkCopied => 'Quellenlink in die Zwischenablage kopiert';

  @override
  String get readerEditText => 'Text bearbeiten';

  @override
  String get readerDeleteText => 'Text löschen';

  @override
  String get editTextTitle => 'Text bearbeiten';

  @override
  String get editTextSaveButton => 'Änderungen speichern';

  @override
  String get editTextSaved => 'Text aktualisiert';

  @override
  String get editTextRecalculateLevel => 'CEFR automatisch schätzen';

  @override
  String get editTextDuplicateUrl =>
      'Ein anderer Text in dieser Sprache verwendet bereits diese URL.';

  @override
  String get importFromUrlTitle => 'Von URL importieren';

  @override
  String get importFromUrlHint => 'https://example.org/artikel...';

  @override
  String get importFetchButton => 'Laden';

  @override
  String get importFetching => 'Artikel wird geladen…';

  @override
  String get importFetchSuccess => 'Artikel in das Formular geladen';

  @override
  String get importFetchError =>
      'Artikel konnte von dieser URL nicht geladen werden.';

  @override
  String get importInvalidUrl =>
      'Bitte eine gültige http://- oder https://-URL eingeben.';

  @override
  String get importLegalDisclaimer =>
      'Importierte Texte werden ausschließlich lokal auf deinem Gerät zum persönlichen Lernen gespeichert. Es werden nur öffentlich zugängliche Seiten unterstützt. Bitte respektiere Urheberrechte und Lizenzen.';

  @override
  String get importPrivateUrlBlocked =>
      'Lokale und private Netzwerkadressen werden aus Sicherheitsgründen blockiert.';

  @override
  String get importPaywallOrLoginError =>
      'Diese Seite erfordert offenbar ein Login oder Abonnement. GapLingo importiert nur öffentlich zugängliche Seiten.';

  @override
  String get importCorsBlockedError =>
      'Diese Website blockiert direkte Browser-Abrufe. Nutze das Bookmarklet oder füge den Text unten direkt ein.';

  @override
  String get importUnsupportedContentError =>
      'Diese URL liefert keine unterstützte HTML- oder Textseite.';

  @override
  String get importResponseTooLargeError =>
      'Diese Seite ist zu groß für den Import (Limit: 10 MB).';

  @override
  String get importEmptyContentError =>
      'Auf dieser Seite wurde nicht genügend lesbarer Text gefunden.';

  @override
  String get importDuplicateUrlError =>
      'Ein Text von dieser URL ist bereits in deiner Bibliothek gespeichert.';

  @override
  String get importBookmarkletButton => 'Bookmarklet';

  @override
  String get importBookmarkletTitle => 'Web-Bookmarklet';

  @override
  String get importBookmarkletDescription =>
      'Übertrage Text aus dem aktuellen Browser-Tab direkt über das URL-Fragment lokal an GapLingo.';

  @override
  String get importBookmarkletSteps =>
      '1. Kopiere den Code unten.\n2. Lege ein neues Browser-Lesezeichen an und füge den Code als URL ein.\n3. Öffne einen öffentlichen Artikel (optional Text markieren) und klicke auf das Lesezeichen.';

  @override
  String get importBookmarkletCopy => 'Bookmarklet kopieren';

  @override
  String get importBookmarkletCopied =>
      'Bookmarklet-Code in die Zwischenablage kopiert';

  @override
  String get importBookmarkletInvalid =>
      'Die importierten Bookmarklet-Daten konnten nicht gelesen werden.';

  @override
  String get importPasteClipboardButton => 'Aus Zwischenablage einfügen';

  @override
  String get importClipboardPastedText =>
      'Text aus der Zwischenablage eingefügt';

  @override
  String get importClipboardEmpty =>
      'Die Zwischenablage ist leer. Kopiere zuerst eine URL oder einen Artikeltext.';

  @override
  String get importClipboardTooShort =>
      'Kopiere eine gültige URL oder mindestens 40 Zeichen Artikeltext.';

  @override
  String get importCorsBlockedMobileError =>
      'Diese Website blockiert direkte Browser-Abrufe. Kopiere den Artikeltext und tippe auf \"Aus Zwischenablage einfügen\" oder nutze die Teilen-Option.';

  @override
  String get importIosShortcutButton => 'iPhone-Kurzbefehl';

  @override
  String get importIosShortcutTitle => 'Kurzbefehl \"An GapLingo senden\"';

  @override
  String get importIosShortcutDescription =>
      'Importiere Artikel direkt aus Safari über das iOS-Teilen-Menü ohne Bookmarklet.';

  @override
  String get importIosShortcutInstall => 'Apple-Kurzbefehl installieren';

  @override
  String get importIosShortcutSteps =>
      '1. Öffne Kurzbefehle, erstelle einen Kurzbefehl und aktiviere \"Im Teilen-Menü anzeigen\" für Safari-Webseiten und URLs.\n2. Füge \"URL-codieren\" mit der Kurzbefehl-Eingabe hinzu.\n3. Füge \"URLs öffnen\" mit der Vorlage unten gefolgt von der codierten URL hinzu.';

  @override
  String get importIosShortcutCopyTemplate => 'Import-URL-Vorlage kopieren';

  @override
  String get importIosShortcutTemplateCopied =>
      'Import-URL-Vorlage in die Zwischenablage kopiert';

  @override
  String get importAndroidPwaShareButton => 'Aus Chrome teilen';

  @override
  String get importAndroidPwaShareTitle => 'Aus dem Android-Browser teilen';

  @override
  String get importAndroidPwaShareDescription =>
      'Füge GapLingo zum Startbildschirm hinzu, um Artikel mit einem Tipp aus Chrome zu senden.';

  @override
  String get importAndroidPwaShareSteps =>
      '1. Öffne das Chrome-Menü und tippe auf \"Zum Startbildschirm hinzufügen\" oder \"App installieren\".\n2. Öffne einen öffentlichen Artikel und tippe auf Teilen -> GapLingo.\n3. Alternativ kannst du Text kopieren und oben auf \"Aus Zwischenablage einfügen\" tippen.';

  @override
  String get importAndroidNativeShareButton => 'Aus Apps teilen';

  @override
  String get importAndroidNativeShareTitle =>
      'Aus beliebigen Android-Apps importieren';

  @override
  String get importAndroidNativeShareDescription =>
      'Sende ganze Artikel oder markierte Absätze direkt an GapLingo ohne Bookmarklet.';

  @override
  String get importAndroidNativeShareSteps =>
      '1. Tippe im Browser auf Teilen -> GapLingo, um eine Artikel-URL automatisch zu importieren.\n2. Markiere in einer beliebigen App einen Absatz und tippe im Textauswahlmenü auf GapLingo.';

  @override
  String get settingsBackupSection => 'Sicherung & Wiederherstellung';

  @override
  String get settingsExportBackup => 'Backup exportieren (.json)';

  @override
  String get settingsExportSubtitle =>
      'Texte, Einstellungen und Übungshistorie sichern';

  @override
  String get settingsImportBackup => 'Backup importieren (.json)';

  @override
  String get settingsImportSubtitle =>
      'Aus einer Sicherungsdatei wiederherstellen';

  @override
  String backupExportSuccess(int texts, int sessions) {
    return 'Backup exportiert ($texts Texte, $sessions Übungen)';
  }

  @override
  String backupExportedToPath(String path) {
    return 'Backup gespeichert unter $path';
  }

  @override
  String get backupImportTitle => 'Backup importieren';

  @override
  String backupImportSummary(String date, int texts, int sessions) {
    return 'Backup vom $date: $texts Texte und $sessions abgeschlossene Übungen.';
  }

  @override
  String get backupImportMerge => 'Zusammenführen';

  @override
  String get backupImportReplace => 'Alles ersetzen';

  @override
  String backupImportSuccess(int texts, int sessions) {
    return '$texts Texte und $sessions Übungen wiederhergestellt';
  }

  @override
  String get backupImportInvalid =>
      'Ungültige oder nicht unterstützte GapLingo-Backupdatei.';

  @override
  String get collectionsSectionTitle => 'Sammlungen';

  @override
  String get collectionNewButton => 'Neue Sammlung';

  @override
  String get collectionCreateTitle => 'Sammlung erstellen';

  @override
  String get collectionEditTitle => 'Sammlung bearbeiten';

  @override
  String get collectionNameField => 'Name der Sammlung';

  @override
  String get collectionDescriptionField => 'Beschreibung (optional)';

  @override
  String get collectionCreated => 'Sammlung erstellt';

  @override
  String get collectionUpdated => 'Sammlung aktualisiert';

  @override
  String get collectionDeleteTitle => 'Sammlung löschen?';

  @override
  String get collectionDeleteAction => 'Sammlung löschen';

  @override
  String get collectionDeleteBody =>
      'Dadurch werden die Sammlung sowie alle darin enthaltenen heruntergeladenen Kapitel und Übungshistorien entfernt.';

  @override
  String collectionChapterCount(int count) {
    return '$count Kapitel';
  }

  @override
  String collectionProgressSummary(int downloaded, int total, int practiced) {
    return '$downloaded von $total geladen · $practiced geübt';
  }

  @override
  String collectionBookDetected(int count) {
    return 'Buch / Sammlung · $count Kapitel';
  }

  @override
  String get collectionSaveButton => 'Als Sammlung speichern';

  @override
  String get collectionSavedSnackbar => 'Sammlung gespeichert';

  @override
  String collectionChaptersTab(int count) {
    return 'Kapitel ($count)';
  }

  @override
  String get collectionOverviewTab => 'Übersicht';

  @override
  String get collectionDownloadAll => 'Alle laden';

  @override
  String collectionDownloadingProgress(int done, int total) {
    return 'Lade $done / $total…';
  }

  @override
  String get collectionDownloadChapter => 'Zum Laden tippen';

  @override
  String get collectionDownloadError => 'Kapitel konnte nicht geladen werden.';

  @override
  String get collectionAddText => 'Text hinzufügen';

  @override
  String get collectionAddExistingText => 'Vorhandenen Text hinzufügen';

  @override
  String get collectionNoStandaloneTexts =>
      'Keine weiteren freien Texte für diese Sprache in der Bibliothek.';

  @override
  String get collectionEmptyChapters =>
      'Noch keine Kapitel vorhanden. Füge unten vorhandene Texte oder neue Kapitel hinzu.';

  @override
  String get collectionRemoveChapter => 'Aus Sammlung entfernen';

  @override
  String collectionBreadcrumb(String title, int current, int total) {
    return '$title · Kapitel $current von $total';
  }

  @override
  String collectionNextChapter(String title) {
    return 'Nächstes Kapitel: $title';
  }

  @override
  String get collectionPrevChapter => 'Vorheriges Kapitel';

  @override
  String importAsCollectionButton(int count) {
    return 'Als Sammlung importieren ($count Kapitel)';
  }

  @override
  String get deleteTextTitle => 'Text löschen?';

  @override
  String get deleteTextBody =>
      'Dadurch werden der Text und die zugehörige Übungshistorie vom Gerät entfernt.';

  @override
  String get discoverCollectionBadge => 'Sammlung';

  @override
  String discoverCollectionChaptersBadge(int count) {
    return 'Sammlung · $count Kapitel';
  }

  @override
  String get discoverLoadMore => 'Mehr Texte laden';

  @override
  String get discoverLoadingMore => 'Weitere Texte werden geladen…';

  @override
  String get discoverNoMoreTexts => 'Keine weiteren Texte verfügbar';

  @override
  String get collectionSettingsTitle => 'Übungseinstellungen';

  @override
  String get collectionSettingsButton => 'Übungseinstellungen';

  @override
  String get collectionSettingsSummaryDefault =>
      'Standard-Übungseinstellungen der App';

  @override
  String get collectionSettingsSaved => 'Sammlungseinstellungen gespeichert';

  @override
  String get collectionSettingsReset => 'Zurücksetzen';

  @override
  String get collectionSettingsExerciseType => 'Standard-Übungstyp';

  @override
  String get collectionSettingsAutoType => 'Automatisch (zufällig)';

  @override
  String collectionSettingsUseAppDefault(String value) {
    return 'App-Standard ($value)';
  }

  @override
  String get textSettingsSaved => 'Texteinstellungen gespeichert';

  @override
  String textSettingsUseCollectionDefault(String value) {
    return 'Sammlungs-Standard ($value)';
  }

  @override
  String get textSettingsCustomBadge => 'Eigene Einstellungen';

  @override
  String get collectionStartExercise => 'Übung starten';

  @override
  String get dictionaryPlayPronunciation => 'Aussprache anhören';

  @override
  String get dictionaryAudioError =>
      'Aussprache konnte nicht abgespielt werden.';

  @override
  String get pwaUpdateAvailableBanner =>
      'Eine neue Version von GapLingo ist verfügbar.';

  @override
  String get pwaUpdateNow => 'Aktualisieren';

  @override
  String get pwaUpdateDismiss => 'Update-Hinweis schließen';

  @override
  String get settingsWebAppUpdate => 'Web-App-Update';

  @override
  String get settingsWebAppUpdateCheckSubtitle =>
      'Nach einer neueren bereitgestellten Version suchen';

  @override
  String get settingsWebAppUpdateChecking => 'Prüfe auf Web-App-Updates…';

  @override
  String get settingsWebAppUpdateReady =>
      'Neue Version bereit · Zum Aktualisieren neu laden';

  @override
  String get settingsWebAppUpdating => 'GapLingo wird aktualisiert…';

  @override
  String get settingsWebAppUpToDate =>
      'GapLingo nutzt bereits die neueste bereitgestellte Web-Version.';

  @override
  String get settingsWebAppUpdateCheckFailed =>
      'Web-App-Updates konnten nicht geprüft werden. Bitte Verbindung prüfen und erneut versuchen.';

  @override
  String get shareExerciseTitle => 'Übung teilen';

  @override
  String get shareExerciseSubtitle =>
      'Erstellt einen komprimierten Link mit diesem Text und den Übungseinstellungen.';

  @override
  String get shareCollectionTitle => 'Sammlung teilen';

  @override
  String get shareCollectionSubtitle =>
      'Veröffentlicht diese Sammlung samt Übungseinstellungen als GitHub Gist.';

  @override
  String get shareCopyLink => 'Link kopieren';

  @override
  String get shareLinkCopied => 'Link in die Zwischenablage kopiert';

  @override
  String get shareCopyJson => 'Sammlungs-JSON kopieren';

  @override
  String get shareJsonCopied => 'Sammlungs-JSON in die Zwischenablage kopiert';

  @override
  String shareLinkLengthLabel(int count) {
    return 'Link-Länge: $count Zeichen';
  }

  @override
  String get shareLinkLongWarning =>
      'Dieser Text ist lang; einige Messenger könnten den Link kürzen.';

  @override
  String get shareGistTokenLabel =>
      'GitHub Personal Access Token (Bereich: gist)';

  @override
  String get shareGistTokenRequired =>
      'Bitte ein GitHub Personal Access Token (Bereich: gist) eingeben.';

  @override
  String get shareGistTokenHint =>
      'ghp_... (nur lokal auf diesem Gerät gespeichert)';

  @override
  String get shareGistRememberToken => 'Token auf diesem Gerät speichern';

  @override
  String get shareGistClearToken => 'Gespeichertes Token löschen';

  @override
  String get shareGistPublicToggle => 'Öffentlicher Gist (sonst geheim)';

  @override
  String get shareGistPublishButton => 'GitHub Gist erstellen';

  @override
  String get shareGistOpenManual => 'gist.github.com öffnen';

  @override
  String get shareGistManualHint =>
      'Kein Token? Kopiere das Sammlungs-JSON, füge es auf gist.github.com als gaplingo-collection.json ein und teile den Gist-Link.';

  @override
  String get shareGistUrlLabel => 'GitHub Gist-URL';

  @override
  String get shareImportTitle => 'Geteilte Übung oder Sammlung importieren';

  @override
  String get shareImportInputHint =>
      'GapLingo-Link, GitHub Gist-URL, Gist-ID oder JSON einfügen';

  @override
  String get shareImportContinue => 'Öffnen';

  @override
  String get shareImportInvalid =>
      'Kein gültiger Share-Link, keine Gist-URL und kein gültiges JSON erkannt.';

  @override
  String get shareImportMissingLink =>
      'Kein geteilter Übungs- oder Sammlungslink angegeben.';

  @override
  String get sharePreviewExerciseTitle => 'Geteilte Übung';

  @override
  String get sharePreviewCollectionTitle => 'Geteilte Sammlung';

  @override
  String get sharePreviewLoading => 'Geteilte Sammlung wird geladen…';

  @override
  String get sharePreviewConfigTitle => 'Enthaltene Übungseinstellungen';

  @override
  String get shareSaveAndPractice => 'Speichern & Üben';

  @override
  String get shareSaveToLibrary => 'In Bibliothek speichern';

  @override
  String get shareSaveCollection => 'Sammlung in Bibliothek speichern';

  @override
  String shareItemCount(int count) {
    return '$count Texte';
  }

  @override
  String get shareRightsConfirmationLabel =>
      'Ich bestätige, dass ich die Rechte zum Teilen dieses Textes besitze oder er unter einer Creative-Commons- bzw. offenen Lizenz steht.';

  @override
  String get navDictionary => 'Wörterbuch';

  @override
  String get dictionarySaveWord => 'Im Wörterbuch speichern';

  @override
  String get dictionarySavedWord => 'Gespeichert';

  @override
  String dictionaryWordSavedSnackbar(String word) {
    return '„$word“ im Wörterbuch gespeichert';
  }

  @override
  String dictionaryWordRemovedSnackbar(String word) {
    return '„$word“ aus dem Wörterbuch entfernt';
  }

  @override
  String get dictionaryUndo => 'Rückgängig';

  @override
  String get dictionaryAddManual => 'Manuell hinzufügen';

  @override
  String get dictionaryEditNote => 'Notiz bearbeiten';

  @override
  String get dictionaryTitle => 'Wörterbuch';

  @override
  String get dictionarySearchHint =>
      'Wörter, Bedeutungen oder Notizen suchen...';

  @override
  String get dictionaryEmptyTitle => 'Noch keine Wörter gespeichert';

  @override
  String get dictionaryEmptyBody =>
      'Tippe beim Lesen auf ein Wort, um die Wiktionary-Definition offline zu speichern, oder füge manuell ein Wort hinzu.';

  @override
  String get dictionaryFilterEmptyTitle => 'Keine passenden Wörter';

  @override
  String get dictionaryFilterEmptyBody =>
      'Wähle einen anderen Filter oder leere deine Suche.';

  @override
  String get dictionaryAddWord => 'Wort hinzufügen';

  @override
  String get dictionaryFilterAll => 'Alle';

  @override
  String get dictionaryFilterDue => 'Fällig';

  @override
  String get dictionaryFilterFavorites => 'Favoriten';

  @override
  String get dictionaryFilterLearning => 'Am Lernen';

  @override
  String get dictionaryFilterMastered => 'Gemeistert';

  @override
  String get dictionarySortRecent => 'Zuletzt hinzugefügt';

  @override
  String get dictionarySortDue => 'Fällige zuerst';

  @override
  String get dictionarySortAlpha => 'Alphabetisch';

  @override
  String get dictionaryStatsSaved => 'Gespeichert';

  @override
  String get dictionaryStatsDue => 'Fällig';

  @override
  String get dictionaryStatsMastered => 'Gemeistert';

  @override
  String get dictionaryDueBadge => 'Fällig';

  @override
  String get dictionaryMasteryNew => 'Neu';

  @override
  String get dictionaryMasteryLearning => 'Am Lernen';

  @override
  String get dictionaryMasteryReviewing => 'Wiederholung';

  @override
  String get dictionaryMasteryMastered => 'Gemeistert';

  @override
  String get dictionaryPersonalNoteLabel => 'Eigene Notiz';

  @override
  String get dictionaryExampleLabel => 'Beispiel';

  @override
  String get dictionaryReviewStats => 'Lernfortschritt';

  @override
  String dictionaryAccuracyValue(int percent, int correct, int total) {
    return '$percent% richtig ($correct/$total)';
  }

  @override
  String dictionaryReviewsCount(int count) {
    return '$count Wiederholungen';
  }

  @override
  String get dictionaryNextReviewDueNow => 'Jetzt fällig';

  @override
  String dictionaryNextReviewInDays(int days) {
    return 'Nächste in ${days}T';
  }

  @override
  String get dictionaryDeleteTitle => 'Wort löschen?';

  @override
  String dictionaryDeleteBody(String word) {
    return 'Dadurch werden „$word“ und der Lernverlauf aus deinem lokalen Wörterbuch entfernt.';
  }

  @override
  String get dictionaryEditWord => 'Wort bearbeiten';

  @override
  String get dictionaryFormAddTitle => 'Wort hinzufügen';

  @override
  String get dictionaryFormEditTitle => 'Wort bearbeiten';

  @override
  String get dictionaryFormWordLabel => 'Wort oder Wendung';

  @override
  String get dictionaryFormWordRequired => 'Bitte ein Wort eingeben';

  @override
  String get dictionaryFormDefinitionLabel => 'Definition';

  @override
  String get dictionaryFormDefinitionRequired =>
      'Bitte eine Definition eingeben';

  @override
  String get dictionaryFormNoteLabel =>
      'Eigene Notiz oder Übersetzung (optional)';

  @override
  String get dictionaryFormPosLabel => 'Wortart (optional)';

  @override
  String get dictionaryFormIpaLabel => 'Aussprache / IPA (optional)';

  @override
  String get dictionaryFormExampleLabel => 'Beispielsatz (optional)';

  @override
  String get dictionaryDuplicateWordError =>
      'Ein anderer Eintrag nutzt dieses Wort bereits.';

  @override
  String get dictionaryWordUpdatedSnackbar => 'Wort aktualisiert';

  @override
  String get dictionaryWordAddedSnackbar => 'Wort zum Wörterbuch hinzugefügt';

  @override
  String get vocabPracticeButton => 'Wörter üben';

  @override
  String get vocabPracticeSetupTitle => 'Vokabeln üben';

  @override
  String get vocabPracticeModeLabel => 'Übungsmodus';

  @override
  String get vocabPracticeModeFlashcards => 'Lernkarten';

  @override
  String get vocabPracticeModeMultipleChoice => 'Multiple Choice';

  @override
  String get vocabPracticeModeTypeIn => 'Eintippen';

  @override
  String get vocabPracticeNeedMoreWords =>
      'Speichere mindestens 2 Wörter in dieser Sprache für Multiple Choice.';

  @override
  String get vocabPracticeScopeLabel => 'Auswahl';

  @override
  String vocabPracticeScopeDue(int count) {
    return 'Fällig ($count)';
  }

  @override
  String vocabPracticeScopeAll(int count) {
    return 'Alle ($count)';
  }

  @override
  String vocabPracticeScopeFavorites(int count) {
    return 'Favoriten ($count)';
  }

  @override
  String vocabPracticeScopeLearning(int count) {
    return 'Am Lernen ($count)';
  }

  @override
  String get vocabPracticeDirectionLabel => 'Richtung';

  @override
  String get vocabPracticeDirWordToDef => 'Wort zu Definition';

  @override
  String get vocabPracticeDirDefToWord => 'Definition zu Wort';

  @override
  String get vocabPracticeSessionSizeLabel => 'Umfang';

  @override
  String get vocabPracticeSessionAll => 'Alle';

  @override
  String get vocabPracticeStart => 'Übung starten';

  @override
  String get vocabPracticeShowAnswer => 'Antwort zeigen';

  @override
  String get vocabPracticeTapToReveal =>
      'Karte antippen, um die Antwort zu zeigen';

  @override
  String get vocabPracticeRatingAgain => 'Nochmal';

  @override
  String get vocabPracticeRatingHard => 'Schwer';

  @override
  String get vocabPracticeRatingGood => 'Gut';

  @override
  String get vocabPracticeRatingEasy => 'Leicht';

  @override
  String get vocabPracticeIntervalNow => 'Jetzt';

  @override
  String vocabPracticeIntervalDays(int days) {
    return '${days}T';
  }

  @override
  String get vocabPracticeTypeAnswerHint => 'Wort eintippen...';

  @override
  String get vocabPracticeRevealAnswer => 'Aufdecken';

  @override
  String get vocabPracticeCorrectFeedback => 'Richtig';

  @override
  String vocabPracticeWrongFeedback(String answer) {
    return 'Antwort: $answer';
  }

  @override
  String get vocabPracticeExitTitle => 'Übung verlassen?';

  @override
  String get vocabPracticeExitBody =>
      'Bisher abgeschlossene Bewertungen wurden bereits gespeichert.';

  @override
  String get vocabPracticeSummaryTitle => 'Übung abgeschlossen';

  @override
  String get vocabPracticeSummaryAccuracy => 'Genauigkeit';

  @override
  String get vocabPracticeSummaryReviewed => 'Geübt';

  @override
  String get vocabPracticeMissedWords => 'Zum Wiederholen';

  @override
  String get vocabPracticeAllCorrect =>
      'Alle Wörter in dieser Sitzung richtig beantwortet.';

  @override
  String get vocabPracticePracticeMissed => 'Fehler wiederholen';

  @override
  String get vocabPracticePracticeAgain => 'Nochmal üben';

  @override
  String get vocabPracticeBackToDictionary => 'Zurück zum Wörterbuch';

  @override
  String get vocabPracticeNoWordsForFilter =>
      'Keine Wörter passen zu dieser Auswahl.';

  @override
  String get vocabPracticeTitle => 'Vokabeltraining';

  @override
  String get vocabPracticeRequeuedNotice =>
      'Am Ende dieser Sitzung erneut eingereiht';

  @override
  String backupExportSuccessWithWords(int texts, int sessions, int words) {
    return 'Backup exportiert ($texts Texte, $sessions Sitzungen, $words Wörter)';
  }

  @override
  String backupImportSummaryWithWords(
    String date,
    int texts,
    int sessions,
    int words,
  ) {
    return 'Backup vom $date: $texts Texte, $sessions abgeschlossene Sitzungen und $words Wörterbuch-Einträge.';
  }

  @override
  String backupImportSuccessWithWords(int texts, int sessions, int words) {
    return '$texts Texte, $sessions Sitzungen und $words Wörter wiederhergestellt';
  }

  @override
  String get onboardingOpenTutorial => 'Interaktives Tutorial';

  @override
  String get settingsHelpSection => 'Hilfe';

  @override
  String get settingsTutorialTitle => 'Interaktives Tutorial';

  @override
  String get settingsTutorialSubtitle =>
      'Geführte Einführung und interaktive Demos erneut öffnen';

  @override
  String get tutorialTitle => 'Interaktives Tutorial';

  @override
  String tutorialStepProgress(int current, int total) {
    return 'Schritt $current von $total';
  }

  @override
  String get tutorialSkip => 'Überspringen';

  @override
  String get tutorialBack => 'Zurück';

  @override
  String get tutorialNext => 'Weiter';

  @override
  String get tutorialDone => 'Fertig';

  @override
  String get tutorialBackToSetup => 'Zurück zur Einrichtung';

  @override
  String get tutorialTryItLabel => 'Hier ausprobieren';

  @override
  String get tutorialResetDemo => 'Zurücksetzen';

  @override
  String get tutorialIntroTitle => 'Willkommen bei GapLingo';

  @override
  String get tutorialIntroBody =>
      'Mit GapLingo lernst du Englisch, Französisch, Deutsch und Tschechisch anhand echter Texte mit interaktivem Üben und Vokabeltraining.';

  @override
  String get tutorialIntroPointRealTexts =>
      'Lies und übe mit enthaltenen Beispielgeschichten, freien Artikeln, Büchern mit Kapiteln oder eigenen Texten.';

  @override
  String get tutorialIntroPointExercises =>
      'Trainiere Grammatik und Textverständnis mit Lückentexten, Wortstellungs- und Reihenfolgeübungen passend zu deinem GER-Niveau (A1 bis C2).';

  @override
  String get tutorialIntroPointVocab =>
      'Tippe beim Lesen auf unbekannte Wörter, um Definitionen nachzuschlagen und sie für das Vokabeltraining zu speichern.';

  @override
  String get tutorialIntroPointOffline =>
      'Funktioniert offline und speichert deine Bibliothek, dein Wörterbuch und deinen Fortschritt lokal auf deinem Gerät.';

  @override
  String get tutorialStep1Title => 'Das Hauptmenü im Überblick';

  @override
  String get tutorialStep1Body =>
      'Tippe unten auf einen Bereich, um zu sehen, was du in Bibliothek, Entdecken, Wörterbuch, Fortschritt und Einstellungen tun kannst.';

  @override
  String get tutorialWorkflowLibraryDesc =>
      'Öffne deine gespeicherten Texte und Übungen. Einige Beispieltexte sind bereits enthalten, damit du direkt loslegen kannst.';

  @override
  String get tutorialWorkflowDiscoverDesc =>
      'Finde und lade neue Artikel und mehrkapitelige Bücher aus Wikipedia, Wikisource, Klexikon, Vikidia und Global Voices oder importiere per URL.';

  @override
  String get tutorialWorkflowDictionaryDesc =>
      'Speichere Vokabeln beim Lesen und übe sie mit Lernkarten, Multiple Choice und Eintippen.';

  @override
  String get tutorialWorkflowProgressDesc =>
      'Verfolge deine Genauigkeit, abgeschlossenen Sitzungen und Lernserien im Überblick.';

  @override
  String get tutorialWorkflowSettingsDesc =>
      'Passe Sprachen, GER-Niveau, Lesedesign, Übungsmodus und JSON-Backups an oder öffne dieses Tutorial erneut.';

  @override
  String get tutorialStep2Title => 'Texte finden und ordnen';

  @override
  String get tutorialStep2Body =>
      'Filtere deine Bibliothek nach GER-Niveau, bündle mehrkapitelige Bücher in Sammlungen oder lade Artikel über Entdecken und URLs.';

  @override
  String get tutorialSampleStarterTitle => 'Starter-Geschichte';

  @override
  String get tutorialSampleStarterMeta => 'Integrierter Offline-Text';

  @override
  String get tutorialSampleCollectionTitle => 'Fabel-Sammlung';

  @override
  String get tutorialSampleCollectionMeta => 'Wikisource-Buch mit Kapiteln';

  @override
  String get tutorialSamplePastedTitle => 'Importierter Nachrichtenartikel';

  @override
  String get tutorialSamplePastedMeta => 'Eingefügt oder per URL geladen';

  @override
  String get tutorialStep3Title => 'Mit interaktiven Übungen trainieren';

  @override
  String get tutorialStep3Body =>
      'Probiere unten eine kurze Lückentext-Demo aus. Nutze Hinweis für einen Tipp oder blende mit Original den ganzen Satz ein.';

  @override
  String get tutorialExerciseTryAgain =>
      'Probiere eine andere Option oder tippe auf Hinweis.';

  @override
  String get tutorialExerciseSolved => 'Alle Lücken gelöst.';

  @override
  String get tutorialExerciseOriginal => 'Original';

  @override
  String get tutorialStep4Title => 'Gespeicherte Vokabeln wiederholen';

  @override
  String get tutorialStep4Body =>
      'Beim Lesen gespeicherte Wörter werden zu Lernkarten. Decke die Bedeutung auf und bewerte, wie gut du das Wort kanntest.';

  @override
  String tutorialVocabScheduledFeedback(String interval) {
    return 'Nächste Wiederholung (Demo): $interval';
  }

  @override
  String get tutorialStep5Title => 'Bereit zum Start';

  @override
  String get tutorialStep5Body =>
      'Alle Daten bleiben standardmäßig auf deinem Gerät. Übungsmodus, Design und Backups kannst du jederzeit in den Einstellungen anpassen.';

  @override
  String get tutorialSummaryProgress =>
      'Verfolge Genauigkeit, Sitzungen und Serien unter Fortschritt.';

  @override
  String get tutorialSummaryShare =>
      'Teile Übungen oder Sammlungen per Link oder GitHub Gist.';

  @override
  String get tutorialSummaryBackup =>
      'Exportiere und importiere JSON-Backups jederzeit in den Einstellungen.';

  @override
  String get tutorialSummaryReopen =>
      'Öffne dieses Tutorial jederzeit unter Hilfe in den Einstellungen.';

  @override
  String get readerContinueExercise => 'Übung fortsetzen';

  @override
  String get readerChooseExercise => 'Übung wählen';

  @override
  String readerInProgressBanner(String type, int done, int total) {
    return 'In Bearbeitung: $type · $done/$total';
  }

  @override
  String get pickerStartOver => 'Neu starten';

  @override
  String get progressInProgress => 'Laufende Übungen';

  @override
  String get progressContinueSession => 'Fortsetzen';

  @override
  String get progressDiscardSession => 'Sitzung verwerfen';

  @override
  String get progressDiscardSessionTitle => 'Unvollständige Übung verwerfen?';

  @override
  String get progressDiscardSessionBody =>
      'Dein gespeicherter Fortschritt für diese Sitzung wird entfernt.';

  @override
  String get progressDiscardConfirm => 'Verwerfen';

  @override
  String exerciseInsufficientItemsPart(String exercise) {
    return 'In diesem Teil gibt es nicht genügend passende Wörter für $exercise.';
  }

  @override
  String exerciseInsufficientItemsText(String exercise) {
    return 'In diesem Text gibt es nicht genügend passende Wörter für $exercise.';
  }

  @override
  String exerciseNeedsMoreParagraphsPart(String exercise) {
    return 'Dieser Teil benötigt mindestens 2 Absätze für $exercise.';
  }

  @override
  String exerciseNeedsMoreParagraphsText(String exercise) {
    return 'Dieser Text benötigt mindestens 2 Absätze für $exercise.';
  }

  @override
  String exerciseNeedsMoreSentencesPart(String exercise) {
    return 'Dieser Teil benötigt mindestens 2 Sätze für $exercise.';
  }

  @override
  String exerciseNeedsMoreSentencesText(String exercise) {
    return 'Dieser Text benötigt mindestens 2 Sätze für $exercise.';
  }

  @override
  String get exerciseInsufficientContinuePartHint =>
      'Du kannst diesen Teil unten weiterlesen und andere Teile des Textes üben.';

  @override
  String get exerciseInsufficientContinueTextHint =>
      'Du kannst den Text unten weiterlesen oder eine andere Übung ausprobieren.';
}
