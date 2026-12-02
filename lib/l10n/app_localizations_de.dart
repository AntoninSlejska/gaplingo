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
  String get pickerExerciseMissingWords => 'Sätze vervollständigen';

  @override
  String get pickerExerciseMissingWordsDesc =>
      'Schlüsselwörter zurück in den Text setzen';

  @override
  String get pickerExerciseParagraphOrder => 'Abschnitte ordnen';

  @override
  String get pickerExerciseParagraphOrderDesc =>
      'Gemischte Absätze in die richtige Reihenfolge bringen';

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
  String exerciseSentenceProgress(int current, int total) {
    return 'Satz $current von $total';
  }

  @override
  String get exerciseSentenceInstruction =>
      'Tippe auf die Wörter unten, um den Satz zu bilden:';

  @override
  String get exerciseExitTitle => 'Übung verlassen?';

  @override
  String get exerciseExitBody => 'Dein aktueller Fortschritt wird gespeichert.';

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
  String get settingsLanguagePacks => 'Installierte Sprachpakete';

  @override
  String settingsLanguagePacksSubtitle(int count, String codes) {
    return '$count Pakete geladen ($codes)';
  }

  @override
  String get settingsAbout => 'Über GapLingo & Open-Source-Lizenzen';

  @override
  String get settingsVersion => 'GapLingo v1.0.0 (MIT-Lizenz)';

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
  String get importFromUrlHint => 'https://de.wikipedia.org/wiki/...';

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
  String get deleteTextTitle => 'Text löschen?';

  @override
  String get deleteTextBody =>
      'Dadurch werden der Text und die zugehörige Übungshistorie vom Gerät entfernt.';
}
