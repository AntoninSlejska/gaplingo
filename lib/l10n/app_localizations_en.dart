// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'GapLingo';

  @override
  String get navLibrary => 'Library';

  @override
  String get navDiscover => 'Discover';

  @override
  String get navProgress => 'Progress';

  @override
  String get navSettings => 'Settings';

  @override
  String get onboardingTitle => 'Learn from real texts';

  @override
  String get onboardingSubtitle =>
      'Turn articles, stories, and fables into interactive exercises—completely offline.';

  @override
  String get onboardingUiLanguage => 'App interface language';

  @override
  String get onboardingTargetLanguage => 'Language you want to practice';

  @override
  String get onboardingCefrLevel => 'Your current level';

  @override
  String get onboardingExerciseMode => 'Exercise mode';

  @override
  String get exerciseModeSimple => 'Simple';

  @override
  String get exerciseModeAdvanced => 'Advanced';

  @override
  String get exerciseModeSimpleDesc =>
      '4 core exercises: Articles, Prepositions, Missing Words, Word Order';

  @override
  String get exerciseModeAdvancedDesc =>
      'All 9 exercises, customizable in Settings';

  @override
  String get onboardingGetStarted => 'Start Learning';

  @override
  String get cefrAll => 'All';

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
  String get librarySearchHint => 'Search titles or text...';

  @override
  String get libraryFavoritesOnly => 'Favorites';

  @override
  String get favoriteAddTooltip => 'Add to Favorites';

  @override
  String get favoriteRemoveTooltip => 'Remove from Favorites';

  @override
  String get libraryEmptyTitle => 'No texts match your filter';

  @override
  String get libraryEmptyBody =>
      'Try another CEFR level, clear your search, or paste your own text.';

  @override
  String get libraryAddText => 'Paste Text';

  @override
  String libraryWordCount(int count) {
    return '$count words';
  }

  @override
  String libraryReadMinutes(int minutes) {
    return '$minutes min read';
  }

  @override
  String libraryBestScore(int percent) {
    return 'Best $percent%';
  }

  @override
  String get importTitle => 'Paste Your Own Text';

  @override
  String get importTitleField => 'Title';

  @override
  String get importLanguageField => 'Article language';

  @override
  String get importTitleRequired => 'Please enter a title';

  @override
  String get importBodyField => 'Text content';

  @override
  String importBodyHint(String language) {
    return 'Paste or write a text in $language (at least 40 characters)...';
  }

  @override
  String get importBodyTooShort => 'Please enter at least 40 characters';

  @override
  String get importSourceField => 'Source (optional)';

  @override
  String get importUrlField => 'Source URL (optional)';

  @override
  String get importEstimatedLevel => 'Estimated CEFR level';

  @override
  String get importSaveButton => 'Save to Library';

  @override
  String get importSavedSuccess => 'Text saved to library';

  @override
  String get readerPracticeButton => 'Practice This Text';

  @override
  String get readerTypography => 'Reading Style';

  @override
  String get readerFontSize => 'Text size';

  @override
  String get readerTheme => 'Theme';

  @override
  String get readerThemeSystem => 'System';

  @override
  String get readerThemeLight => 'Light';

  @override
  String get readerThemeSepia => 'Sepia';

  @override
  String get readerThemeDark => 'Dark';

  @override
  String get readerHighlightLabel => 'Study Highlight:';

  @override
  String get readerHighlightOff => 'Off';

  @override
  String get readerHighlightArticles => 'Articles';

  @override
  String get readerHighlightPrepositions => 'Prepositions';

  @override
  String get readerHighlightConjunctions => 'Conjunctions';

  @override
  String get readerHighlightAuxiliaries => 'Auxiliaries';

  @override
  String get readerTestHighlighted => 'Test Highlighted Words';

  @override
  String readerSourceAttribution(String source, String license) {
    return 'Source: $source ($license)';
  }

  @override
  String get pickerTitle => 'Choose Exercise';

  @override
  String get pickerExerciseArticles => 'Article Gap Fill';

  @override
  String get pickerExerciseArticlesDesc =>
      'Fill in missing articles in context';

  @override
  String get pickerExercisePrepositions => 'Preposition Gap Fill';

  @override
  String get pickerExercisePrepositionsDesc =>
      'Practice prepositions in real sentences';

  @override
  String get pickerExerciseConjunctions => 'Conjunctions & Connectors';

  @override
  String get pickerExerciseConjunctionsDesc =>
      'Connect clauses with the right linking word';

  @override
  String get pickerExerciseAuxiliaries => 'Auxiliary & Modal Verbs';

  @override
  String get pickerExerciseAuxiliariesDesc =>
      'Practice tense, passive, and modal verbs';

  @override
  String get pickerExerciseMissingWords => 'Missing Words';

  @override
  String get pickerExerciseMissingWordsDesc =>
      'Place key vocabulary back into the text';

  @override
  String get pickerExerciseCTest => 'C-Test (Word Endings)';

  @override
  String get pickerExerciseCTestDesc =>
      'Complete the second half of words in context';

  @override
  String get pickerExerciseParagraphOrder => 'Paragraph Sequence';

  @override
  String get pickerExerciseParagraphOrderDesc =>
      'Arrange shuffled paragraphs in order';

  @override
  String get pickerExerciseSentenceOrder => 'Sentence Sequence';

  @override
  String get pickerExerciseSentenceOrderDesc =>
      'Arrange shuffled sentences in order';

  @override
  String get pickerExerciseWordOrder => 'Word Order';

  @override
  String get pickerExerciseWordOrderDesc =>
      'Rebuild each sentence word by word';

  @override
  String pickerItemsCount(int count) {
    return '$count items';
  }

  @override
  String get pickerNeedsMoreParagraphs => 'Needs at least 2 paragraphs';

  @override
  String get pickerNeedsMoreSentences => 'Needs at least 2 sentences';

  @override
  String get pickerNotEnoughItems => 'Not enough matching items in this text';

  @override
  String get pickerInputMode => 'Input Mode';

  @override
  String get pickerModeMultipleChoice => 'Easy (Choice)';

  @override
  String get pickerModeWordBank => 'Medium (Bank)';

  @override
  String get pickerModeTypeIn => 'Hard (Type)';

  @override
  String get pickerDensity => 'Gap Density';

  @override
  String get pickerDensityLight => 'Light';

  @override
  String get pickerDensityStandard => 'Standard';

  @override
  String get pickerDensityFull => 'Full';

  @override
  String get pickerInstantFeedback => 'Instant feedback';

  @override
  String get pickerCaseSensitive => 'Case-sensitive typing';

  @override
  String get pickerStartExercise => 'Start Exercise';

  @override
  String exerciseProgress(int done, int total) {
    return '$done / $total';
  }

  @override
  String get exerciseShowOriginal => 'Original';

  @override
  String get exerciseShowTest => 'Exercise';

  @override
  String get exerciseHint => 'Hint';

  @override
  String get exerciseReveal => 'Reveal';

  @override
  String get exerciseCheck => 'Check';

  @override
  String get exerciseFinish => 'Finish';

  @override
  String get exerciseNext => 'Next';

  @override
  String get exercisePrev => 'Prev';

  @override
  String get exerciseTypeAnswerHint => 'Type missing word...';

  @override
  String get exerciseTypeEndingHint => 'Type missing ending...';

  @override
  String get exerciseTapBlankHint => 'Tap any blank to start';

  @override
  String get exerciseWordBankEmpty => 'All words placed!';

  @override
  String get exerciseParagraphInstruction =>
      'Drag paragraphs or use arrows to put the text in the right order.';

  @override
  String get exerciseParagraphPerfect =>
      'All paragraphs are in the correct order!';

  @override
  String exerciseParagraphWrongCount(int wrong, int total) {
    return '$wrong of $total paragraphs are out of place.';
  }

  @override
  String get exerciseSentenceOrderInstruction =>
      'Drag sentences or use arrows to put them in the right order.';

  @override
  String get exerciseSentenceOrderPerfect =>
      'All sentences are in the correct order!';

  @override
  String exerciseSentenceOrderWrongCount(int wrong, int total) {
    return '$wrong of $total sentences are out of place.';
  }

  @override
  String exerciseSentenceProgress(int current, int total) {
    return 'Sentence $current of $total';
  }

  @override
  String get exerciseSentenceInstruction =>
      'Tap words below to fill the blanks, or drag words to move them:';

  @override
  String get exerciseExitTitle => 'Leave exercise?';

  @override
  String get exerciseExitBody =>
      'Your current progress will be saved so you can continue later.';

  @override
  String get exerciseExitLeave => 'Leave';

  @override
  String get exerciseExitStay => 'Keep practicing';

  @override
  String get resultsTitle => 'Exercise Results';

  @override
  String get resultsFirstTry => 'First-Try Accuracy';

  @override
  String get resultsFinalScore => 'Final Score';

  @override
  String get resultsDuration => 'Time';

  @override
  String get resultsHintsUsed => 'Hints Used';

  @override
  String get resultsMistakesTitle => 'Review Mistakes';

  @override
  String get resultsNoMistakes => 'Flawless! No mistakes on this run.';

  @override
  String resultsYourAnswer(String answer) {
    return 'Your answer: $answer';
  }

  @override
  String resultsCorrectAnswer(String answer) {
    return 'Correct: $answer';
  }

  @override
  String get resultsEmptyAnswer => '(empty)';

  @override
  String resultsAttemptsCount(int count) {
    return 'Solved in $count attempts';
  }

  @override
  String get resultsRetry => 'Retry Exercise';

  @override
  String get resultsTryAnother => 'Another Exercise';

  @override
  String get resultsBackToLibrary => 'Back to Library';

  @override
  String resultsContinuePart(int next, int total) {
    return 'Continue to Part $next of $total';
  }

  @override
  String resultsReadNextPart(int next) {
    return 'Read Part $next';
  }

  @override
  String partIndicator(int current, int total) {
    return 'Part $current of $total';
  }

  @override
  String discoverPartsSummary(int paragraphs, int parts) {
    return '$paragraphs paragraphs · $parts parts';
  }

  @override
  String get discoverTitle => 'Discover Open Texts';

  @override
  String discoverSubtitle(String language) {
    return 'Browse open-licensed articles in $language and save them for offline practice.';
  }

  @override
  String discoverSearchHint(String source) {
    return 'Search $source...';
  }

  @override
  String get discoverRefresh => 'Load fresh articles';

  @override
  String get discoverSavedBadge => 'Saved';

  @override
  String get discoverOpenInReader => 'Open in Reader';

  @override
  String get discoverEmptyTitle => 'No matching articles found';

  @override
  String get discoverEmptyBody =>
      'Try a different search term or tap refresh for random articles.';

  @override
  String get discoverErrorBody =>
      'Could not load articles right now. Check your internet connection and try again.';

  @override
  String get discoverRetry => 'Retry';

  @override
  String get discoverLoadingArticle => 'Loading article...';

  @override
  String discoverExcerptLabel(int words) {
    return 'Excerpt (${words}w)';
  }

  @override
  String discoverFullTextLabel(int words) {
    return 'Full (${words}w)';
  }

  @override
  String get discoverSaveOffline => 'Save Offline';

  @override
  String get discoverSaveAndRead => 'Save & Read';

  @override
  String get discoverSavedSnackbar => 'Saved to your offline library';

  @override
  String get discoverPasteCta => 'Paste Text';

  @override
  String get progressTitle => 'Your Progress';

  @override
  String get progressTestsCompleted => 'Tests Completed';

  @override
  String get progressAvgAccuracy => 'Avg Accuracy';

  @override
  String get progressStreakDays => 'Day Streak';

  @override
  String get progressTextsPracticed => 'Texts Practiced';

  @override
  String get progressByExercise => 'Accuracy by Exercise Type';

  @override
  String get progressByLevel => 'Accuracy by CEFR Level';

  @override
  String get progressRecentSessions => 'Recent Sessions';

  @override
  String get progressEmpty =>
      'Complete your first exercise to see statistics and history here.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsUiLanguage => 'Interface Language';

  @override
  String get settingsTargetLanguage => 'Default Learning Language';

  @override
  String get settingsCefrLevel => 'Default CEFR Level';

  @override
  String get settingsParagraphsPerPart => 'Paragraphs per Part';

  @override
  String get settingsParagraphsAll => 'All (no split)';

  @override
  String get settingsReadingTheme => 'Reading Theme';

  @override
  String get settingsFontSize => 'Default Font Size';

  @override
  String get settingsFontSizeDescription =>
      'Applies to reading texts and exercises.';

  @override
  String get settingsFontSizePreviewLabel => 'Preview';

  @override
  String get settingsFontSizePreviewText =>
      'Reading short texts every day helps new vocabulary feel natural in context.';

  @override
  String get settingsLanguagePacks => 'Installed Language Packs';

  @override
  String settingsLanguagePacksSubtitle(int count, String codes) {
    return '$count packs loaded ($codes)';
  }

  @override
  String get settingsAbout => 'About & Open-Source Licenses';

  @override
  String settingsVersion(String version) {
    return 'GapLingo $version (MIT License)';
  }

  @override
  String get settingsCurrentVersion => 'Installed Version';

  @override
  String get settingsLatestRelease => 'Latest Release';

  @override
  String get settingsLatestReleaseChecking => 'Checking GitHub releases…';

  @override
  String settingsLatestReleaseUpToDate(String version) {
    return '$version · Up to date';
  }

  @override
  String settingsLatestReleaseUpdateAvailable(String version) {
    return '$version · Update available';
  }

  @override
  String get settingsLatestReleaseUnavailable =>
      'Unavailable offline · Tap to view GitHub Releases';

  @override
  String get settingsLatestReleaseRefresh => 'Check for latest release';

  @override
  String get settingsRepository => 'Source Code (GitHub)';

  @override
  String get settingsRepositorySubtitle => 'github.com/AntoninSlejska/gaplingo';

  @override
  String get settingsReportIssue =>
      'Report a Problem or Suggest an Improvement';

  @override
  String get settingsReportIssueSubtitle =>
      'Open GitHub Issues for bug reports and ideas';

  @override
  String get settingsPrivacyPolicy => 'Privacy Policy';

  @override
  String get settingsPrivacyPolicySubtitle =>
      'slejska.eu/gaplingo/privacy.html';

  @override
  String get settingsExerciseSection => 'Exercises';

  @override
  String get settingsExerciseMode => 'Exercise Mode';

  @override
  String get settingsAvailableExercises => 'Available Exercises';

  @override
  String get settingsAvailableExercisesHint =>
      'Select at least one exercise type';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get readerTapWordHint => 'Tap any word for its Wiktionary definition';

  @override
  String get dictionaryLoading => 'Looking up definition…';

  @override
  String dictionaryNotFound(String word) {
    return 'No Wiktionary definition found for \"$word\".';
  }

  @override
  String get dictionaryError => 'Could not load definition from Wiktionary.';

  @override
  String get dictionaryRetry => 'Retry';

  @override
  String get dictionaryBack => 'Back';

  @override
  String get dictionaryOpenWiktionary => 'Open on Wiktionary';

  @override
  String get dictionaryAttribution =>
      'Definitions from Wiktionary (CC BY-SA 4.0)';

  @override
  String get sourceOpenLink => 'Open source link';

  @override
  String get sourceCopyLink => 'Copy source link';

  @override
  String get sourceLinkCopied => 'Source link copied to clipboard';

  @override
  String get readerEditText => 'Edit text';

  @override
  String get readerDeleteText => 'Delete Text';

  @override
  String get editTextTitle => 'Edit Text';

  @override
  String get editTextSaveButton => 'Save Changes';

  @override
  String get editTextSaved => 'Text updated';

  @override
  String get editTextRecalculateLevel => 'Auto-estimate CEFR';

  @override
  String get editTextDuplicateUrl =>
      'Another text in this language already uses this URL.';

  @override
  String get importFromUrlTitle => 'Import from URL';

  @override
  String get importFromUrlHint => 'https://example.org/article...';

  @override
  String get importFetchButton => 'Fetch';

  @override
  String get importFetching => 'Fetching article…';

  @override
  String get importFetchSuccess => 'Article fetched into form';

  @override
  String get importFetchError => 'Could not fetch an article from that URL.';

  @override
  String get importInvalidUrl => 'Enter a valid http:// or https:// URL.';

  @override
  String get importLegalDisclaimer =>
      'Imported texts are stored locally on your device for personal study only. Only publicly accessible pages are supported. Please respect copyright and source licenses.';

  @override
  String get importPrivateUrlBlocked =>
      'Local and private network addresses are blocked for security.';

  @override
  String get importPaywallOrLoginError =>
      'This page appears to require a login or subscription. GapLingo only imports publicly accessible pages.';

  @override
  String get importCorsBlockedError =>
      'This website blocks direct browser requests. Use the Bookmarklet or copy and paste the text below.';

  @override
  String get importUnsupportedContentError =>
      'This URL did not return a supported HTML or plain-text page.';

  @override
  String get importResponseTooLargeError =>
      'This page is too large to import (limit: 10 MB).';

  @override
  String get importEmptyContentError =>
      'Could not find enough readable text on that page.';

  @override
  String get importDuplicateUrlError =>
      'A text from this URL is already saved in your library.';

  @override
  String get importBookmarkletButton => 'Bookmarklet';

  @override
  String get importBookmarkletTitle => 'Web Bookmarklet';

  @override
  String get importBookmarkletDescription =>
      'Send text from the current browser tab straight to GapLingo on this device using the URL hash fragment.';

  @override
  String get importBookmarkletSteps =>
      '1. Copy the code below.\n2. Create a new browser bookmark and paste the code into its URL field.\n3. Open a public article (optionally select text) and click the bookmark.';

  @override
  String get importBookmarkletCopy => 'Copy Bookmarklet';

  @override
  String get importBookmarkletCopied => 'Bookmarklet code copied to clipboard';

  @override
  String get importBookmarkletInvalid =>
      'Could not read the imported bookmarklet data.';

  @override
  String get importPasteClipboardButton => 'Paste from Clipboard';

  @override
  String get importClipboardPastedText => 'Text pasted from clipboard';

  @override
  String get importClipboardEmpty =>
      'Clipboard is empty. Copy a URL or article text first.';

  @override
  String get importClipboardTooShort =>
      'Copy a valid URL or at least 40 characters of article text.';

  @override
  String get importCorsBlockedMobileError =>
      'This website blocks direct browser requests. Copy the article text and tap Paste from Clipboard, or use the Share shortcut.';

  @override
  String get importIosShortcutButton => 'iPhone Shortcut';

  @override
  String get importIosShortcutTitle => 'Send to GapLingo Shortcut';

  @override
  String get importIosShortcutDescription =>
      'Import articles directly from Safari via the iOS Share menu without a bookmarklet.';

  @override
  String get importIosShortcutInstall => 'Install Apple Shortcut';

  @override
  String get importIosShortcutSteps =>
      '1. Open Shortcuts and create a shortcut with Show in Share Sheet enabled for Safari web pages and URLs.\n2. Add URL Encode with Shortcut Input.\n3. Add Open URLs using the template below followed by the encoded URL.';

  @override
  String get importIosShortcutCopyTemplate => 'Copy Import URL Template';

  @override
  String get importIosShortcutTemplateCopied =>
      'Import URL template copied to clipboard';

  @override
  String get importAndroidPwaShareButton => 'Share from Chrome';

  @override
  String get importAndroidPwaShareTitle => 'Share from Android Browser';

  @override
  String get importAndroidPwaShareDescription =>
      'Install GapLingo to your Home Screen to send articles in one tap from Chrome.';

  @override
  String get importAndroidPwaShareSteps =>
      '1. Open Chrome menu and tap Add to Home Screen or Install app.\n2. Open any public article and tap Share -> GapLingo.\n3. Alternatively, copy text and tap Paste from Clipboard above.';

  @override
  String get importAndroidNativeShareButton => 'Share from any app';

  @override
  String get importAndroidNativeShareTitle => 'Import from Any Android App';

  @override
  String get importAndroidNativeShareDescription =>
      'Send full articles or highlighted paragraphs straight into GapLingo without a bookmarklet.';

  @override
  String get importAndroidNativeShareSteps =>
      '1. In your browser, tap Share -> GapLingo to import an article URL automatically.\n2. In any app, highlight a paragraph and tap GapLingo in the text selection menu.';

  @override
  String get settingsBackupSection => 'Backup & Restore';

  @override
  String get settingsExportBackup => 'Export Backup (.json)';

  @override
  String get settingsExportSubtitle =>
      'Save texts, settings, and exercise history';

  @override
  String get settingsImportBackup => 'Import Backup (.json)';

  @override
  String get settingsImportSubtitle => 'Restore or merge from a backup file';

  @override
  String backupExportSuccess(int texts, int sessions) {
    return 'Backup exported ($texts texts, $sessions sessions)';
  }

  @override
  String backupExportedToPath(String path) {
    return 'Backup saved to $path';
  }

  @override
  String get backupImportTitle => 'Import Backup';

  @override
  String backupImportSummary(String date, int texts, int sessions) {
    return 'Backup from $date: $texts texts and $sessions completed sessions.';
  }

  @override
  String get backupImportMerge => 'Merge';

  @override
  String get backupImportReplace => 'Replace All';

  @override
  String backupImportSuccess(int texts, int sessions) {
    return 'Restored $texts texts and $sessions sessions';
  }

  @override
  String get backupImportInvalid =>
      'Invalid or unsupported GapLingo backup file.';

  @override
  String get collectionsSectionTitle => 'Collections';

  @override
  String get collectionNewButton => 'New Collection';

  @override
  String get collectionCreateTitle => 'Create Collection';

  @override
  String get collectionEditTitle => 'Edit Collection';

  @override
  String get collectionNameField => 'Collection title';

  @override
  String get collectionDescriptionField => 'Description (optional)';

  @override
  String get collectionCreated => 'Collection created';

  @override
  String get collectionUpdated => 'Collection updated';

  @override
  String get collectionDeleteTitle => 'Delete collection?';

  @override
  String get collectionDeleteAction => 'Delete Collection';

  @override
  String get collectionDeleteBody =>
      'This removes the collection along with its downloaded chapters and exercise history.';

  @override
  String collectionChapterCount(int count) {
    return '$count chapters';
  }

  @override
  String collectionProgressSummary(int downloaded, int total, int practiced) {
    return '$downloaded of $total downloaded · $practiced practiced';
  }

  @override
  String collectionBookDetected(int count) {
    return 'Book / Collection · $count chapters';
  }

  @override
  String get collectionSaveButton => 'Save as Collection';

  @override
  String get collectionSavedSnackbar => 'Collection saved';

  @override
  String collectionChaptersTab(int count) {
    return 'Chapters ($count)';
  }

  @override
  String get collectionOverviewTab => 'Overview';

  @override
  String get collectionDownloadAll => 'Download All';

  @override
  String collectionDownloadingProgress(int done, int total) {
    return 'Downloading $done / $total…';
  }

  @override
  String get collectionDownloadChapter => 'Tap to download';

  @override
  String get collectionDownloadError => 'Could not download chapter.';

  @override
  String get collectionAddText => 'Add Text';

  @override
  String get collectionAddExistingText => 'Add Existing Text';

  @override
  String get collectionNoStandaloneTexts =>
      'No other standalone texts for this language in Library.';

  @override
  String get collectionEmptyChapters =>
      'No chapters yet. Add existing texts or create a new chapter below.';

  @override
  String get collectionRemoveChapter => 'Remove from collection';

  @override
  String collectionBreadcrumb(String title, int current, int total) {
    return '$title · Chapter $current of $total';
  }

  @override
  String collectionNextChapter(String title) {
    return 'Next Chapter: $title';
  }

  @override
  String get collectionPrevChapter => 'Previous Chapter';

  @override
  String importAsCollectionButton(int count) {
    return 'Import as Collection ($count chapters)';
  }

  @override
  String get deleteTextTitle => 'Delete text?';

  @override
  String get deleteTextBody =>
      'This removes the text and its saved exercise history from your device.';

  @override
  String get discoverCollectionBadge => 'Collection';

  @override
  String discoverCollectionChaptersBadge(int count) {
    return 'Collection · $count chapters';
  }

  @override
  String get discoverLoadMore => 'Load More Texts';

  @override
  String get discoverLoadingMore => 'Loading more…';

  @override
  String get discoverNoMoreTexts => 'No more texts available';

  @override
  String get collectionSettingsTitle => 'Exercise Settings';

  @override
  String get collectionSettingsButton => 'Exercise Settings';

  @override
  String get collectionSettingsSummaryDefault =>
      'Using app default exercise settings';

  @override
  String get collectionSettingsSaved => 'Collection settings saved';

  @override
  String get collectionSettingsReset => 'Reset to defaults';

  @override
  String get collectionSettingsExerciseType => 'Default exercise type';

  @override
  String get collectionSettingsAutoType => 'Auto (random)';

  @override
  String collectionSettingsUseAppDefault(String value) {
    return 'App default ($value)';
  }

  @override
  String get textSettingsSaved => 'Text settings saved';

  @override
  String textSettingsUseCollectionDefault(String value) {
    return 'Collection default ($value)';
  }

  @override
  String get textSettingsCustomBadge => 'Custom settings';

  @override
  String get collectionStartExercise => 'Start Exercise';

  @override
  String get dictionaryPlayPronunciation => 'Listen to pronunciation';

  @override
  String get dictionaryAudioError => 'Could not play pronunciation audio.';

  @override
  String get pwaUpdateAvailableBanner =>
      'A new version of GapLingo is available.';

  @override
  String get pwaUpdateNow => 'Update';

  @override
  String get pwaUpdateDismiss => 'Dismiss update notice';

  @override
  String get settingsWebAppUpdate => 'Web App Update';

  @override
  String get settingsWebAppUpdateCheckSubtitle =>
      'Check for a newer deployed version';

  @override
  String get settingsWebAppUpdateChecking => 'Checking for web app updates…';

  @override
  String get settingsWebAppUpdateReady =>
      'New version ready · Reload to update';

  @override
  String get settingsWebAppUpdating => 'Updating GapLingo…';

  @override
  String get settingsWebAppUpToDate =>
      'GapLingo is already on the latest deployed web version.';

  @override
  String get settingsWebAppUpdateCheckFailed =>
      'Could not check for web app updates. Check your connection and try again.';

  @override
  String get shareExerciseTitle => 'Share Exercise';

  @override
  String get shareExerciseSubtitle =>
      'Generate a compressed link containing this text and its exercise settings.';

  @override
  String get shareCollectionTitle => 'Share Collection';

  @override
  String get shareCollectionSubtitle =>
      'Publish this collection and its exercise settings to a GitHub Gist.';

  @override
  String get shareCopyLink => 'Copy Share Link';

  @override
  String get shareLinkCopied => 'Share link copied to clipboard';

  @override
  String get shareCopyJson => 'Copy Collection JSON';

  @override
  String get shareJsonCopied => 'Collection JSON copied to clipboard';

  @override
  String shareLinkLengthLabel(int count) {
    return 'Link length: $count characters';
  }

  @override
  String get shareLinkLongWarning =>
      'This text is long, so some messaging apps may truncate the link.';

  @override
  String get shareGistTokenLabel => 'GitHub Personal Access Token (gist scope)';

  @override
  String get shareGistTokenRequired =>
      'Enter a GitHub Personal Access Token (gist scope).';

  @override
  String get shareGistTokenHint => 'ghp_... (stored locally on this device)';

  @override
  String get shareGistRememberToken => 'Remember token on this device';

  @override
  String get shareGistClearToken => 'Clear saved token';

  @override
  String get shareGistPublicToggle => 'Public Gist (unlisted when off)';

  @override
  String get shareGistPublishButton => 'Create GitHub Gist';

  @override
  String get shareGistOpenManual => 'Open gist.github.com';

  @override
  String get shareGistManualHint =>
      'No token? Copy the collection JSON, paste it into a new Gist on gist.github.com as gaplingo-collection.json, and share the Gist link.';

  @override
  String get shareGistUrlLabel => 'GitHub Gist URL';

  @override
  String get shareImportTitle => 'Import Shared Exercise or Collection';

  @override
  String get shareImportInputHint =>
      'Paste a GapLingo share link, GitHub Gist URL, Gist ID, or JSON';

  @override
  String get shareImportContinue => 'Open';

  @override
  String get shareImportInvalid =>
      'Could not recognize a valid share link, Gist URL, or JSON.';

  @override
  String get shareImportMissingLink =>
      'No shared exercise or collection link provided.';

  @override
  String get sharePreviewExerciseTitle => 'Shared Exercise';

  @override
  String get sharePreviewCollectionTitle => 'Shared Collection';

  @override
  String get sharePreviewLoading => 'Loading shared collection...';

  @override
  String get sharePreviewConfigTitle => 'Included Exercise Settings';

  @override
  String get shareSaveAndPractice => 'Save & Practice';

  @override
  String get shareSaveToLibrary => 'Save to Library';

  @override
  String get shareSaveCollection => 'Save Collection to Library';

  @override
  String shareItemCount(int count) {
    return '$count texts';
  }

  @override
  String get shareRightsConfirmationLabel =>
      'I confirm that I hold the rights to share this text or that it is published under a Creative Commons / open license.';

  @override
  String get navDictionary => 'Dictionary';

  @override
  String get dictionarySaveWord => 'Save to Dictionary';

  @override
  String get dictionarySavedWord => 'Saved';

  @override
  String dictionaryWordSavedSnackbar(String word) {
    return 'Saved \"$word\" to your dictionary';
  }

  @override
  String dictionaryWordRemovedSnackbar(String word) {
    return 'Removed \"$word\" from your dictionary';
  }

  @override
  String get dictionaryUndo => 'Undo';

  @override
  String get dictionaryAddManual => 'Add Manually';

  @override
  String get dictionaryEditNote => 'Edit note';

  @override
  String get dictionaryTitle => 'Dictionary';

  @override
  String get dictionarySearchHint => 'Search words, definitions, or notes...';

  @override
  String get dictionaryEmptyTitle => 'No saved words yet';

  @override
  String get dictionaryEmptyBody =>
      'Tap any word while reading to save its Wiktionary definition offline, or add a word manually.';

  @override
  String get dictionaryFilterEmptyTitle => 'No words match your filter';

  @override
  String get dictionaryFilterEmptyBody =>
      'Try another filter or clear your search query.';

  @override
  String get dictionaryAddWord => 'Add Word';

  @override
  String get dictionaryFilterAll => 'All';

  @override
  String get dictionaryFilterDue => 'Due';

  @override
  String get dictionaryFilterFavorites => 'Favorites';

  @override
  String get dictionaryFilterLearning => 'Learning';

  @override
  String get dictionaryFilterMastered => 'Mastered';

  @override
  String get dictionarySortRecent => 'Recently added';

  @override
  String get dictionarySortDue => 'Due first';

  @override
  String get dictionarySortAlpha => 'Alphabetical';

  @override
  String get dictionaryStatsSaved => 'Saved';

  @override
  String get dictionaryStatsDue => 'Due';

  @override
  String get dictionaryStatsMastered => 'Mastered';

  @override
  String get dictionaryDueBadge => 'Due';

  @override
  String get dictionaryMasteryNew => 'New';

  @override
  String get dictionaryMasteryLearning => 'Learning';

  @override
  String get dictionaryMasteryReviewing => 'Reviewing';

  @override
  String get dictionaryMasteryMastered => 'Mastered';

  @override
  String get dictionaryPersonalNoteLabel => 'Personal note';

  @override
  String get dictionaryExampleLabel => 'Example';

  @override
  String get dictionaryReviewStats => 'Review Progress';

  @override
  String dictionaryAccuracyValue(int percent, int correct, int total) {
    return '$percent% accuracy ($correct/$total)';
  }

  @override
  String dictionaryReviewsCount(int count) {
    return '$count reviews';
  }

  @override
  String get dictionaryNextReviewDueNow => 'Due now';

  @override
  String dictionaryNextReviewInDays(int days) {
    return 'Next in ${days}d';
  }

  @override
  String get dictionaryDeleteTitle => 'Delete word?';

  @override
  String dictionaryDeleteBody(String word) {
    return 'This removes \"$word\" and its review history from your local dictionary.';
  }

  @override
  String get dictionaryEditWord => 'Edit word';

  @override
  String get dictionaryFormAddTitle => 'Add Word';

  @override
  String get dictionaryFormEditTitle => 'Edit Word';

  @override
  String get dictionaryFormWordLabel => 'Word or phrase';

  @override
  String get dictionaryFormWordRequired => 'Please enter a word';

  @override
  String get dictionaryFormDefinitionLabel => 'Definition';

  @override
  String get dictionaryFormDefinitionRequired => 'Please enter a definition';

  @override
  String get dictionaryFormNoteLabel =>
      'Personal note or translation (optional)';

  @override
  String get dictionaryFormPosLabel => 'Part of speech (optional)';

  @override
  String get dictionaryFormIpaLabel => 'Pronunciation / IPA (optional)';

  @override
  String get dictionaryFormExampleLabel => 'Example sentence (optional)';

  @override
  String get dictionaryDuplicateWordError =>
      'Another saved entry already uses this word.';

  @override
  String get dictionaryWordUpdatedSnackbar => 'Word updated';

  @override
  String get dictionaryWordAddedSnackbar => 'Word added to dictionary';

  @override
  String get vocabPracticeButton => 'Practice Words';

  @override
  String get vocabPracticeSetupTitle => 'Practice Vocabulary';

  @override
  String get vocabPracticeModeLabel => 'Practice Mode';

  @override
  String get vocabPracticeModeFlashcards => 'Flashcards';

  @override
  String get vocabPracticeModeMultipleChoice => 'Multiple Choice';

  @override
  String get vocabPracticeModeTypeIn => 'Type-in Recall';

  @override
  String get vocabPracticeNeedMoreWords =>
      'Save at least 2 words in this language for Multiple Choice.';

  @override
  String get vocabPracticeScopeLabel => 'Words to Include';

  @override
  String vocabPracticeScopeDue(int count) {
    return 'Due ($count)';
  }

  @override
  String vocabPracticeScopeAll(int count) {
    return 'All ($count)';
  }

  @override
  String vocabPracticeScopeFavorites(int count) {
    return 'Favorites ($count)';
  }

  @override
  String vocabPracticeScopeLearning(int count) {
    return 'Learning ($count)';
  }

  @override
  String get vocabPracticeDirectionLabel => 'Direction';

  @override
  String get vocabPracticeDirWordToDef => 'Word to definition';

  @override
  String get vocabPracticeDirDefToWord => 'Definition to word';

  @override
  String get vocabPracticeSessionSizeLabel => 'Session Size';

  @override
  String get vocabPracticeSessionAll => 'All';

  @override
  String get vocabPracticeStart => 'Start Practice';

  @override
  String get vocabPracticeShowAnswer => 'Show Answer';

  @override
  String get vocabPracticeTapToReveal => 'Tap card to reveal answer';

  @override
  String get vocabPracticeRatingAgain => 'Again';

  @override
  String get vocabPracticeRatingHard => 'Hard';

  @override
  String get vocabPracticeRatingGood => 'Good';

  @override
  String get vocabPracticeRatingEasy => 'Easy';

  @override
  String get vocabPracticeIntervalNow => 'Now';

  @override
  String vocabPracticeIntervalDays(int days) {
    return '${days}d';
  }

  @override
  String get vocabPracticeTypeAnswerHint => 'Type the word...';

  @override
  String get vocabPracticeRevealAnswer => 'Reveal';

  @override
  String get vocabPracticeCorrectFeedback => 'Correct';

  @override
  String vocabPracticeWrongFeedback(String answer) {
    return 'Answer: $answer';
  }

  @override
  String get vocabPracticeExitTitle => 'Leave practice?';

  @override
  String get vocabPracticeExitBody =>
      'Reviews completed so far have already been saved.';

  @override
  String get vocabPracticeSummaryTitle => 'Session Complete';

  @override
  String get vocabPracticeSummaryAccuracy => 'Accuracy';

  @override
  String get vocabPracticeSummaryReviewed => 'Reviewed';

  @override
  String get vocabPracticeMissedWords => 'Words to Review';

  @override
  String get vocabPracticeAllCorrect =>
      'Every word answered correctly in this session.';

  @override
  String get vocabPracticePracticeMissed => 'Practice Missed Words';

  @override
  String get vocabPracticePracticeAgain => 'Practice Again';

  @override
  String get vocabPracticeBackToDictionary => 'Back to Dictionary';

  @override
  String get vocabPracticeNoWordsForFilter =>
      'No words match this practice selection.';

  @override
  String get vocabPracticeTitle => 'Vocabulary Practice';

  @override
  String get vocabPracticeRequeuedNotice =>
      'Added back to the end of this session';

  @override
  String backupExportSuccessWithWords(int texts, int sessions, int words) {
    return 'Backup exported ($texts texts, $sessions sessions, $words words)';
  }

  @override
  String backupImportSummaryWithWords(
    String date,
    int texts,
    int sessions,
    int words,
  ) {
    return 'Backup from $date: $texts texts, $sessions completed sessions, and $words dictionary words.';
  }

  @override
  String backupImportSuccessWithWords(int texts, int sessions, int words) {
    return 'Restored $texts texts, $sessions sessions, and $words words';
  }

  @override
  String get onboardingOpenTutorial => 'Interactive Tutorial';

  @override
  String get settingsHelpSection => 'Help';

  @override
  String get settingsTutorialTitle => 'Interactive Tutorial';

  @override
  String get settingsTutorialSubtitle =>
      'Revisit the guided walkthrough and practice demos';

  @override
  String get tutorialTitle => 'Interactive Tutorial';

  @override
  String tutorialStepProgress(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get tutorialSkip => 'Skip';

  @override
  String get tutorialBack => 'Back';

  @override
  String get tutorialNext => 'Next';

  @override
  String get tutorialDone => 'Done';

  @override
  String get tutorialBackToSetup => 'Back to Setup';

  @override
  String get tutorialTryItLabel => 'Try it here';

  @override
  String get tutorialResetDemo => 'Reset';

  @override
  String get tutorialIntroTitle => 'Welcome to GapLingo';

  @override
  String get tutorialIntroBody =>
      'GapLingo helps you learn English, French, German, and Czech from real texts using interactive exercises and spaced-repetition vocabulary review.';

  @override
  String get tutorialIntroPointRealTexts =>
      'Read and practice with built-in example stories, open-licensed articles, multi-chapter books, or your own pasted texts.';

  @override
  String get tutorialIntroPointExercises =>
      'Train grammar and comprehension with gap-fill, word order, and sequence exercises matched to your CEFR level (A1 to C2).';

  @override
  String get tutorialIntroPointVocab =>
      'Tap unfamiliar words while reading to look up definitions and save them for later vocabulary practice.';

  @override
  String get tutorialIntroPointOffline =>
      'Works offline and keeps your library, dictionary, and progress privately on your device.';

  @override
  String get tutorialStep1Title => 'Explore the main menu';

  @override
  String get tutorialStep1Body =>
      'Tap any tab below to see what you can do in Library, Discover, Dictionary, Progress, and Settings.';

  @override
  String get tutorialWorkflowLibraryDesc =>
      'Open your saved texts and exercises. Several example texts are already included so you can start right away.';

  @override
  String get tutorialWorkflowDiscoverDesc =>
      'Find and download new articles and multi-chapter books from Wikipedia, Wikisource, Klexikon, Vikidia, and Global Voices, or import from a URL.';

  @override
  String get tutorialWorkflowDictionaryDesc =>
      'Store vocabulary words from your reading and practice them with flashcards, multiple choice, and type-in review.';

  @override
  String get tutorialWorkflowProgressDesc =>
      'Track your exercise accuracy, completed sessions, and learning streaks over time.';

  @override
  String get tutorialWorkflowSettingsDesc =>
      'Change languages, CEFR level, reading theme, exercise mode, JSON backups, or reopen this tutorial anytime.';

  @override
  String get tutorialStep2Title => 'Find and organize texts';

  @override
  String get tutorialStep2Body =>
      'Filter your Library by CEFR level, group multi-chapter books into Collections, or fetch articles from Discover and public URLs.';

  @override
  String get tutorialSampleStarterTitle => 'Starter Story';

  @override
  String get tutorialSampleStarterMeta => 'Built-in offline text';

  @override
  String get tutorialSampleCollectionTitle => 'Classic Fables Collection';

  @override
  String get tutorialSampleCollectionMeta => 'Wikisource book with chapters';

  @override
  String get tutorialSamplePastedTitle => 'Imported News Article';

  @override
  String get tutorialSamplePastedMeta => 'Pasted or fetched from URL';

  @override
  String get tutorialStep3Title => 'Practice with interactive exercises';

  @override
  String get tutorialStep3Body =>
      'Try a short gap-fill demo below. Use Hint when you need a clue, or toggle Original to check the full sentence.';

  @override
  String get tutorialExerciseTryAgain => 'Try another option or tap Hint.';

  @override
  String get tutorialExerciseSolved => 'All gaps solved.';

  @override
  String get tutorialExerciseOriginal => 'Original';

  @override
  String get tutorialStep4Title => 'Review saved vocabulary';

  @override
  String get tutorialStep4Body =>
      'Words you save while reading become review cards. Reveal the meaning and rate how well you knew it to schedule the next review.';

  @override
  String tutorialVocabScheduledFeedback(String interval) {
    return 'Sample next review: $interval';
  }

  @override
  String get tutorialStep5Title => 'Ready to start';

  @override
  String get tutorialStep5Body =>
      'Everything stays on your device by default. You can always customize exercise modes, themes, and backups in Settings.';

  @override
  String get tutorialSummaryProgress =>
      'Track accuracy, completed sessions, and streaks in Progress.';

  @override
  String get tutorialSummaryShare =>
      'Share exercises or collections via link or GitHub Gist.';

  @override
  String get tutorialSummaryBackup =>
      'Export and import full JSON backups anytime in Settings.';

  @override
  String get tutorialSummaryReopen =>
      'Reopen this tutorial anytime under Help in Settings.';

  @override
  String get readerContinueExercise => 'Continue Exercise';

  @override
  String get readerChooseExercise => 'Choose Exercise';

  @override
  String readerInProgressBanner(String type, int done, int total) {
    return 'In progress: $type · $done/$total';
  }

  @override
  String get pickerStartOver => 'Start Over';

  @override
  String get progressInProgress => 'In Progress';

  @override
  String get progressContinueSession => 'Continue';

  @override
  String get progressDiscardSession => 'Discard session';

  @override
  String get progressDiscardSessionTitle => 'Discard unfinished exercise?';

  @override
  String get progressDiscardSessionBody =>
      'Your saved progress for this session will be removed.';

  @override
  String get progressDiscardConfirm => 'Discard';

  @override
  String exerciseInsufficientItemsPart(String exercise) {
    return 'Not enough matching items in this part for $exercise.';
  }

  @override
  String exerciseInsufficientItemsText(String exercise) {
    return 'Not enough matching items in this text for $exercise.';
  }

  @override
  String exerciseNeedsMoreParagraphsPart(String exercise) {
    return 'This part needs at least 2 paragraphs for $exercise.';
  }

  @override
  String exerciseNeedsMoreParagraphsText(String exercise) {
    return 'This text needs at least 2 paragraphs for $exercise.';
  }

  @override
  String exerciseNeedsMoreSentencesPart(String exercise) {
    return 'This part needs at least 2 sentences for $exercise.';
  }

  @override
  String exerciseNeedsMoreSentencesText(String exercise) {
    return 'This text needs at least 2 sentences for $exercise.';
  }

  @override
  String get exerciseInsufficientContinuePartHint =>
      'You can continue reading this part below and practice other parts of the text.';

  @override
  String get exerciseInsufficientContinueTextHint =>
      'You can continue reading the text below or try a different exercise.';
}
