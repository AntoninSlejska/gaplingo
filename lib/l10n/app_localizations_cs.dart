// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Czech (`cs`).
class AppLocalizationsCs extends AppLocalizations {
  AppLocalizationsCs([String locale = 'cs']) : super(locale);

  @override
  String get appTitle => 'GapLingo';

  @override
  String get navLibrary => 'Knihovna';

  @override
  String get navDiscover => 'Objevit';

  @override
  String get navProgress => 'Pokrok';

  @override
  String get navSettings => 'Nastavení';

  @override
  String get onboardingTitle => 'Učte se z opravdových textů';

  @override
  String get onboardingSubtitle =>
      'Proměňte články, příběhy a bajky v interaktivní cvičení – zcela offline.';

  @override
  String get onboardingUiLanguage => 'Jazyk rozhraní aplikace';

  @override
  String get onboardingTargetLanguage => 'Jazyk, který chcete procvičovat';

  @override
  String get onboardingCefrLevel => 'Vaše současná úroveň';

  @override
  String get onboardingExerciseMode => 'Režim cvičení';

  @override
  String get exerciseModeSimple => 'Jednoduchý';

  @override
  String get exerciseModeAdvanced => 'Pokročilý';

  @override
  String get exerciseModeSimpleDesc =>
      '4 základní cvičení: Členy, Předložky, Chybějící slova, Slovosled';

  @override
  String get exerciseModeAdvancedDesc =>
      'Všech 9 cvičení, nastavitelných v Nastavení';

  @override
  String get onboardingGetStarted => 'Začít se učit';

  @override
  String get cefrAll => 'Vše';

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
  String get librarySearchHint => 'Hledat v názvech nebo textu...';

  @override
  String get libraryFavoritesOnly => 'Oblíbené';

  @override
  String get favoriteAddTooltip => 'Přidat do oblíbených';

  @override
  String get favoriteRemoveTooltip => 'Odebrat z oblíbených';

  @override
  String get libraryEmptyTitle => 'Filtru neodpovídají žádné texty';

  @override
  String get libraryEmptyBody =>
      'Zkuste jinou úroveň CEFR, vymažte hledání nebo vložte vlastní text.';

  @override
  String get libraryAddText => 'Vložit text';

  @override
  String libraryWordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count slov',
      few: '$count slova',
      one: '$count slovo',
    );
    return '$_temp0';
  }

  @override
  String libraryReadMinutes(int minutes) {
    return '$minutes min čtení';
  }

  @override
  String libraryBestScore(int percent) {
    return 'Nejlepší $percent %';
  }

  @override
  String get importTitle => 'Vložit vlastní text';

  @override
  String get importTitleField => 'Název';

  @override
  String get importLanguageField => 'Jazyk článku';

  @override
  String get importTitleRequired => 'Zadejte prosím název';

  @override
  String get importBodyField => 'Obsah textu';

  @override
  String importBodyHint(String language) {
    return 'Vložte nebo napište text v jazyce $language (alespoň 40 znaků)...';
  }

  @override
  String get importBodyTooShort => 'Zadejte prosím alespoň 40 znaků';

  @override
  String get importSourceField => 'Zdroj (volitelné)';

  @override
  String get importUrlField => 'URL zdroje (volitelné)';

  @override
  String get importEstimatedLevel => 'Odhadovaná úroveň CEFR';

  @override
  String get importSaveButton => 'Uložit do knihovny';

  @override
  String get importSavedSuccess => 'Text byl uložen do knihovny';

  @override
  String get readerPracticeButton => 'Procvičit tento text';

  @override
  String get readerTypography => 'Styl čtení';

  @override
  String get readerFontSize => 'Velikost textu';

  @override
  String get readerTheme => 'Motiv';

  @override
  String get readerThemeSystem => 'Systém';

  @override
  String get readerThemeLight => 'Světlý';

  @override
  String get readerThemeSepia => 'Sépie';

  @override
  String get readerThemeDark => 'Tmavý';

  @override
  String get readerHighlightLabel => 'Zvýraznění:';

  @override
  String get readerHighlightOff => 'Vypnuto';

  @override
  String get readerHighlightArticles => 'Členy';

  @override
  String get readerHighlightPrepositions => 'Předložky';

  @override
  String get readerHighlightConjunctions => 'Spojky';

  @override
  String get readerHighlightAuxiliaries => 'Pomocná slovesa';

  @override
  String get readerTestHighlighted => 'Otestovat zvýrazněná slova';

  @override
  String readerSourceAttribution(String source, String license) {
    return 'Zdroj: $source ($license)';
  }

  @override
  String get pickerTitle => 'Vybrat cvičení';

  @override
  String get pickerExerciseArticles => 'Doplňování členů';

  @override
  String get pickerExerciseArticlesDesc => 'Doplňte chybějící členy v kontextu';

  @override
  String get pickerExercisePrepositions => 'Doplňování předložek';

  @override
  String get pickerExercisePrepositionsDesc =>
      'Procvičte předložky v reálných větách';

  @override
  String get pickerExerciseConjunctions => 'Spojky a spojovací výrazy';

  @override
  String get pickerExerciseConjunctionsDesc =>
      'Propojte věty správným spojovacím slovem';

  @override
  String get pickerExerciseAuxiliaries => 'Pomocná a modální slovesa';

  @override
  String get pickerExerciseAuxiliariesDesc =>
      'Procvičte časy, trpný rod a modální slovesa';

  @override
  String get pickerExerciseMissingWords => 'Chybějící slova';

  @override
  String get pickerExerciseMissingWordsDesc =>
      'Vraťte klíčovou slovní zásobu zpět do textu';

  @override
  String get pickerExerciseCTest => 'C-test (koncovky slov)';

  @override
  String get pickerExerciseCTestDesc =>
      'Doplňte druhou polovinu slov v kontextu';

  @override
  String get pickerExerciseParagraphOrder => 'Pořadí odstavců';

  @override
  String get pickerExerciseParagraphOrderDesc =>
      'Seřaďte zpřeházené odstavce do správného pořadí';

  @override
  String get pickerExerciseSentenceOrder => 'Pořadí vět';

  @override
  String get pickerExerciseSentenceOrderDesc =>
      'Seřaďte zpřeházené věty do správného pořadí';

  @override
  String get pickerExerciseWordOrder => 'Slovosled';

  @override
  String get pickerExerciseWordOrderDesc =>
      'Sestavte každou větu slovo po slově';

  @override
  String pickerItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count položek',
      few: '$count položky',
      one: '$count položka',
    );
    return '$_temp0';
  }

  @override
  String get pickerNeedsMoreParagraphs => 'Vyžaduje alespoň 2 odstavce';

  @override
  String get pickerNeedsMoreSentences => 'Vyžaduje alespoň 2 věty';

  @override
  String get pickerNotEnoughItems =>
      'V tomto textu není dostatek vhodných položek';

  @override
  String get pickerInputMode => 'Způsob zadávání';

  @override
  String get pickerModeMultipleChoice => 'Snadné (výběr)';

  @override
  String get pickerModeWordBank => 'Střední (nabídka)';

  @override
  String get pickerModeTypeIn => 'Těžké (psaní)';

  @override
  String get pickerDensity => 'Hustota mezer';

  @override
  String get pickerDensityLight => 'Nízká';

  @override
  String get pickerDensityStandard => 'Standardní';

  @override
  String get pickerDensityFull => 'Plná';

  @override
  String get pickerInstantFeedback => 'Okamžitá zpětná vazba';

  @override
  String get pickerCaseSensitive => 'Rozlišovat velikost písmen';

  @override
  String get pickerStartExercise => 'Spustit cvičení';

  @override
  String exerciseProgress(int done, int total) {
    return '$done / $total';
  }

  @override
  String get exerciseShowOriginal => 'Originál';

  @override
  String get exerciseShowTest => 'Cvičení';

  @override
  String get exerciseHint => 'Nápověda';

  @override
  String get exerciseReveal => 'Odhalit';

  @override
  String get exerciseCheck => 'Zkontrolovat';

  @override
  String get exerciseFinish => 'Dokončit';

  @override
  String get exerciseNext => 'Další';

  @override
  String get exercisePrev => 'Předchozí';

  @override
  String get exerciseTypeAnswerHint => 'Napište chybějící slovo...';

  @override
  String get exerciseTypeEndingHint => 'Napište chybějící konec slova...';

  @override
  String get exerciseTapBlankHint => 'Klepnutím na mezeru začněte';

  @override
  String get exerciseWordBankEmpty => 'Všechna slova jsou umístěna!';

  @override
  String get exerciseParagraphInstruction =>
      'Přetáhněte odstavce nebo použijte šipky a seřaďte text správně.';

  @override
  String get exerciseParagraphPerfect =>
      'Všechny odstavce jsou ve správném pořadí!';

  @override
  String exerciseParagraphWrongCount(int wrong, int total) {
    return '$wrong z $total odstavců není na správném místě.';
  }

  @override
  String get exerciseSentenceOrderInstruction =>
      'Přetáhněte věty nebo použijte šipky a seřaďte je správně.';

  @override
  String get exerciseSentenceOrderPerfect =>
      'Všechny věty jsou ve správném pořadí!';

  @override
  String exerciseSentenceOrderWrongCount(int wrong, int total) {
    return '$wrong z $total vět není na správném místě.';
  }

  @override
  String exerciseSentenceProgress(int current, int total) {
    return 'Věta $current z $total';
  }

  @override
  String get exerciseSentenceInstruction =>
      'Klepnutím na slova níže doplňte mezery nebo je přetáhněte:';

  @override
  String get exerciseExitTitle => 'Opustit cvičení?';

  @override
  String get exerciseExitBody =>
      'Dosavadní postup se uloží, abyste mohli pokračovat později.';

  @override
  String get exerciseExitLeave => 'Odejít';

  @override
  String get exerciseExitStay => 'Pokračovat';

  @override
  String get resultsTitle => 'Výsledky cvičení';

  @override
  String get resultsFirstTry => 'Úspěšnost na 1. pokus';

  @override
  String get resultsFinalScore => 'Konečné skóre';

  @override
  String get resultsDuration => 'Čas';

  @override
  String get resultsHintsUsed => 'Použité nápovědy';

  @override
  String get resultsMistakesTitle => 'Přehled chyb';

  @override
  String get resultsNoMistakes =>
      'Bez chyby! V tomto kole jste neudělali žádnou chybu.';

  @override
  String resultsYourAnswer(String answer) {
    return 'Vaše odpověď: $answer';
  }

  @override
  String resultsCorrectAnswer(String answer) {
    return 'Správně: $answer';
  }

  @override
  String get resultsEmptyAnswer => '(prázdné)';

  @override
  String resultsAttemptsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vyřešeno na $count pokusů',
      few: 'Vyřešeno na $count pokusy',
      one: 'Vyřešeno na $count pokus',
    );
    return '$_temp0';
  }

  @override
  String get resultsRetry => 'Opakovat cvičení';

  @override
  String get resultsTryAnother => 'Jiné cvičení';

  @override
  String get resultsBackToLibrary => 'Zpět do knihovny';

  @override
  String resultsContinuePart(int next, int total) {
    return 'Pokračovat na část $next z $total';
  }

  @override
  String resultsReadNextPart(int next) {
    return 'Číst část $next';
  }

  @override
  String partIndicator(int current, int total) {
    return 'Část $current z $total';
  }

  @override
  String discoverPartsSummary(int paragraphs, int parts) {
    return '$paragraphs odstavců · $parts částí';
  }

  @override
  String get discoverTitle => 'Objevit otevřené texty';

  @override
  String discoverSubtitle(String language) {
    return 'Procházejte články s otevřenou licencí v jazyce $language a uložte si je pro offline procvičování.';
  }

  @override
  String discoverSearchHint(String source) {
    return 'Hledat v $source...';
  }

  @override
  String get discoverRefresh => 'Načíst nové články';

  @override
  String get discoverSavedBadge => 'Uloženo';

  @override
  String get discoverOpenInReader => 'Otevřít ve čtečce';

  @override
  String get discoverEmptyTitle => 'Žádné odpovídající články nebyly nalezeny';

  @override
  String get discoverEmptyBody =>
      'Zkuste jiný vyhledávací dotaz nebo obnovte seznam pro náhodné články.';

  @override
  String get discoverErrorBody =>
      'Články se teď nepodařilo načíst. Zkontrolujte připojení k internetu a zkuste to znovu.';

  @override
  String get discoverRetry => 'Zkusit znovu';

  @override
  String get discoverLoadingArticle => 'Načítání článku...';

  @override
  String discoverExcerptLabel(int words) {
    return 'Ukázka ($words slov)';
  }

  @override
  String discoverFullTextLabel(int words) {
    return 'Celý text ($words slov)';
  }

  @override
  String get discoverSaveOffline => 'Uložit offline';

  @override
  String get discoverSaveAndRead => 'Uložit a číst';

  @override
  String get discoverSavedSnackbar => 'Uloženo do offline knihovny';

  @override
  String get discoverPasteCta => 'Vložit text';

  @override
  String get progressTitle => 'Váš pokrok';

  @override
  String get progressTestsCompleted => 'Dokončené testy';

  @override
  String get progressAvgAccuracy => 'Průměrná přesnost';

  @override
  String get progressStreakDays => 'Dní v řadě';

  @override
  String get progressTextsPracticed => 'Procvičené texty';

  @override
  String get progressByExercise => 'Přesnost podle typu cvičení';

  @override
  String get progressByLevel => 'Přesnost podle úrovně CEFR';

  @override
  String get progressRecentSessions => 'Nedávná cvičení';

  @override
  String get progressEmpty =>
      'Dokončete své první cvičení a zobrazí se zde statistiky i historie.';

  @override
  String get settingsTitle => 'Nastavení';

  @override
  String get settingsUiLanguage => 'Jazyk rozhraní';

  @override
  String get settingsTargetLanguage => 'Výchozí jazyk učení';

  @override
  String get settingsCefrLevel => 'Výchozí úroveň CEFR';

  @override
  String get settingsParagraphsPerPart => 'Odstavců na část';

  @override
  String get settingsParagraphsAll => 'Vše (bez dělení)';

  @override
  String get settingsReadingTheme => 'Motiv čtení';

  @override
  String get settingsFontSize => 'Výchozí velikost písma';

  @override
  String get settingsFontSizeDescription =>
      'Platí pro texty ke čtení a cvičení.';

  @override
  String get settingsFontSizePreviewLabel => 'Náhled';

  @override
  String get settingsFontSizePreviewText =>
      'Každodenní čtení krátkých textů pomáhá přirozeně si osvojit novou slovní zásobu v kontextu.';

  @override
  String get settingsLanguagePacks => 'Nainstalované jazykové balíčky';

  @override
  String settingsLanguagePacksSubtitle(int count, String codes) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Načteno $count balíčků ($codes)',
      few: 'Načteny $count balíčky ($codes)',
      one: 'Načten $count balíček ($codes)',
    );
    return '$_temp0';
  }

  @override
  String get settingsAbout => 'O aplikaci a licence open-source';

  @override
  String settingsVersion(String version) {
    return 'GapLingo $version (licence MIT)';
  }

  @override
  String get settingsCurrentVersion => 'Nainstalovaná verze';

  @override
  String get settingsLatestRelease => 'Nejnovější vydání';

  @override
  String get settingsLatestReleaseChecking => 'Kontroluji vydání na GitHubu…';

  @override
  String settingsLatestReleaseUpToDate(String version) {
    return '$version · Aktuální';
  }

  @override
  String settingsLatestReleaseUpdateAvailable(String version) {
    return '$version · K dispozici aktualizace';
  }

  @override
  String get settingsLatestReleaseUnavailable =>
      'Nedostupné offline · Klepnutím otevřete GitHub Releases';

  @override
  String get settingsLatestReleaseRefresh => 'Zkontrolovat nejnovější vydání';

  @override
  String get settingsRepository => 'Zdrojový kód (GitHub)';

  @override
  String get settingsRepositorySubtitle => 'github.com/AntoninSlejska/gaplingo';

  @override
  String get settingsReportIssue => 'Nahlásit problém nebo navrhnout zlepšení';

  @override
  String get settingsReportIssueSubtitle =>
      'Otevřít GitHub Issues pro chyby a nápady';

  @override
  String get settingsPrivacyPolicy => 'Zásady ochrany osobních údajů';

  @override
  String get settingsPrivacyPolicySubtitle =>
      'slejska.eu/gaplingo/privacy.html';

  @override
  String get settingsExerciseSection => 'Cvičení';

  @override
  String get settingsExerciseMode => 'Režim cvičení';

  @override
  String get settingsAvailableExercises => 'Dostupná cvičení';

  @override
  String get settingsAvailableExercisesHint =>
      'Vyberte alespoň jeden typ cvičení';

  @override
  String get cancel => 'Zrušit';

  @override
  String get save => 'Uložit';

  @override
  String get delete => 'Smazat';

  @override
  String get readerTapWordHint =>
      'Klepnutím na slovo zobrazíte jeho definici na Wikislovníku';

  @override
  String get dictionaryLoading => 'Vyhledávám definici…';

  @override
  String dictionaryNotFound(String word) {
    return 'Na Wikislovníku nebyla nalezena definice pro „$word“.';
  }

  @override
  String get dictionaryError => 'Definici z Wikislovníku se nepodařilo načíst.';

  @override
  String get dictionaryRetry => 'Zkusit znovu';

  @override
  String get dictionaryBack => 'Zpět';

  @override
  String get dictionaryOpenWiktionary => 'Otevřít na Wikislovníku';

  @override
  String get dictionaryAttribution => 'Definice z Wikislovníku (CC BY-SA 4.0)';

  @override
  String get sourceOpenLink => 'Otevřít odkaz na zdroj';

  @override
  String get sourceCopyLink => 'Kopírovat odkaz na zdroj';

  @override
  String get sourceLinkCopied => 'Odkaz na zdroj zkopírován do schránky';

  @override
  String get readerEditText => 'Upravit text';

  @override
  String get readerDeleteText => 'Smazat text';

  @override
  String get editTextTitle => 'Upravit text';

  @override
  String get editTextSaveButton => 'Uložit změny';

  @override
  String get editTextSaved => 'Text aktualizován';

  @override
  String get editTextRecalculateLevel => 'Automaticky odhadnout CEFR';

  @override
  String get editTextDuplicateUrl =>
      'Tuto URL už v tomto jazyce používá jiný text.';

  @override
  String get importFromUrlTitle => 'Importovat z URL';

  @override
  String get importFromUrlHint => 'https://example.org/clanek...';

  @override
  String get importFetchButton => 'Načíst';

  @override
  String get importFetching => 'Načítám článek…';

  @override
  String get importFetchSuccess => 'Článek byl načten do formuláře';

  @override
  String get importFetchError => 'Z této URL se nepodařilo načíst článek.';

  @override
  String get importInvalidUrl =>
      'Zadejte platnou adresu http:// nebo https://.';

  @override
  String get importLegalDisclaimer =>
      'Importované texty jsou uloženy lokálně na vašem zařízení pouze pro osobní studium. Podporovány jsou jen veřejně dostupné stránky. Respektujte prosím autorská práva a licence zdrojů.';

  @override
  String get importPrivateUrlBlocked =>
      'Místní a soukromé síťové adresy jsou z bezpečnostních důvodů blokovány.';

  @override
  String get importPaywallOrLoginError =>
      'Zdá se, že tato stránka vyžaduje přihlášení nebo předplatné. GapLingo importuje pouze veřejně dostupné stránky.';

  @override
  String get importCorsBlockedError =>
      'Tento web blokuje přímé požadavky z prohlížeče. Použijte záložkovku nebo text vložte níže.';

  @override
  String get importUnsupportedContentError =>
      'Tato URL nevrátila podporovanou stránku HTML ani prostý text.';

  @override
  String get importResponseTooLargeError =>
      'Tato stránka je pro import příliš velká (limit: 10 MB).';

  @override
  String get importEmptyContentError =>
      'Na stránce nebylo nalezeno dost čitelného textu.';

  @override
  String get importDuplicateUrlError =>
      'Text z této URL už je ve vaší knihovně uložen.';

  @override
  String get importBookmarkletButton => 'Záložkovka';

  @override
  String get importBookmarkletTitle => 'Webová záložkovka';

  @override
  String get importBookmarkletDescription =>
      'Odešle text z aktuální karty prohlížeče přímo do aplikace GapLingo na tomto zařízení přes fragment URL.';

  @override
  String get importBookmarkletSteps =>
      '1. Zkopírujte kód níže.\n2. Vytvořte novou záložku v prohlížeči a vložte kód do pole URL.\n3. Otevřete veřejný článek (volitelně označte text) a klikněte na záložku.';

  @override
  String get importBookmarkletCopy => 'Kopírovat záložkovku';

  @override
  String get importBookmarkletCopied => 'Kód záložkovky zkopírován do schránky';

  @override
  String get importBookmarkletInvalid =>
      'Data importovaná ze záložkovky se nepodařilo přečíst.';

  @override
  String get importPasteClipboardButton => 'Vložit ze schránky';

  @override
  String get importClipboardPastedText => 'Text byl vložen ze schránky';

  @override
  String get importClipboardEmpty =>
      'Schránka je prázdná. Nejprve zkopírujte URL nebo text článku.';

  @override
  String get importClipboardTooShort =>
      'Zkopírujte platnou URL nebo alespoň 40 znaků textu článku.';

  @override
  String get importCorsBlockedMobileError =>
      'Tento web blokuje přímé požadavky z prohlížeče. Zkopírujte text článku a klepněte na Vložit ze schránky, nebo použijte zkratku Sdílet.';

  @override
  String get importIosShortcutButton => 'Zkratka pro iPhone';

  @override
  String get importIosShortcutTitle => 'Zkratka Poslat do GapLingo';

  @override
  String get importIosShortcutDescription =>
      'Importujte články přímo ze Safari přes nabídku Sdílet v iOS bez záložkovky.';

  @override
  String get importIosShortcutInstall => 'Nainstalovat Apple zkratku';

  @override
  String get importIosShortcutSteps =>
      '1. Otevřete Zkratky a vytvořte zkratku s volbou Zobrazit v listu sdílení pro webové stránky Safari a URL.\n2. Přidejte akci Kódovat URL se vstupem zkratky.\n3. Přidejte akci Otevřít URL se šablonou níže a následnou zakódovanou URL.';

  @override
  String get importIosShortcutCopyTemplate => 'Kopírovat šablonu importní URL';

  @override
  String get importIosShortcutTemplateCopied =>
      'Šablona importní URL zkopírována do schránky';

  @override
  String get importAndroidPwaShareButton => 'Sdílet z Chromu';

  @override
  String get importAndroidPwaShareTitle => 'Sdílet z prohlížeče Android';

  @override
  String get importAndroidPwaShareDescription =>
      'Přidejte GapLingo na domovskou obrazovku a posílejte články z Chromu jedním klepnutím.';

  @override
  String get importAndroidPwaShareSteps =>
      '1. Otevřete nabídku Chromu a klepněte na Přidat na plochu nebo Nainstalovat aplikaci.\n2. Otevřete veřejný článek a klepněte na Sdílet -> GapLingo.\n3. Případně zkopírujte text a klepněte výše na Vložit ze schránky.';

  @override
  String get importAndroidNativeShareButton => 'Sdílet z aplikací';

  @override
  String get importAndroidNativeShareTitle =>
      'Importovat z libovolné aplikace Android';

  @override
  String get importAndroidNativeShareDescription =>
      'Posílejte celé články nebo označené odstavce přímo do GapLingo bez záložkovky.';

  @override
  String get importAndroidNativeShareSteps =>
      '1. V prohlížeči klepněte na Sdílet -> GapLingo pro automatický import URL článku.\n2. V libovolné aplikaci označte odstavec a v nabídce výběru textu klepněte na GapLingo.';

  @override
  String get settingsBackupSection => 'Záloha a obnovení';

  @override
  String get settingsExportBackup => 'Exportovat zálohu (.json)';

  @override
  String get settingsExportSubtitle =>
      'Uložit texty, nastavení a historii cvičení';

  @override
  String get settingsImportBackup => 'Importovat zálohu (.json)';

  @override
  String get settingsImportSubtitle =>
      'Obnovit nebo sloučit ze záložního souboru';

  @override
  String backupExportSuccess(int texts, int sessions) {
    return 'Záloha exportována ($texts textů, $sessions cvičení)';
  }

  @override
  String backupExportedToPath(String path) {
    return 'Záloha uložena do $path';
  }

  @override
  String get backupImportTitle => 'Importovat zálohu';

  @override
  String backupImportSummary(String date, int texts, int sessions) {
    return 'Záloha z $date: $texts textů a $sessions dokončených cvičení.';
  }

  @override
  String get backupImportMerge => 'Sloučit';

  @override
  String get backupImportReplace => 'Nahradit vše';

  @override
  String backupImportSuccess(int texts, int sessions) {
    return 'Obnoveno $texts textů a $sessions cvičení';
  }

  @override
  String get backupImportInvalid =>
      'Neplatný nebo nepodporovaný záložní soubor GapLingo.';

  @override
  String get collectionsSectionTitle => 'Sbírky';

  @override
  String get collectionNewButton => 'Nová sbírka';

  @override
  String get collectionCreateTitle => 'Vytvořit sbírku';

  @override
  String get collectionEditTitle => 'Upravit sbírku';

  @override
  String get collectionNameField => 'Název sbírky';

  @override
  String get collectionDescriptionField => 'Popis (volitelné)';

  @override
  String get collectionCreated => 'Sbírka vytvořena';

  @override
  String get collectionUpdated => 'Sbírka aktualizována';

  @override
  String get collectionDeleteTitle => 'Smazat sbírku?';

  @override
  String get collectionDeleteAction => 'Smazat sbírku';

  @override
  String get collectionDeleteBody =>
      'Tím se odstraní sbírka včetně stažených kapitol a historie cvičení.';

  @override
  String collectionChapterCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kapitol',
      few: '$count kapitoly',
      one: '$count kapitola',
    );
    return '$_temp0';
  }

  @override
  String collectionProgressSummary(int downloaded, int total, int practiced) {
    return 'Staženo $downloaded z $total · procvičeno $practiced';
  }

  @override
  String collectionBookDetected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Kniha / sbírka · $count kapitol',
      few: 'Kniha / sbírka · $count kapitoly',
      one: 'Kniha / sbírka · $count kapitola',
    );
    return '$_temp0';
  }

  @override
  String get collectionSaveButton => 'Uložit jako sbírku';

  @override
  String get collectionSavedSnackbar => 'Sbírka uložena';

  @override
  String collectionChaptersTab(int count) {
    return 'Kapitoly ($count)';
  }

  @override
  String get collectionOverviewTab => 'Přehled';

  @override
  String get collectionDownloadAll => 'Stáhnout vše';

  @override
  String collectionDownloadingProgress(int done, int total) {
    return 'Stahuji $done / $total…';
  }

  @override
  String get collectionDownloadChapter => 'Klepnutím stáhnete';

  @override
  String get collectionDownloadError => 'Kapitolu se nepodařilo stáhnout.';

  @override
  String get collectionAddText => 'Přidat text';

  @override
  String get collectionAddExistingText => 'Přidat existující text';

  @override
  String get collectionNoStandaloneTexts =>
      'V knihovně nejsou pro tento jazyk žádné další samostatné texty.';

  @override
  String get collectionEmptyChapters =>
      'Zatím žádné kapitoly. Přidejte existující texty nebo vytvořte novou kapitolu níže.';

  @override
  String get collectionRemoveChapter => 'Odebrat ze sbírky';

  @override
  String collectionBreadcrumb(String title, int current, int total) {
    return '$title · Kapitola $current z $total';
  }

  @override
  String collectionNextChapter(String title) {
    return 'Další kapitola: $title';
  }

  @override
  String get collectionPrevChapter => 'Předchozí kapitola';

  @override
  String importAsCollectionButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importovat jako sbírku ($count kapitol)',
      few: 'Importovat jako sbírku ($count kapitoly)',
      one: 'Importovat jako sbírku ($count kapitola)',
    );
    return '$_temp0';
  }

  @override
  String get deleteTextTitle => 'Smazat text?';

  @override
  String get deleteTextBody =>
      'Tím se ze zařízení odstraní text a jeho uložená historie cvičení.';

  @override
  String get discoverCollectionBadge => 'Sbírka';

  @override
  String discoverCollectionChaptersBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sbírka · $count kapitol',
      few: 'Sbírka · $count kapitoly',
      one: 'Sbírka · $count kapitola',
    );
    return '$_temp0';
  }

  @override
  String get discoverLoadMore => 'Načíst další texty';

  @override
  String get discoverLoadingMore => 'Načítám další…';

  @override
  String get discoverNoMoreTexts => 'Další texty nejsou k dispozici';

  @override
  String get collectionSettingsTitle => 'Nastavení cvičení';

  @override
  String get collectionSettingsButton => 'Nastavení cvičení';

  @override
  String get collectionSettingsSummaryDefault =>
      'Používá se výchozí nastavení aplikace';

  @override
  String get collectionSettingsSaved => 'Nastavení sbírky uloženo';

  @override
  String get collectionSettingsReset => 'Obnovit výchozí';

  @override
  String get collectionSettingsExerciseType => 'Výchozí typ cvičení';

  @override
  String get collectionSettingsAutoType => 'Automaticky (náhodně)';

  @override
  String collectionSettingsUseAppDefault(String value) {
    return 'Výchozí aplikace ($value)';
  }

  @override
  String get textSettingsSaved => 'Nastavení textu uloženo';

  @override
  String textSettingsUseCollectionDefault(String value) {
    return 'Výchozí sbírky ($value)';
  }

  @override
  String get textSettingsCustomBadge => 'Vlastní nastavení';

  @override
  String get collectionStartExercise => 'Spustit cvičení';

  @override
  String get dictionaryPlayPronunciation => 'Přehrát výslovnost';

  @override
  String get dictionaryAudioError => 'Zvuk výslovnosti se nepodařilo přehrát.';

  @override
  String get pwaUpdateAvailableBanner =>
      'K dispozici je nová verze aplikace GapLingo.';

  @override
  String get pwaUpdateNow => 'Aktualizovat';

  @override
  String get pwaUpdateDismiss => 'Skrýt oznámení o aktualizaci';

  @override
  String get settingsWebAppUpdate => 'Aktualizace webové aplikace';

  @override
  String get settingsWebAppUpdateCheckSubtitle =>
      'Zkontrolovat novější nasazenou verzi';

  @override
  String get settingsWebAppUpdateChecking =>
      'Kontroluji aktualizace webové aplikace…';

  @override
  String get settingsWebAppUpdateReady =>
      'Nová verze je připravena · Načtěte znovu';

  @override
  String get settingsWebAppUpdating => 'Aktualizuji GapLingo…';

  @override
  String get settingsWebAppUpToDate =>
      'Používáte nejnovější nasazenou webovou verzi aplikace GapLingo.';

  @override
  String get settingsWebAppUpdateCheckFailed =>
      'Aktualizace webové aplikace se nepodařilo zkontrolovat. Zkontrolujte připojení a zkuste to znovu.';

  @override
  String get shareExerciseTitle => 'Sdílet cvičení';

  @override
  String get shareExerciseSubtitle =>
      'Vygenerujte zkrácený odkaz obsahující tento text a nastavení cvičení.';

  @override
  String get shareCollectionTitle => 'Sdílet sbírku';

  @override
  String get shareCollectionSubtitle =>
      'Zveřejněte tuto sbírku a její nastavení cvičení jako GitHub Gist.';

  @override
  String get shareCopyLink => 'Kopírovat odkaz pro sdílení';

  @override
  String get shareLinkCopied => 'Odkaz pro sdílení zkopírován do schránky';

  @override
  String get shareCopyJson => 'Kopírovat JSON sbírky';

  @override
  String get shareJsonCopied => 'JSON sbírky zkopírován do schránky';

  @override
  String shareLinkLengthLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Délka odkazu: $count znaků',
      few: 'Délka odkazu: $count znaky',
      one: 'Délka odkazu: $count znak',
    );
    return '$_temp0';
  }

  @override
  String get shareLinkLongWarning =>
      'Tento text je dlouhý, takže některé chatovací aplikace mohou odkaz zkrátit.';

  @override
  String get shareGistTokenLabel =>
      'GitHub Personal Access Token (oprávnění gist)';

  @override
  String get shareGistTokenRequired =>
      'Zadejte GitHub Personal Access Token (oprávnění gist).';

  @override
  String get shareGistTokenHint =>
      'ghp_... (uloženo lokálně na tomto zařízení)';

  @override
  String get shareGistRememberToken => 'Zapamatovat token na tomto zařízení';

  @override
  String get shareGistClearToken => 'Vymazat uložený token';

  @override
  String get shareGistPublicToggle => 'Veřejný Gist (jinak neveřejný)';

  @override
  String get shareGistPublishButton => 'Vytvořit GitHub Gist';

  @override
  String get shareGistOpenManual => 'Otevřít gist.github.com';

  @override
  String get shareGistManualHint =>
      'Nemáte token? Zkopírujte JSON sbírky, vložte jej do nového Gistu na gist.github.com jako gaplingo-collection.json a sdílejte odkaz na Gist.';

  @override
  String get shareGistUrlLabel => 'URL GitHub Gistu';

  @override
  String get shareImportTitle => 'Importovat sdílené cvičení nebo sbírku';

  @override
  String get shareImportInputHint =>
      'Vložte odkaz GapLingo, URL GitHub Gistu, ID Gistu nebo JSON';

  @override
  String get shareImportContinue => 'Otevřít';

  @override
  String get shareImportInvalid =>
      'Nepodařilo se rozpoznat platný odkaz, URL Gistu ani JSON.';

  @override
  String get shareImportMissingLink =>
      'Nebyl zadán žádný odkaz na sdílené cvičení nebo sbírku.';

  @override
  String get sharePreviewExerciseTitle => 'Sdílené cvičení';

  @override
  String get sharePreviewCollectionTitle => 'Sdílená sbírka';

  @override
  String get sharePreviewLoading => 'Načítám sdílenou sbírku...';

  @override
  String get sharePreviewConfigTitle => 'Zahrnuté nastavení cvičení';

  @override
  String get shareSaveAndPractice => 'Uložit a procvičit';

  @override
  String get shareSaveToLibrary => 'Uložit do knihovny';

  @override
  String get shareSaveCollection => 'Uložit sbírku do knihovny';

  @override
  String shareItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count textů',
      few: '$count texty',
      one: '$count text',
    );
    return '$_temp0';
  }

  @override
  String get shareRightsConfirmationLabel =>
      'Potvrzuji, že mám práva ke sdílení tohoto textu nebo že byl zveřejněn pod licencí Creative Commons či jinou otevřenou licencí.';

  @override
  String get navDictionary => 'Slovník';

  @override
  String get dictionarySaveWord => 'Uložit do slovníku';

  @override
  String get dictionarySavedWord => 'Uloženo';

  @override
  String dictionaryWordSavedSnackbar(String word) {
    return 'Slovo „$word“ bylo uloženo do slovníku';
  }

  @override
  String dictionaryWordRemovedSnackbar(String word) {
    return 'Slovo „$word“ bylo odebráno ze slovníku';
  }

  @override
  String get dictionaryUndo => 'Zpět';

  @override
  String get dictionaryAddManual => 'Přidat ručně';

  @override
  String get dictionaryEditNote => 'Upravit poznámku';

  @override
  String get dictionaryTitle => 'Slovník';

  @override
  String get dictionarySearchHint => 'Hledat slova, definice nebo poznámky...';

  @override
  String get dictionaryEmptyTitle => 'Zatím žádná uložená slova';

  @override
  String get dictionaryEmptyBody =>
      'Klepnutím na libovolné slovo při čtení uložíte jeho definici z Wikislovníku offline, nebo přidejte slovo ručně.';

  @override
  String get dictionaryFilterEmptyTitle => 'Filtru neodpovídají žádná slova';

  @override
  String get dictionaryFilterEmptyBody =>
      'Zkuste jiný filtr nebo vymažte vyhledávání.';

  @override
  String get dictionaryAddWord => 'Přidat slovo';

  @override
  String get dictionaryFilterAll => 'Vše';

  @override
  String get dictionaryFilterDue => 'K opakování';

  @override
  String get dictionaryFilterFavorites => 'Oblíbené';

  @override
  String get dictionaryFilterLearning => 'Učím se';

  @override
  String get dictionaryFilterMastered => 'Zvládnuto';

  @override
  String get dictionarySortRecent => 'Naposledy přidané';

  @override
  String get dictionarySortDue => 'Nejprve k opakování';

  @override
  String get dictionarySortAlpha => 'Abecedně';

  @override
  String get dictionaryStatsSaved => 'Uloženo';

  @override
  String get dictionaryStatsDue => 'K opakování';

  @override
  String get dictionaryStatsMastered => 'Zvládnuto';

  @override
  String get dictionaryDueBadge => 'Opakovat';

  @override
  String get dictionaryMasteryNew => 'Nové';

  @override
  String get dictionaryMasteryLearning => 'Učím se';

  @override
  String get dictionaryMasteryReviewing => 'Opakování';

  @override
  String get dictionaryMasteryMastered => 'Zvládnuto';

  @override
  String get dictionaryPersonalNoteLabel => 'Osobní poznámka';

  @override
  String get dictionaryExampleLabel => 'Příklad';

  @override
  String get dictionaryReviewStats => 'Pokrok v opakování';

  @override
  String dictionaryAccuracyValue(int percent, int correct, int total) {
    return '$percent % přesnost ($correct/$total)';
  }

  @override
  String dictionaryReviewsCount(int count) {
    return '$count opakování';
  }

  @override
  String get dictionaryNextReviewDueNow => 'K opakování nyní';

  @override
  String dictionaryNextReviewInDays(int days) {
    return 'Další za $days d';
  }

  @override
  String get dictionaryDeleteTitle => 'Smazat slovo?';

  @override
  String dictionaryDeleteBody(String word) {
    return 'Tím se z místního slovníku odstraní slovo „$word“ a historie jeho opakování.';
  }

  @override
  String get dictionaryEditWord => 'Upravit slovo';

  @override
  String get dictionaryFormAddTitle => 'Přidat slovo';

  @override
  String get dictionaryFormEditTitle => 'Upravit slovo';

  @override
  String get dictionaryFormWordLabel => 'Slovo nebo fráze';

  @override
  String get dictionaryFormWordRequired => 'Zadejte prosím slovo';

  @override
  String get dictionaryFormDefinitionLabel => 'Definice';

  @override
  String get dictionaryFormDefinitionRequired => 'Zadejte prosím definici';

  @override
  String get dictionaryFormNoteLabel =>
      'Osobní poznámka nebo překlad (volitelné)';

  @override
  String get dictionaryFormPosLabel => 'Slovní druh (volitelné)';

  @override
  String get dictionaryFormIpaLabel => 'Výslovnost / IPA (volitelné)';

  @override
  String get dictionaryFormExampleLabel => 'Příkladová věta (volitelné)';

  @override
  String get dictionaryDuplicateWordError =>
      'Toto slovo už ve slovníku existuje.';

  @override
  String get dictionaryWordUpdatedSnackbar => 'Slovo aktualizováno';

  @override
  String get dictionaryWordAddedSnackbar => 'Slovo přidáno do slovníku';

  @override
  String get vocabPracticeButton => 'Procvičit slovíčka';

  @override
  String get vocabPracticeSetupTitle => 'Procvičování slovní zásoby';

  @override
  String get vocabPracticeModeLabel => 'Režim procvičování';

  @override
  String get vocabPracticeModeFlashcards => 'Kartičky';

  @override
  String get vocabPracticeModeMultipleChoice => 'Výběr z možností';

  @override
  String get vocabPracticeModeTypeIn => 'Psaní zpaměti';

  @override
  String get vocabPracticeNeedMoreWords =>
      'Pro režim výběru uložte v tomto jazyce alespoň 2 slova.';

  @override
  String get vocabPracticeScopeLabel => 'Slova k zařazení';

  @override
  String vocabPracticeScopeDue(int count) {
    return 'K opakování ($count)';
  }

  @override
  String vocabPracticeScopeAll(int count) {
    return 'Vše ($count)';
  }

  @override
  String vocabPracticeScopeFavorites(int count) {
    return 'Oblíbené ($count)';
  }

  @override
  String vocabPracticeScopeLearning(int count) {
    return 'Učím se ($count)';
  }

  @override
  String get vocabPracticeDirectionLabel => 'Směr';

  @override
  String get vocabPracticeDirWordToDef => 'Slovo -> definice';

  @override
  String get vocabPracticeDirDefToWord => 'Definice -> slovo';

  @override
  String get vocabPracticeSessionSizeLabel => 'Velikost lekce';

  @override
  String get vocabPracticeSessionAll => 'Vše';

  @override
  String get vocabPracticeStart => 'Spustit procvičování';

  @override
  String get vocabPracticeShowAnswer => 'Zobrazit odpověď';

  @override
  String get vocabPracticeTapToReveal => 'Klepnutím na kartu zobrazíte odpověď';

  @override
  String get vocabPracticeRatingAgain => 'Znovu';

  @override
  String get vocabPracticeRatingHard => 'Těžké';

  @override
  String get vocabPracticeRatingGood => 'Dobré';

  @override
  String get vocabPracticeRatingEasy => 'Snadné';

  @override
  String get vocabPracticeIntervalNow => 'Nyní';

  @override
  String vocabPracticeIntervalDays(int days) {
    return '$days d';
  }

  @override
  String get vocabPracticeTypeAnswerHint => 'Napište slovo...';

  @override
  String get vocabPracticeRevealAnswer => 'Odhalit';

  @override
  String get vocabPracticeCorrectFeedback => 'Správně';

  @override
  String vocabPracticeWrongFeedback(String answer) {
    return 'Odpověď: $answer';
  }

  @override
  String get vocabPracticeExitTitle => 'Ukončit procvičování?';

  @override
  String get vocabPracticeExitBody =>
      'Dosud dokončená opakování už byla uložena.';

  @override
  String get vocabPracticeSummaryTitle => 'Lekce dokončena';

  @override
  String get vocabPracticeSummaryAccuracy => 'Přesnost';

  @override
  String get vocabPracticeSummaryReviewed => 'Procvičeno';

  @override
  String get vocabPracticeMissedWords => 'Slova k zopakování';

  @override
  String get vocabPracticeAllCorrect =>
      'Všechna slova v této lekci byla odpovězena správně.';

  @override
  String get vocabPracticePracticeMissed => 'Procvičit chybná slova';

  @override
  String get vocabPracticePracticeAgain => 'Procvičit znovu';

  @override
  String get vocabPracticeBackToDictionary => 'Zpět do slovníku';

  @override
  String get vocabPracticeNoWordsForFilter =>
      'Tomuto výběru neodpovídají žádná slova.';

  @override
  String get vocabPracticeTitle => 'Procvičování slovní zásoby';

  @override
  String get vocabPracticeRequeuedNotice => 'Přidáno zpět na konec této lekce';

  @override
  String backupExportSuccessWithWords(int texts, int sessions, int words) {
    return 'Záloha exportována ($texts textů, $sessions cvičení, $words slov)';
  }

  @override
  String backupImportSummaryWithWords(
    String date,
    int texts,
    int sessions,
    int words,
  ) {
    return 'Záloha z $date: $texts textů, $sessions dokončených cvičení a $words slov ve slovníku.';
  }

  @override
  String backupImportSuccessWithWords(int texts, int sessions, int words) {
    return 'Obnoveno $texts textů, $sessions cvičení a $words slov';
  }

  @override
  String get onboardingOpenTutorial => 'Interaktivní průvodce';

  @override
  String get settingsHelpSection => 'Nápověda';

  @override
  String get settingsTutorialTitle => 'Interaktivní průvodce';

  @override
  String get settingsTutorialSubtitle =>
      'Znovu projít průvodce a ukázková cvičení';

  @override
  String get tutorialTitle => 'Interaktivní průvodce';

  @override
  String tutorialStepProgress(int current, int total) {
    return 'Krok $current z $total';
  }

  @override
  String get tutorialSkip => 'Přeskočit';

  @override
  String get tutorialBack => 'Zpět';

  @override
  String get tutorialNext => 'Další';

  @override
  String get tutorialDone => 'Hotovo';

  @override
  String get tutorialBackToSetup => 'Zpět k nastavení';

  @override
  String get tutorialTryItLabel => 'Vyzkoušejte si to';

  @override
  String get tutorialResetDemo => 'Obnovit';

  @override
  String get tutorialIntroTitle => 'Vítejte v GapLingo';

  @override
  String get tutorialIntroBody =>
      'GapLingo vám pomáhá učit se angličtinu, francouzštinu, němčinu a češtinu ze skutečných textů pomocí interaktivních cvičení a opakování slovní zásoby.';

  @override
  String get tutorialIntroPointRealTexts =>
      'Čtěte a procvičujte na vestavěných příbězích, článcích s otevřenou licencí, knihách rozdělených do kapitol i vlastních textech.';

  @override
  String get tutorialIntroPointExercises =>
      'Trénujte gramatiku a porozumění pomocí doplňovaček, slovosledu a řazení podle vaší úrovně CEFR (A1 až C2).';

  @override
  String get tutorialIntroPointVocab =>
      'Klepnutím na neznámá slova při čtení zobrazíte definici a uložíte je k pozdějšímu procvičování.';

  @override
  String get tutorialIntroPointOffline =>
      'Funguje offline a uchovává vaši knihovnu, slovník i pokrok v soukromí na vašem zařízení.';

  @override
  String get tutorialStep1Title => 'Prozkoumejte hlavní menu';

  @override
  String get tutorialStep1Body =>
      'Klepněte na libovolnou záložku níže a podívejte se, co nabízí Knihovna, Objevit, Slovník, Pokrok a Nastavení.';

  @override
  String get tutorialWorkflowLibraryDesc =>
      'Otevírejte uložené texty a cvičení. Několik ukázkových textů je připraveno rovnou ke startu.';

  @override
  String get tutorialWorkflowDiscoverDesc =>
      'Vyhledávejte a stahujte nové články a knihy z Wikipedie, Wikizdrojů, Klexikonu, Vikidie a Global Voices nebo importujte z URL.';

  @override
  String get tutorialWorkflowDictionaryDesc =>
      'Ukládejte si slovíčka z četby a procvičujte je pomocí kartiček, výběru z možností a psaní.';

  @override
  String get tutorialWorkflowProgressDesc =>
      'Sledujte svou přesnost ve cvičeních, dokončené lekce i sérii dnů v čase.';

  @override
  String get tutorialWorkflowSettingsDesc =>
      'Kdykoli změňte jazyky, úroveň CEFR, motiv čtení, režim cvičení, zálohy JSON nebo znovu otevřete průvodce.';

  @override
  String get tutorialStep2Title => 'Hledejte a organizujte texty';

  @override
  String get tutorialStep2Body =>
      'Filtrujte knihovnu podle úrovně CEFR, seskupujte knihy do sbírek nebo přidávejte články z Objevit a veřejných URL.';

  @override
  String get tutorialSampleStarterTitle => 'Ukázkový příběh';

  @override
  String get tutorialSampleStarterMeta => 'Vestavěný offline text';

  @override
  String get tutorialSampleCollectionTitle => 'Sbírka klasických bajek';

  @override
  String get tutorialSampleCollectionMeta => 'Kniha z Wikizdrojů s kapitolami';

  @override
  String get tutorialSamplePastedTitle => 'Importovaný článek';

  @override
  String get tutorialSamplePastedMeta => 'Vložený nebo načtený z URL';

  @override
  String get tutorialStep3Title => 'Procvičujte s interaktivními cvičeními';

  @override
  String get tutorialStep3Body =>
      'Vyzkoušejte si krátkou doplňovačku níže. Použijte Nápovědu, pokud potřebujete poradit, nebo přepněte na Originál pro zobrazení celé věty.';

  @override
  String get tutorialExerciseTryAgain =>
      'Zkuste jinou možnost nebo klepněte na Nápovědu.';

  @override
  String get tutorialExerciseSolved => 'Všechny mezery vyřešeny.';

  @override
  String get tutorialExerciseOriginal => 'Originál';

  @override
  String get tutorialStep4Title => 'Opakujte uložená slovíčka';

  @override
  String get tutorialStep4Body =>
      'Ze slov uložených při čtení vznikají opakovací karty. Odhalte význam a ohodnoťte, jak dobře jste slovo znali, aby se naplánovalo další opakování.';

  @override
  String tutorialVocabScheduledFeedback(String interval) {
    return 'Ukázkové další opakování: $interval';
  }

  @override
  String get tutorialStep5Title => 'Připraveni začít';

  @override
  String get tutorialStep5Body =>
      'Vše zůstává ve výchozím nastavení ve vašem zařízení. Režimy cvičení, motivy a zálohy můžete kdykoli upravit v Nastavení.';

  @override
  String get tutorialSummaryProgress =>
      'Sledujte přesnost, dokončené lekce a série v sekci Pokrok.';

  @override
  String get tutorialSummaryShare =>
      'Sdílejte cvičení nebo sbírky pomocí odkazu nebo GitHub Gistu.';

  @override
  String get tutorialSummaryBackup =>
      'Exportujte a importujte úplné zálohy JSON kdykoli v Nastavení.';

  @override
  String get tutorialSummaryReopen =>
      'Tohoto průvodce můžete kdykoli znovu otevřít v Nastavení v sekci Nápověda.';

  @override
  String get readerContinueExercise => 'Pokračovat ve cvičení';

  @override
  String get readerChooseExercise => 'Vybrat cvičení';

  @override
  String readerInProgressBanner(String type, int done, int total) {
    return 'Rozpracováno: $type · $done/$total';
  }

  @override
  String get pickerStartOver => 'Začít znovu';

  @override
  String get progressInProgress => 'Rozpracováno';

  @override
  String get progressContinueSession => 'Pokračovat';

  @override
  String get progressDiscardSession => 'Zahodit relaci';

  @override
  String get progressDiscardSessionTitle => 'Zahodit nedokončené cvičení?';

  @override
  String get progressDiscardSessionBody =>
      'Uložený postup pro tuto relaci bude odstraněn.';

  @override
  String get progressDiscardConfirm => 'Zahodit';

  @override
  String exerciseInsufficientItemsPart(String exercise) {
    return 'V této části není dostatek vhodných položek pro cvičení $exercise.';
  }

  @override
  String exerciseInsufficientItemsText(String exercise) {
    return 'V tomto textu není dostatek vhodných položek pro cvičení $exercise.';
  }

  @override
  String exerciseNeedsMoreParagraphsPart(String exercise) {
    return 'Tato část potřebuje alespoň 2 odstavce pro cvičení $exercise.';
  }

  @override
  String exerciseNeedsMoreParagraphsText(String exercise) {
    return 'Tento text potřebuje alespoň 2 odstavce pro cvičení $exercise.';
  }

  @override
  String exerciseNeedsMoreSentencesPart(String exercise) {
    return 'Tato část potřebuje alespoň 2 věty pro cvičení $exercise.';
  }

  @override
  String exerciseNeedsMoreSentencesText(String exercise) {
    return 'Tento text potřebuje alespoň 2 věty pro cvičení $exercise.';
  }

  @override
  String get exerciseInsufficientContinuePartHint =>
      'Tuto část si můžete přečíst níže a procvičit ostatní části textu.';

  @override
  String get exerciseInsufficientContinueTextHint =>
      'Text si můžete přečíst níže nebo vyzkoušet jiné cvičení.';
}
