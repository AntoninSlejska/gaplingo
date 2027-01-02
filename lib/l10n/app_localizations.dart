import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_cs.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('cs'),
    Locale('de'),
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'GapLingo'**
  String get appTitle;

  /// No description provided for @navLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get navLibrary;

  /// No description provided for @navDiscover.
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get navDiscover;

  /// No description provided for @navProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get navProgress;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @onboardingTitle.
  ///
  /// In en, this message translates to:
  /// **'Learn from real texts'**
  String get onboardingTitle;

  /// No description provided for @onboardingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Turn articles, stories, and fables into interactive exercises—completely offline.'**
  String get onboardingSubtitle;

  /// No description provided for @onboardingUiLanguage.
  ///
  /// In en, this message translates to:
  /// **'App interface language'**
  String get onboardingUiLanguage;

  /// No description provided for @onboardingTargetLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language you want to practice'**
  String get onboardingTargetLanguage;

  /// No description provided for @onboardingCefrLevel.
  ///
  /// In en, this message translates to:
  /// **'Your current level'**
  String get onboardingCefrLevel;

  /// No description provided for @onboardingExerciseMode.
  ///
  /// In en, this message translates to:
  /// **'Exercise mode'**
  String get onboardingExerciseMode;

  /// No description provided for @exerciseModeSimple.
  ///
  /// In en, this message translates to:
  /// **'Simple'**
  String get exerciseModeSimple;

  /// No description provided for @exerciseModeAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get exerciseModeAdvanced;

  /// No description provided for @exerciseModeSimpleDesc.
  ///
  /// In en, this message translates to:
  /// **'4 core exercises: Articles, Prepositions, Missing Words, Word Order'**
  String get exerciseModeSimpleDesc;

  /// No description provided for @exerciseModeAdvancedDesc.
  ///
  /// In en, this message translates to:
  /// **'All 9 exercises, customizable in Settings'**
  String get exerciseModeAdvancedDesc;

  /// No description provided for @onboardingGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Start Learning'**
  String get onboardingGetStarted;

  /// No description provided for @cefrAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get cefrAll;

  /// No description provided for @cefrA1.
  ///
  /// In en, this message translates to:
  /// **'A1'**
  String get cefrA1;

  /// No description provided for @cefrA2.
  ///
  /// In en, this message translates to:
  /// **'A2'**
  String get cefrA2;

  /// No description provided for @cefrB1.
  ///
  /// In en, this message translates to:
  /// **'B1'**
  String get cefrB1;

  /// No description provided for @cefrB2.
  ///
  /// In en, this message translates to:
  /// **'B2'**
  String get cefrB2;

  /// No description provided for @cefrC1.
  ///
  /// In en, this message translates to:
  /// **'C1'**
  String get cefrC1;

  /// No description provided for @cefrC2.
  ///
  /// In en, this message translates to:
  /// **'C2'**
  String get cefrC2;

  /// No description provided for @librarySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search titles or text...'**
  String get librarySearchHint;

  /// No description provided for @libraryFavoritesOnly.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get libraryFavoritesOnly;

  /// No description provided for @favoriteAddTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add to Favorites'**
  String get favoriteAddTooltip;

  /// No description provided for @favoriteRemoveTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove from Favorites'**
  String get favoriteRemoveTooltip;

  /// No description provided for @libraryEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No texts match your filter'**
  String get libraryEmptyTitle;

  /// No description provided for @libraryEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Try another CEFR level, clear your search, or paste your own text.'**
  String get libraryEmptyBody;

  /// No description provided for @libraryAddText.
  ///
  /// In en, this message translates to:
  /// **'Paste Text'**
  String get libraryAddText;

  /// No description provided for @libraryWordCount.
  ///
  /// In en, this message translates to:
  /// **'{count} words'**
  String libraryWordCount(int count);

  /// No description provided for @libraryReadMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min read'**
  String libraryReadMinutes(int minutes);

  /// No description provided for @libraryBestScore.
  ///
  /// In en, this message translates to:
  /// **'Best {percent}%'**
  String libraryBestScore(int percent);

  /// No description provided for @importTitle.
  ///
  /// In en, this message translates to:
  /// **'Paste Your Own Text'**
  String get importTitle;

  /// No description provided for @importTitleField.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get importTitleField;

  /// No description provided for @importLanguageField.
  ///
  /// In en, this message translates to:
  /// **'Article language'**
  String get importLanguageField;

  /// No description provided for @importTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a title'**
  String get importTitleRequired;

  /// No description provided for @importBodyField.
  ///
  /// In en, this message translates to:
  /// **'Text content'**
  String get importBodyField;

  /// No description provided for @importBodyHint.
  ///
  /// In en, this message translates to:
  /// **'Paste or write a text in {language} (at least 40 characters)...'**
  String importBodyHint(String language);

  /// No description provided for @importBodyTooShort.
  ///
  /// In en, this message translates to:
  /// **'Please enter at least 40 characters'**
  String get importBodyTooShort;

  /// No description provided for @importSourceField.
  ///
  /// In en, this message translates to:
  /// **'Source (optional)'**
  String get importSourceField;

  /// No description provided for @importUrlField.
  ///
  /// In en, this message translates to:
  /// **'Source URL (optional)'**
  String get importUrlField;

  /// No description provided for @importEstimatedLevel.
  ///
  /// In en, this message translates to:
  /// **'Estimated CEFR level'**
  String get importEstimatedLevel;

  /// No description provided for @importSaveButton.
  ///
  /// In en, this message translates to:
  /// **'Save to Library'**
  String get importSaveButton;

  /// No description provided for @importSavedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Text saved to library'**
  String get importSavedSuccess;

  /// No description provided for @readerPracticeButton.
  ///
  /// In en, this message translates to:
  /// **'Practice This Text'**
  String get readerPracticeButton;

  /// No description provided for @readerTypography.
  ///
  /// In en, this message translates to:
  /// **'Reading Style'**
  String get readerTypography;

  /// No description provided for @readerFontSize.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get readerFontSize;

  /// No description provided for @readerTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get readerTheme;

  /// No description provided for @readerThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get readerThemeSystem;

  /// No description provided for @readerThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get readerThemeLight;

  /// No description provided for @readerThemeSepia.
  ///
  /// In en, this message translates to:
  /// **'Sepia'**
  String get readerThemeSepia;

  /// No description provided for @readerThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get readerThemeDark;

  /// No description provided for @readerHighlightLabel.
  ///
  /// In en, this message translates to:
  /// **'Study Highlight:'**
  String get readerHighlightLabel;

  /// No description provided for @readerHighlightOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get readerHighlightOff;

  /// No description provided for @readerHighlightArticles.
  ///
  /// In en, this message translates to:
  /// **'Articles'**
  String get readerHighlightArticles;

  /// No description provided for @readerHighlightPrepositions.
  ///
  /// In en, this message translates to:
  /// **'Prepositions'**
  String get readerHighlightPrepositions;

  /// No description provided for @readerHighlightConjunctions.
  ///
  /// In en, this message translates to:
  /// **'Conjunctions'**
  String get readerHighlightConjunctions;

  /// No description provided for @readerHighlightAuxiliaries.
  ///
  /// In en, this message translates to:
  /// **'Auxiliaries'**
  String get readerHighlightAuxiliaries;

  /// No description provided for @readerTestHighlighted.
  ///
  /// In en, this message translates to:
  /// **'Test Highlighted Words'**
  String get readerTestHighlighted;

  /// No description provided for @readerSourceAttribution.
  ///
  /// In en, this message translates to:
  /// **'Source: {source} ({license})'**
  String readerSourceAttribution(String source, String license);

  /// No description provided for @pickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose Exercise'**
  String get pickerTitle;

  /// No description provided for @pickerExerciseArticles.
  ///
  /// In en, this message translates to:
  /// **'Article Gap Fill'**
  String get pickerExerciseArticles;

  /// No description provided for @pickerExerciseArticlesDesc.
  ///
  /// In en, this message translates to:
  /// **'Fill in missing articles in context'**
  String get pickerExerciseArticlesDesc;

  /// No description provided for @pickerExercisePrepositions.
  ///
  /// In en, this message translates to:
  /// **'Preposition Gap Fill'**
  String get pickerExercisePrepositions;

  /// No description provided for @pickerExercisePrepositionsDesc.
  ///
  /// In en, this message translates to:
  /// **'Practice prepositions in real sentences'**
  String get pickerExercisePrepositionsDesc;

  /// No description provided for @pickerExerciseConjunctions.
  ///
  /// In en, this message translates to:
  /// **'Conjunctions & Connectors'**
  String get pickerExerciseConjunctions;

  /// No description provided for @pickerExerciseConjunctionsDesc.
  ///
  /// In en, this message translates to:
  /// **'Connect clauses with the right linking word'**
  String get pickerExerciseConjunctionsDesc;

  /// No description provided for @pickerExerciseAuxiliaries.
  ///
  /// In en, this message translates to:
  /// **'Auxiliary & Modal Verbs'**
  String get pickerExerciseAuxiliaries;

  /// No description provided for @pickerExerciseAuxiliariesDesc.
  ///
  /// In en, this message translates to:
  /// **'Practice tense, passive, and modal verbs'**
  String get pickerExerciseAuxiliariesDesc;

  /// No description provided for @pickerExerciseMissingWords.
  ///
  /// In en, this message translates to:
  /// **'Missing Words'**
  String get pickerExerciseMissingWords;

  /// No description provided for @pickerExerciseMissingWordsDesc.
  ///
  /// In en, this message translates to:
  /// **'Place key vocabulary back into the text'**
  String get pickerExerciseMissingWordsDesc;

  /// No description provided for @pickerExerciseCTest.
  ///
  /// In en, this message translates to:
  /// **'C-Test (Word Endings)'**
  String get pickerExerciseCTest;

  /// No description provided for @pickerExerciseCTestDesc.
  ///
  /// In en, this message translates to:
  /// **'Complete the second half of words in context'**
  String get pickerExerciseCTestDesc;

  /// No description provided for @pickerExerciseParagraphOrder.
  ///
  /// In en, this message translates to:
  /// **'Paragraph Sequence'**
  String get pickerExerciseParagraphOrder;

  /// No description provided for @pickerExerciseParagraphOrderDesc.
  ///
  /// In en, this message translates to:
  /// **'Arrange shuffled paragraphs in order'**
  String get pickerExerciseParagraphOrderDesc;

  /// No description provided for @pickerExerciseSentenceOrder.
  ///
  /// In en, this message translates to:
  /// **'Sentence Sequence'**
  String get pickerExerciseSentenceOrder;

  /// No description provided for @pickerExerciseSentenceOrderDesc.
  ///
  /// In en, this message translates to:
  /// **'Arrange shuffled sentences in order'**
  String get pickerExerciseSentenceOrderDesc;

  /// No description provided for @pickerExerciseWordOrder.
  ///
  /// In en, this message translates to:
  /// **'Word Order'**
  String get pickerExerciseWordOrder;

  /// No description provided for @pickerExerciseWordOrderDesc.
  ///
  /// In en, this message translates to:
  /// **'Rebuild each sentence word by word'**
  String get pickerExerciseWordOrderDesc;

  /// No description provided for @pickerItemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} items'**
  String pickerItemsCount(int count);

  /// No description provided for @pickerNeedsMoreParagraphs.
  ///
  /// In en, this message translates to:
  /// **'Needs at least 2 paragraphs'**
  String get pickerNeedsMoreParagraphs;

  /// No description provided for @pickerNeedsMoreSentences.
  ///
  /// In en, this message translates to:
  /// **'Needs at least 2 sentences'**
  String get pickerNeedsMoreSentences;

  /// No description provided for @pickerNotEnoughItems.
  ///
  /// In en, this message translates to:
  /// **'Not enough matching items in this text'**
  String get pickerNotEnoughItems;

  /// No description provided for @pickerInputMode.
  ///
  /// In en, this message translates to:
  /// **'Input Mode'**
  String get pickerInputMode;

  /// No description provided for @pickerModeMultipleChoice.
  ///
  /// In en, this message translates to:
  /// **'Easy (Choice)'**
  String get pickerModeMultipleChoice;

  /// No description provided for @pickerModeWordBank.
  ///
  /// In en, this message translates to:
  /// **'Medium (Bank)'**
  String get pickerModeWordBank;

  /// No description provided for @pickerModeTypeIn.
  ///
  /// In en, this message translates to:
  /// **'Hard (Type)'**
  String get pickerModeTypeIn;

  /// No description provided for @pickerDensity.
  ///
  /// In en, this message translates to:
  /// **'Gap Density'**
  String get pickerDensity;

  /// No description provided for @pickerDensityLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get pickerDensityLight;

  /// No description provided for @pickerDensityStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get pickerDensityStandard;

  /// No description provided for @pickerDensityFull.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get pickerDensityFull;

  /// No description provided for @pickerInstantFeedback.
  ///
  /// In en, this message translates to:
  /// **'Instant feedback'**
  String get pickerInstantFeedback;

  /// No description provided for @pickerCaseSensitive.
  ///
  /// In en, this message translates to:
  /// **'Case-sensitive typing'**
  String get pickerCaseSensitive;

  /// No description provided for @pickerStartExercise.
  ///
  /// In en, this message translates to:
  /// **'Start Exercise'**
  String get pickerStartExercise;

  /// No description provided for @exerciseProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} / {total}'**
  String exerciseProgress(int done, int total);

  /// No description provided for @exerciseShowOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get exerciseShowOriginal;

  /// No description provided for @exerciseShowTest.
  ///
  /// In en, this message translates to:
  /// **'Exercise'**
  String get exerciseShowTest;

  /// No description provided for @exerciseHint.
  ///
  /// In en, this message translates to:
  /// **'Hint'**
  String get exerciseHint;

  /// No description provided for @exerciseReveal.
  ///
  /// In en, this message translates to:
  /// **'Reveal'**
  String get exerciseReveal;

  /// No description provided for @exerciseCheck.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get exerciseCheck;

  /// No description provided for @exerciseFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get exerciseFinish;

  /// No description provided for @exerciseNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get exerciseNext;

  /// No description provided for @exercisePrev.
  ///
  /// In en, this message translates to:
  /// **'Prev'**
  String get exercisePrev;

  /// No description provided for @exerciseTypeAnswerHint.
  ///
  /// In en, this message translates to:
  /// **'Type missing word...'**
  String get exerciseTypeAnswerHint;

  /// No description provided for @exerciseTypeEndingHint.
  ///
  /// In en, this message translates to:
  /// **'Type missing ending...'**
  String get exerciseTypeEndingHint;

  /// No description provided for @exerciseTapBlankHint.
  ///
  /// In en, this message translates to:
  /// **'Tap any blank to start'**
  String get exerciseTapBlankHint;

  /// No description provided for @exerciseWordBankEmpty.
  ///
  /// In en, this message translates to:
  /// **'All words placed!'**
  String get exerciseWordBankEmpty;

  /// No description provided for @exerciseParagraphInstruction.
  ///
  /// In en, this message translates to:
  /// **'Drag paragraphs or use arrows to put the text in the right order.'**
  String get exerciseParagraphInstruction;

  /// No description provided for @exerciseParagraphPerfect.
  ///
  /// In en, this message translates to:
  /// **'All paragraphs are in the correct order!'**
  String get exerciseParagraphPerfect;

  /// No description provided for @exerciseParagraphWrongCount.
  ///
  /// In en, this message translates to:
  /// **'{wrong} of {total} paragraphs are out of place.'**
  String exerciseParagraphWrongCount(int wrong, int total);

  /// No description provided for @exerciseSentenceOrderInstruction.
  ///
  /// In en, this message translates to:
  /// **'Drag sentences or use arrows to put them in the right order.'**
  String get exerciseSentenceOrderInstruction;

  /// No description provided for @exerciseSentenceOrderPerfect.
  ///
  /// In en, this message translates to:
  /// **'All sentences are in the correct order!'**
  String get exerciseSentenceOrderPerfect;

  /// No description provided for @exerciseSentenceOrderWrongCount.
  ///
  /// In en, this message translates to:
  /// **'{wrong} of {total} sentences are out of place.'**
  String exerciseSentenceOrderWrongCount(int wrong, int total);

  /// No description provided for @exerciseSentenceProgress.
  ///
  /// In en, this message translates to:
  /// **'Sentence {current} of {total}'**
  String exerciseSentenceProgress(int current, int total);

  /// No description provided for @exerciseSentenceInstruction.
  ///
  /// In en, this message translates to:
  /// **'Tap words below to fill the blanks, or drag words to move them:'**
  String get exerciseSentenceInstruction;

  /// No description provided for @exerciseExitTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave exercise?'**
  String get exerciseExitTitle;

  /// No description provided for @exerciseExitBody.
  ///
  /// In en, this message translates to:
  /// **'Your current progress will be saved so you can continue later.'**
  String get exerciseExitBody;

  /// No description provided for @exerciseExitLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get exerciseExitLeave;

  /// No description provided for @exerciseExitStay.
  ///
  /// In en, this message translates to:
  /// **'Keep practicing'**
  String get exerciseExitStay;

  /// No description provided for @resultsTitle.
  ///
  /// In en, this message translates to:
  /// **'Exercise Results'**
  String get resultsTitle;

  /// No description provided for @resultsFirstTry.
  ///
  /// In en, this message translates to:
  /// **'First-Try Accuracy'**
  String get resultsFirstTry;

  /// No description provided for @resultsFinalScore.
  ///
  /// In en, this message translates to:
  /// **'Final Score'**
  String get resultsFinalScore;

  /// No description provided for @resultsDuration.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get resultsDuration;

  /// No description provided for @resultsHintsUsed.
  ///
  /// In en, this message translates to:
  /// **'Hints Used'**
  String get resultsHintsUsed;

  /// No description provided for @resultsMistakesTitle.
  ///
  /// In en, this message translates to:
  /// **'Review Mistakes'**
  String get resultsMistakesTitle;

  /// No description provided for @resultsNoMistakes.
  ///
  /// In en, this message translates to:
  /// **'Flawless! No mistakes on this run.'**
  String get resultsNoMistakes;

  /// No description provided for @resultsYourAnswer.
  ///
  /// In en, this message translates to:
  /// **'Your answer: {answer}'**
  String resultsYourAnswer(String answer);

  /// No description provided for @resultsCorrectAnswer.
  ///
  /// In en, this message translates to:
  /// **'Correct: {answer}'**
  String resultsCorrectAnswer(String answer);

  /// No description provided for @resultsEmptyAnswer.
  ///
  /// In en, this message translates to:
  /// **'(empty)'**
  String get resultsEmptyAnswer;

  /// No description provided for @resultsAttemptsCount.
  ///
  /// In en, this message translates to:
  /// **'Solved in {count} attempts'**
  String resultsAttemptsCount(int count);

  /// No description provided for @resultsRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry Exercise'**
  String get resultsRetry;

  /// No description provided for @resultsTryAnother.
  ///
  /// In en, this message translates to:
  /// **'Another Exercise'**
  String get resultsTryAnother;

  /// No description provided for @resultsBackToLibrary.
  ///
  /// In en, this message translates to:
  /// **'Back to Library'**
  String get resultsBackToLibrary;

  /// No description provided for @resultsContinuePart.
  ///
  /// In en, this message translates to:
  /// **'Continue to Part {next} of {total}'**
  String resultsContinuePart(int next, int total);

  /// No description provided for @resultsReadNextPart.
  ///
  /// In en, this message translates to:
  /// **'Read Part {next}'**
  String resultsReadNextPart(int next);

  /// No description provided for @partIndicator.
  ///
  /// In en, this message translates to:
  /// **'Part {current} of {total}'**
  String partIndicator(int current, int total);

  /// No description provided for @discoverPartsSummary.
  ///
  /// In en, this message translates to:
  /// **'{paragraphs} paragraphs · {parts} parts'**
  String discoverPartsSummary(int paragraphs, int parts);

  /// No description provided for @discoverTitle.
  ///
  /// In en, this message translates to:
  /// **'Discover Open Texts'**
  String get discoverTitle;

  /// No description provided for @discoverSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Browse open-licensed articles in {language} and save them for offline practice.'**
  String discoverSubtitle(String language);

  /// No description provided for @discoverSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search {source}...'**
  String discoverSearchHint(String source);

  /// No description provided for @discoverRefresh.
  ///
  /// In en, this message translates to:
  /// **'Load fresh articles'**
  String get discoverRefresh;

  /// No description provided for @discoverSavedBadge.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get discoverSavedBadge;

  /// No description provided for @discoverOpenInReader.
  ///
  /// In en, this message translates to:
  /// **'Open in Reader'**
  String get discoverOpenInReader;

  /// No description provided for @discoverEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No matching articles found'**
  String get discoverEmptyTitle;

  /// No description provided for @discoverEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Try a different search term or tap refresh for random articles.'**
  String get discoverEmptyBody;

  /// No description provided for @discoverErrorBody.
  ///
  /// In en, this message translates to:
  /// **'Could not load articles right now. Check your internet connection and try again.'**
  String get discoverErrorBody;

  /// No description provided for @discoverRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get discoverRetry;

  /// No description provided for @discoverLoadingArticle.
  ///
  /// In en, this message translates to:
  /// **'Loading article...'**
  String get discoverLoadingArticle;

  /// No description provided for @discoverExcerptLabel.
  ///
  /// In en, this message translates to:
  /// **'Excerpt ({words}w)'**
  String discoverExcerptLabel(int words);

  /// No description provided for @discoverFullTextLabel.
  ///
  /// In en, this message translates to:
  /// **'Full ({words}w)'**
  String discoverFullTextLabel(int words);

  /// No description provided for @discoverSaveOffline.
  ///
  /// In en, this message translates to:
  /// **'Save Offline'**
  String get discoverSaveOffline;

  /// No description provided for @discoverSaveAndRead.
  ///
  /// In en, this message translates to:
  /// **'Save & Read'**
  String get discoverSaveAndRead;

  /// No description provided for @discoverSavedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Saved to your offline library'**
  String get discoverSavedSnackbar;

  /// No description provided for @discoverPasteCta.
  ///
  /// In en, this message translates to:
  /// **'Paste Text'**
  String get discoverPasteCta;

  /// No description provided for @progressTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Progress'**
  String get progressTitle;

  /// No description provided for @progressTestsCompleted.
  ///
  /// In en, this message translates to:
  /// **'Tests Completed'**
  String get progressTestsCompleted;

  /// No description provided for @progressAvgAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Avg Accuracy'**
  String get progressAvgAccuracy;

  /// No description provided for @progressStreakDays.
  ///
  /// In en, this message translates to:
  /// **'Day Streak'**
  String get progressStreakDays;

  /// No description provided for @progressTextsPracticed.
  ///
  /// In en, this message translates to:
  /// **'Texts Practiced'**
  String get progressTextsPracticed;

  /// No description provided for @progressByExercise.
  ///
  /// In en, this message translates to:
  /// **'Accuracy by Exercise Type'**
  String get progressByExercise;

  /// No description provided for @progressByLevel.
  ///
  /// In en, this message translates to:
  /// **'Accuracy by CEFR Level'**
  String get progressByLevel;

  /// No description provided for @progressRecentSessions.
  ///
  /// In en, this message translates to:
  /// **'Recent Sessions'**
  String get progressRecentSessions;

  /// No description provided for @progressEmpty.
  ///
  /// In en, this message translates to:
  /// **'Complete your first exercise to see statistics and history here.'**
  String get progressEmpty;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsUiLanguage.
  ///
  /// In en, this message translates to:
  /// **'Interface Language'**
  String get settingsUiLanguage;

  /// No description provided for @settingsTargetLanguage.
  ///
  /// In en, this message translates to:
  /// **'Default Learning Language'**
  String get settingsTargetLanguage;

  /// No description provided for @settingsCefrLevel.
  ///
  /// In en, this message translates to:
  /// **'Default CEFR Level'**
  String get settingsCefrLevel;

  /// No description provided for @settingsParagraphsPerPart.
  ///
  /// In en, this message translates to:
  /// **'Paragraphs per Part'**
  String get settingsParagraphsPerPart;

  /// No description provided for @settingsParagraphsAll.
  ///
  /// In en, this message translates to:
  /// **'All (no split)'**
  String get settingsParagraphsAll;

  /// No description provided for @settingsReadingTheme.
  ///
  /// In en, this message translates to:
  /// **'Reading Theme'**
  String get settingsReadingTheme;

  /// No description provided for @settingsFontSize.
  ///
  /// In en, this message translates to:
  /// **'Default Font Size'**
  String get settingsFontSize;

  /// No description provided for @settingsFontSizeDescription.
  ///
  /// In en, this message translates to:
  /// **'Applies to reading texts and exercises.'**
  String get settingsFontSizeDescription;

  /// No description provided for @settingsFontSizePreviewLabel.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get settingsFontSizePreviewLabel;

  /// No description provided for @settingsFontSizePreviewText.
  ///
  /// In en, this message translates to:
  /// **'Reading short texts every day helps new vocabulary feel natural in context.'**
  String get settingsFontSizePreviewText;

  /// No description provided for @settingsLanguagePacks.
  ///
  /// In en, this message translates to:
  /// **'Installed Language Packs'**
  String get settingsLanguagePacks;

  /// No description provided for @settingsLanguagePacksSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count} packs loaded ({codes})'**
  String settingsLanguagePacksSubtitle(int count, String codes);

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About & Open-Source Licenses'**
  String get settingsAbout;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'GapLingo {version} (MIT License)'**
  String settingsVersion(String version);

  /// No description provided for @settingsCurrentVersion.
  ///
  /// In en, this message translates to:
  /// **'Installed Version'**
  String get settingsCurrentVersion;

  /// No description provided for @settingsLatestRelease.
  ///
  /// In en, this message translates to:
  /// **'Latest Release'**
  String get settingsLatestRelease;

  /// No description provided for @settingsLatestReleaseChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking GitHub releases…'**
  String get settingsLatestReleaseChecking;

  /// No description provided for @settingsLatestReleaseUpToDate.
  ///
  /// In en, this message translates to:
  /// **'{version} · Up to date'**
  String settingsLatestReleaseUpToDate(String version);

  /// No description provided for @settingsLatestReleaseUpdateAvailable.
  ///
  /// In en, this message translates to:
  /// **'{version} · Update available'**
  String settingsLatestReleaseUpdateAvailable(String version);

  /// No description provided for @settingsLatestReleaseUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable offline · Tap to view GitHub Releases'**
  String get settingsLatestReleaseUnavailable;

  /// No description provided for @settingsLatestReleaseRefresh.
  ///
  /// In en, this message translates to:
  /// **'Check for latest release'**
  String get settingsLatestReleaseRefresh;

  /// No description provided for @settingsRepository.
  ///
  /// In en, this message translates to:
  /// **'Source Code (GitHub)'**
  String get settingsRepository;

  /// No description provided for @settingsRepositorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'github.com/AntoninSlejska/gaplingo'**
  String get settingsRepositorySubtitle;

  /// No description provided for @settingsReportIssue.
  ///
  /// In en, this message translates to:
  /// **'Report a Problem or Suggest an Improvement'**
  String get settingsReportIssue;

  /// No description provided for @settingsReportIssueSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Open GitHub Issues for bug reports and ideas'**
  String get settingsReportIssueSubtitle;

  /// No description provided for @settingsPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get settingsPrivacyPolicy;

  /// No description provided for @settingsPrivacyPolicySubtitle.
  ///
  /// In en, this message translates to:
  /// **'slejska.eu/gaplingo/privacy.html'**
  String get settingsPrivacyPolicySubtitle;

  /// No description provided for @settingsExerciseSection.
  ///
  /// In en, this message translates to:
  /// **'Exercises'**
  String get settingsExerciseSection;

  /// No description provided for @settingsExerciseMode.
  ///
  /// In en, this message translates to:
  /// **'Exercise Mode'**
  String get settingsExerciseMode;

  /// No description provided for @settingsAvailableExercises.
  ///
  /// In en, this message translates to:
  /// **'Available Exercises'**
  String get settingsAvailableExercises;

  /// No description provided for @settingsAvailableExercisesHint.
  ///
  /// In en, this message translates to:
  /// **'Select at least one exercise type'**
  String get settingsAvailableExercisesHint;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @readerTapWordHint.
  ///
  /// In en, this message translates to:
  /// **'Tap any word for its Wiktionary definition'**
  String get readerTapWordHint;

  /// No description provided for @dictionaryLoading.
  ///
  /// In en, this message translates to:
  /// **'Looking up definition…'**
  String get dictionaryLoading;

  /// No description provided for @dictionaryNotFound.
  ///
  /// In en, this message translates to:
  /// **'No Wiktionary definition found for \"{word}\".'**
  String dictionaryNotFound(String word);

  /// No description provided for @dictionaryError.
  ///
  /// In en, this message translates to:
  /// **'Could not load definition from Wiktionary.'**
  String get dictionaryError;

  /// No description provided for @dictionaryRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get dictionaryRetry;

  /// No description provided for @dictionaryBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get dictionaryBack;

  /// No description provided for @dictionaryOpenWiktionary.
  ///
  /// In en, this message translates to:
  /// **'Open on Wiktionary'**
  String get dictionaryOpenWiktionary;

  /// No description provided for @dictionaryAttribution.
  ///
  /// In en, this message translates to:
  /// **'Definitions from Wiktionary (CC BY-SA 4.0)'**
  String get dictionaryAttribution;

  /// No description provided for @sourceOpenLink.
  ///
  /// In en, this message translates to:
  /// **'Open source link'**
  String get sourceOpenLink;

  /// No description provided for @sourceCopyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy source link'**
  String get sourceCopyLink;

  /// No description provided for @sourceLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Source link copied to clipboard'**
  String get sourceLinkCopied;

  /// No description provided for @readerEditText.
  ///
  /// In en, this message translates to:
  /// **'Edit text'**
  String get readerEditText;

  /// No description provided for @readerDeleteText.
  ///
  /// In en, this message translates to:
  /// **'Delete Text'**
  String get readerDeleteText;

  /// No description provided for @editTextTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Text'**
  String get editTextTitle;

  /// No description provided for @editTextSaveButton.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get editTextSaveButton;

  /// No description provided for @editTextSaved.
  ///
  /// In en, this message translates to:
  /// **'Text updated'**
  String get editTextSaved;

  /// No description provided for @editTextRecalculateLevel.
  ///
  /// In en, this message translates to:
  /// **'Auto-estimate CEFR'**
  String get editTextRecalculateLevel;

  /// No description provided for @editTextDuplicateUrl.
  ///
  /// In en, this message translates to:
  /// **'Another text in this language already uses this URL.'**
  String get editTextDuplicateUrl;

  /// No description provided for @importFromUrlTitle.
  ///
  /// In en, this message translates to:
  /// **'Import from URL'**
  String get importFromUrlTitle;

  /// No description provided for @importFromUrlHint.
  ///
  /// In en, this message translates to:
  /// **'https://example.org/article...'**
  String get importFromUrlHint;

  /// No description provided for @importFetchButton.
  ///
  /// In en, this message translates to:
  /// **'Fetch'**
  String get importFetchButton;

  /// No description provided for @importFetching.
  ///
  /// In en, this message translates to:
  /// **'Fetching article…'**
  String get importFetching;

  /// No description provided for @importFetchSuccess.
  ///
  /// In en, this message translates to:
  /// **'Article fetched into form'**
  String get importFetchSuccess;

  /// No description provided for @importFetchError.
  ///
  /// In en, this message translates to:
  /// **'Could not fetch an article from that URL.'**
  String get importFetchError;

  /// No description provided for @importInvalidUrl.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid http:// or https:// URL.'**
  String get importInvalidUrl;

  /// No description provided for @importLegalDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Imported texts are stored locally on your device for personal study only. Only publicly accessible pages are supported. Please respect copyright and source licenses.'**
  String get importLegalDisclaimer;

  /// No description provided for @importPrivateUrlBlocked.
  ///
  /// In en, this message translates to:
  /// **'Local and private network addresses are blocked for security.'**
  String get importPrivateUrlBlocked;

  /// No description provided for @importPaywallOrLoginError.
  ///
  /// In en, this message translates to:
  /// **'This page appears to require a login or subscription. GapLingo only imports publicly accessible pages.'**
  String get importPaywallOrLoginError;

  /// No description provided for @importCorsBlockedError.
  ///
  /// In en, this message translates to:
  /// **'This website blocks direct browser requests. Use the Bookmarklet or copy and paste the text below.'**
  String get importCorsBlockedError;

  /// No description provided for @importUnsupportedContentError.
  ///
  /// In en, this message translates to:
  /// **'This URL did not return a supported HTML or plain-text page.'**
  String get importUnsupportedContentError;

  /// No description provided for @importResponseTooLargeError.
  ///
  /// In en, this message translates to:
  /// **'This page is too large to import (limit: 10 MB).'**
  String get importResponseTooLargeError;

  /// No description provided for @importEmptyContentError.
  ///
  /// In en, this message translates to:
  /// **'Could not find enough readable text on that page.'**
  String get importEmptyContentError;

  /// No description provided for @importDuplicateUrlError.
  ///
  /// In en, this message translates to:
  /// **'A text from this URL is already saved in your library.'**
  String get importDuplicateUrlError;

  /// No description provided for @importBookmarkletButton.
  ///
  /// In en, this message translates to:
  /// **'Bookmarklet'**
  String get importBookmarkletButton;

  /// No description provided for @importBookmarkletTitle.
  ///
  /// In en, this message translates to:
  /// **'Web Bookmarklet'**
  String get importBookmarkletTitle;

  /// No description provided for @importBookmarkletDescription.
  ///
  /// In en, this message translates to:
  /// **'Send text from the current browser tab straight to GapLingo on this device using the URL hash fragment.'**
  String get importBookmarkletDescription;

  /// No description provided for @importBookmarkletSteps.
  ///
  /// In en, this message translates to:
  /// **'1. Copy the code below.\n2. Create a new browser bookmark and paste the code into its URL field.\n3. Open a public article (optionally select text) and click the bookmark.'**
  String get importBookmarkletSteps;

  /// No description provided for @importBookmarkletCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy Bookmarklet'**
  String get importBookmarkletCopy;

  /// No description provided for @importBookmarkletCopied.
  ///
  /// In en, this message translates to:
  /// **'Bookmarklet code copied to clipboard'**
  String get importBookmarkletCopied;

  /// No description provided for @importBookmarkletInvalid.
  ///
  /// In en, this message translates to:
  /// **'Could not read the imported bookmarklet data.'**
  String get importBookmarkletInvalid;

  /// No description provided for @importPasteClipboardButton.
  ///
  /// In en, this message translates to:
  /// **'Paste from Clipboard'**
  String get importPasteClipboardButton;

  /// No description provided for @importClipboardPastedText.
  ///
  /// In en, this message translates to:
  /// **'Text pasted from clipboard'**
  String get importClipboardPastedText;

  /// No description provided for @importClipboardEmpty.
  ///
  /// In en, this message translates to:
  /// **'Clipboard is empty. Copy a URL or article text first.'**
  String get importClipboardEmpty;

  /// No description provided for @importClipboardTooShort.
  ///
  /// In en, this message translates to:
  /// **'Copy a valid URL or at least 40 characters of article text.'**
  String get importClipboardTooShort;

  /// No description provided for @importCorsBlockedMobileError.
  ///
  /// In en, this message translates to:
  /// **'This website blocks direct browser requests. Copy the article text and tap Paste from Clipboard, or use the Share shortcut.'**
  String get importCorsBlockedMobileError;

  /// No description provided for @importIosShortcutButton.
  ///
  /// In en, this message translates to:
  /// **'iPhone Shortcut'**
  String get importIosShortcutButton;

  /// No description provided for @importIosShortcutTitle.
  ///
  /// In en, this message translates to:
  /// **'Send to GapLingo Shortcut'**
  String get importIosShortcutTitle;

  /// No description provided for @importIosShortcutDescription.
  ///
  /// In en, this message translates to:
  /// **'Import articles directly from Safari via the iOS Share menu without a bookmarklet.'**
  String get importIosShortcutDescription;

  /// No description provided for @importIosShortcutInstall.
  ///
  /// In en, this message translates to:
  /// **'Install Apple Shortcut'**
  String get importIosShortcutInstall;

  /// No description provided for @importIosShortcutSteps.
  ///
  /// In en, this message translates to:
  /// **'1. Open Shortcuts and create a shortcut with Show in Share Sheet enabled for Safari web pages and URLs.\n2. Add URL Encode with Shortcut Input.\n3. Add Open URLs using the template below followed by the encoded URL.'**
  String get importIosShortcutSteps;

  /// No description provided for @importIosShortcutCopyTemplate.
  ///
  /// In en, this message translates to:
  /// **'Copy Import URL Template'**
  String get importIosShortcutCopyTemplate;

  /// No description provided for @importIosShortcutTemplateCopied.
  ///
  /// In en, this message translates to:
  /// **'Import URL template copied to clipboard'**
  String get importIosShortcutTemplateCopied;

  /// No description provided for @importAndroidPwaShareButton.
  ///
  /// In en, this message translates to:
  /// **'Share from Chrome'**
  String get importAndroidPwaShareButton;

  /// No description provided for @importAndroidPwaShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Share from Android Browser'**
  String get importAndroidPwaShareTitle;

  /// No description provided for @importAndroidPwaShareDescription.
  ///
  /// In en, this message translates to:
  /// **'Install GapLingo to your Home Screen to send articles in one tap from Chrome.'**
  String get importAndroidPwaShareDescription;

  /// No description provided for @importAndroidPwaShareSteps.
  ///
  /// In en, this message translates to:
  /// **'1. Open Chrome menu and tap Add to Home Screen or Install app.\n2. Open any public article and tap Share -> GapLingo.\n3. Alternatively, copy text and tap Paste from Clipboard above.'**
  String get importAndroidPwaShareSteps;

  /// No description provided for @importAndroidNativeShareButton.
  ///
  /// In en, this message translates to:
  /// **'Share from any app'**
  String get importAndroidNativeShareButton;

  /// No description provided for @importAndroidNativeShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Import from Any Android App'**
  String get importAndroidNativeShareTitle;

  /// No description provided for @importAndroidNativeShareDescription.
  ///
  /// In en, this message translates to:
  /// **'Send full articles or highlighted paragraphs straight into GapLingo without a bookmarklet.'**
  String get importAndroidNativeShareDescription;

  /// No description provided for @importAndroidNativeShareSteps.
  ///
  /// In en, this message translates to:
  /// **'1. In your browser, tap Share -> GapLingo to import an article URL automatically.\n2. In any app, highlight a paragraph and tap GapLingo in the text selection menu.'**
  String get importAndroidNativeShareSteps;

  /// No description provided for @settingsBackupSection.
  ///
  /// In en, this message translates to:
  /// **'Backup & Restore'**
  String get settingsBackupSection;

  /// No description provided for @settingsExportBackup.
  ///
  /// In en, this message translates to:
  /// **'Export Backup (.json)'**
  String get settingsExportBackup;

  /// No description provided for @settingsExportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Save texts, settings, and exercise history'**
  String get settingsExportSubtitle;

  /// No description provided for @settingsImportBackup.
  ///
  /// In en, this message translates to:
  /// **'Import Backup (.json)'**
  String get settingsImportBackup;

  /// No description provided for @settingsImportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Restore or merge from a backup file'**
  String get settingsImportSubtitle;

  /// No description provided for @backupExportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Backup exported ({texts} texts, {sessions} sessions)'**
  String backupExportSuccess(int texts, int sessions);

  /// No description provided for @backupExportedToPath.
  ///
  /// In en, this message translates to:
  /// **'Backup saved to {path}'**
  String backupExportedToPath(String path);

  /// No description provided for @backupImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Import Backup'**
  String get backupImportTitle;

  /// No description provided for @backupImportSummary.
  ///
  /// In en, this message translates to:
  /// **'Backup from {date}: {texts} texts and {sessions} completed sessions.'**
  String backupImportSummary(String date, int texts, int sessions);

  /// No description provided for @backupImportMerge.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get backupImportMerge;

  /// No description provided for @backupImportReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace All'**
  String get backupImportReplace;

  /// No description provided for @backupImportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Restored {texts} texts and {sessions} sessions'**
  String backupImportSuccess(int texts, int sessions);

  /// No description provided for @backupImportInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid or unsupported GapLingo backup file.'**
  String get backupImportInvalid;

  /// No description provided for @collectionsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Collections'**
  String get collectionsSectionTitle;

  /// No description provided for @collectionNewButton.
  ///
  /// In en, this message translates to:
  /// **'New Collection'**
  String get collectionNewButton;

  /// No description provided for @collectionCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Collection'**
  String get collectionCreateTitle;

  /// No description provided for @collectionEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Collection'**
  String get collectionEditTitle;

  /// No description provided for @collectionNameField.
  ///
  /// In en, this message translates to:
  /// **'Collection title'**
  String get collectionNameField;

  /// No description provided for @collectionDescriptionField.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get collectionDescriptionField;

  /// No description provided for @collectionCreated.
  ///
  /// In en, this message translates to:
  /// **'Collection created'**
  String get collectionCreated;

  /// No description provided for @collectionUpdated.
  ///
  /// In en, this message translates to:
  /// **'Collection updated'**
  String get collectionUpdated;

  /// No description provided for @collectionDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete collection?'**
  String get collectionDeleteTitle;

  /// No description provided for @collectionDeleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete Collection'**
  String get collectionDeleteAction;

  /// No description provided for @collectionDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'This removes the collection along with its downloaded chapters and exercise history.'**
  String get collectionDeleteBody;

  /// No description provided for @collectionChapterCount.
  ///
  /// In en, this message translates to:
  /// **'{count} chapters'**
  String collectionChapterCount(int count);

  /// No description provided for @collectionProgressSummary.
  ///
  /// In en, this message translates to:
  /// **'{downloaded} of {total} downloaded · {practiced} practiced'**
  String collectionProgressSummary(int downloaded, int total, int practiced);

  /// No description provided for @collectionBookDetected.
  ///
  /// In en, this message translates to:
  /// **'Book / Collection · {count} chapters'**
  String collectionBookDetected(int count);

  /// No description provided for @collectionSaveButton.
  ///
  /// In en, this message translates to:
  /// **'Save as Collection'**
  String get collectionSaveButton;

  /// No description provided for @collectionSavedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Collection saved'**
  String get collectionSavedSnackbar;

  /// No description provided for @collectionChaptersTab.
  ///
  /// In en, this message translates to:
  /// **'Chapters ({count})'**
  String collectionChaptersTab(int count);

  /// No description provided for @collectionOverviewTab.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get collectionOverviewTab;

  /// No description provided for @collectionDownloadAll.
  ///
  /// In en, this message translates to:
  /// **'Download All'**
  String get collectionDownloadAll;

  /// No description provided for @collectionDownloadingProgress.
  ///
  /// In en, this message translates to:
  /// **'Downloading {done} / {total}…'**
  String collectionDownloadingProgress(int done, int total);

  /// No description provided for @collectionDownloadChapter.
  ///
  /// In en, this message translates to:
  /// **'Tap to download'**
  String get collectionDownloadChapter;

  /// No description provided for @collectionDownloadError.
  ///
  /// In en, this message translates to:
  /// **'Could not download chapter.'**
  String get collectionDownloadError;

  /// No description provided for @collectionAddText.
  ///
  /// In en, this message translates to:
  /// **'Add Text'**
  String get collectionAddText;

  /// No description provided for @collectionAddExistingText.
  ///
  /// In en, this message translates to:
  /// **'Add Existing Text'**
  String get collectionAddExistingText;

  /// No description provided for @collectionNoStandaloneTexts.
  ///
  /// In en, this message translates to:
  /// **'No other standalone texts for this language in Library.'**
  String get collectionNoStandaloneTexts;

  /// No description provided for @collectionEmptyChapters.
  ///
  /// In en, this message translates to:
  /// **'No chapters yet. Add existing texts or create a new chapter below.'**
  String get collectionEmptyChapters;

  /// No description provided for @collectionRemoveChapter.
  ///
  /// In en, this message translates to:
  /// **'Remove from collection'**
  String get collectionRemoveChapter;

  /// No description provided for @collectionBreadcrumb.
  ///
  /// In en, this message translates to:
  /// **'{title} · Chapter {current} of {total}'**
  String collectionBreadcrumb(String title, int current, int total);

  /// No description provided for @collectionNextChapter.
  ///
  /// In en, this message translates to:
  /// **'Next Chapter: {title}'**
  String collectionNextChapter(String title);

  /// No description provided for @collectionPrevChapter.
  ///
  /// In en, this message translates to:
  /// **'Previous Chapter'**
  String get collectionPrevChapter;

  /// No description provided for @importAsCollectionButton.
  ///
  /// In en, this message translates to:
  /// **'Import as Collection ({count} chapters)'**
  String importAsCollectionButton(int count);

  /// No description provided for @deleteTextTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete text?'**
  String get deleteTextTitle;

  /// No description provided for @deleteTextBody.
  ///
  /// In en, this message translates to:
  /// **'This removes the text and its saved exercise history from your device.'**
  String get deleteTextBody;

  /// No description provided for @discoverCollectionBadge.
  ///
  /// In en, this message translates to:
  /// **'Collection'**
  String get discoverCollectionBadge;

  /// No description provided for @discoverCollectionChaptersBadge.
  ///
  /// In en, this message translates to:
  /// **'Collection · {count} chapters'**
  String discoverCollectionChaptersBadge(int count);

  /// No description provided for @discoverLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load More Texts'**
  String get discoverLoadMore;

  /// No description provided for @discoverLoadingMore.
  ///
  /// In en, this message translates to:
  /// **'Loading more…'**
  String get discoverLoadingMore;

  /// No description provided for @discoverNoMoreTexts.
  ///
  /// In en, this message translates to:
  /// **'No more texts available'**
  String get discoverNoMoreTexts;

  /// No description provided for @collectionSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Exercise Settings'**
  String get collectionSettingsTitle;

  /// No description provided for @collectionSettingsButton.
  ///
  /// In en, this message translates to:
  /// **'Exercise Settings'**
  String get collectionSettingsButton;

  /// No description provided for @collectionSettingsSummaryDefault.
  ///
  /// In en, this message translates to:
  /// **'Using app default exercise settings'**
  String get collectionSettingsSummaryDefault;

  /// No description provided for @collectionSettingsSaved.
  ///
  /// In en, this message translates to:
  /// **'Collection settings saved'**
  String get collectionSettingsSaved;

  /// No description provided for @collectionSettingsReset.
  ///
  /// In en, this message translates to:
  /// **'Reset to defaults'**
  String get collectionSettingsReset;

  /// No description provided for @collectionSettingsExerciseType.
  ///
  /// In en, this message translates to:
  /// **'Default exercise type'**
  String get collectionSettingsExerciseType;

  /// No description provided for @collectionSettingsAutoType.
  ///
  /// In en, this message translates to:
  /// **'Auto (random)'**
  String get collectionSettingsAutoType;

  /// No description provided for @collectionSettingsUseAppDefault.
  ///
  /// In en, this message translates to:
  /// **'App default ({value})'**
  String collectionSettingsUseAppDefault(String value);

  /// No description provided for @textSettingsSaved.
  ///
  /// In en, this message translates to:
  /// **'Text settings saved'**
  String get textSettingsSaved;

  /// No description provided for @textSettingsUseCollectionDefault.
  ///
  /// In en, this message translates to:
  /// **'Collection default ({value})'**
  String textSettingsUseCollectionDefault(String value);

  /// No description provided for @textSettingsCustomBadge.
  ///
  /// In en, this message translates to:
  /// **'Custom settings'**
  String get textSettingsCustomBadge;

  /// No description provided for @collectionStartExercise.
  ///
  /// In en, this message translates to:
  /// **'Start Exercise'**
  String get collectionStartExercise;

  /// No description provided for @dictionaryPlayPronunciation.
  ///
  /// In en, this message translates to:
  /// **'Listen to pronunciation'**
  String get dictionaryPlayPronunciation;

  /// No description provided for @dictionaryAudioError.
  ///
  /// In en, this message translates to:
  /// **'Could not play pronunciation audio.'**
  String get dictionaryAudioError;

  /// No description provided for @pwaUpdateAvailableBanner.
  ///
  /// In en, this message translates to:
  /// **'A new version of GapLingo is available.'**
  String get pwaUpdateAvailableBanner;

  /// No description provided for @pwaUpdateNow.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get pwaUpdateNow;

  /// No description provided for @pwaUpdateDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss update notice'**
  String get pwaUpdateDismiss;

  /// No description provided for @settingsWebAppUpdate.
  ///
  /// In en, this message translates to:
  /// **'Web App Update'**
  String get settingsWebAppUpdate;

  /// No description provided for @settingsWebAppUpdateCheckSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Check for a newer deployed version'**
  String get settingsWebAppUpdateCheckSubtitle;

  /// No description provided for @settingsWebAppUpdateChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking for web app updates…'**
  String get settingsWebAppUpdateChecking;

  /// No description provided for @settingsWebAppUpdateReady.
  ///
  /// In en, this message translates to:
  /// **'New version ready · Reload to update'**
  String get settingsWebAppUpdateReady;

  /// No description provided for @settingsWebAppUpdating.
  ///
  /// In en, this message translates to:
  /// **'Updating GapLingo…'**
  String get settingsWebAppUpdating;

  /// No description provided for @settingsWebAppUpToDate.
  ///
  /// In en, this message translates to:
  /// **'GapLingo is already on the latest deployed web version.'**
  String get settingsWebAppUpToDate;

  /// No description provided for @settingsWebAppUpdateCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not check for web app updates. Check your connection and try again.'**
  String get settingsWebAppUpdateCheckFailed;

  /// No description provided for @shareExerciseTitle.
  ///
  /// In en, this message translates to:
  /// **'Share Exercise'**
  String get shareExerciseTitle;

  /// No description provided for @shareExerciseSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Generate a compressed link containing this text and its exercise settings.'**
  String get shareExerciseSubtitle;

  /// No description provided for @shareCollectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Share Collection'**
  String get shareCollectionTitle;

  /// No description provided for @shareCollectionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Publish this collection and its exercise settings to a GitHub Gist.'**
  String get shareCollectionSubtitle;

  /// No description provided for @shareCopyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy Share Link'**
  String get shareCopyLink;

  /// No description provided for @shareLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Share link copied to clipboard'**
  String get shareLinkCopied;

  /// No description provided for @shareCopyJson.
  ///
  /// In en, this message translates to:
  /// **'Copy Collection JSON'**
  String get shareCopyJson;

  /// No description provided for @shareJsonCopied.
  ///
  /// In en, this message translates to:
  /// **'Collection JSON copied to clipboard'**
  String get shareJsonCopied;

  /// No description provided for @shareLinkLengthLabel.
  ///
  /// In en, this message translates to:
  /// **'Link length: {count} characters'**
  String shareLinkLengthLabel(int count);

  /// No description provided for @shareLinkLongWarning.
  ///
  /// In en, this message translates to:
  /// **'This text is long, so some messaging apps may truncate the link.'**
  String get shareLinkLongWarning;

  /// No description provided for @shareGistTokenLabel.
  ///
  /// In en, this message translates to:
  /// **'GitHub Personal Access Token (gist scope)'**
  String get shareGistTokenLabel;

  /// No description provided for @shareGistTokenRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a GitHub Personal Access Token (gist scope).'**
  String get shareGistTokenRequired;

  /// No description provided for @shareGistTokenHint.
  ///
  /// In en, this message translates to:
  /// **'ghp_... (stored locally on this device)'**
  String get shareGistTokenHint;

  /// No description provided for @shareGistRememberToken.
  ///
  /// In en, this message translates to:
  /// **'Remember token on this device'**
  String get shareGistRememberToken;

  /// No description provided for @shareGistClearToken.
  ///
  /// In en, this message translates to:
  /// **'Clear saved token'**
  String get shareGistClearToken;

  /// No description provided for @shareGistPublicToggle.
  ///
  /// In en, this message translates to:
  /// **'Public Gist (unlisted when off)'**
  String get shareGistPublicToggle;

  /// No description provided for @shareGistPublishButton.
  ///
  /// In en, this message translates to:
  /// **'Create GitHub Gist'**
  String get shareGistPublishButton;

  /// No description provided for @shareGistOpenManual.
  ///
  /// In en, this message translates to:
  /// **'Open gist.github.com'**
  String get shareGistOpenManual;

  /// No description provided for @shareGistManualHint.
  ///
  /// In en, this message translates to:
  /// **'No token? Copy the collection JSON, paste it into a new Gist on gist.github.com as gaplingo-collection.json, and share the Gist link.'**
  String get shareGistManualHint;

  /// No description provided for @shareGistUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'GitHub Gist URL'**
  String get shareGistUrlLabel;

  /// No description provided for @shareImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Import Shared Exercise or Collection'**
  String get shareImportTitle;

  /// No description provided for @shareImportInputHint.
  ///
  /// In en, this message translates to:
  /// **'Paste a GapLingo share link, GitHub Gist URL, Gist ID, or JSON'**
  String get shareImportInputHint;

  /// No description provided for @shareImportContinue.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get shareImportContinue;

  /// No description provided for @shareImportInvalid.
  ///
  /// In en, this message translates to:
  /// **'Could not recognize a valid share link, Gist URL, or JSON.'**
  String get shareImportInvalid;

  /// No description provided for @shareImportMissingLink.
  ///
  /// In en, this message translates to:
  /// **'No shared exercise or collection link provided.'**
  String get shareImportMissingLink;

  /// No description provided for @sharePreviewExerciseTitle.
  ///
  /// In en, this message translates to:
  /// **'Shared Exercise'**
  String get sharePreviewExerciseTitle;

  /// No description provided for @sharePreviewCollectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Shared Collection'**
  String get sharePreviewCollectionTitle;

  /// No description provided for @sharePreviewLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading shared collection...'**
  String get sharePreviewLoading;

  /// No description provided for @sharePreviewConfigTitle.
  ///
  /// In en, this message translates to:
  /// **'Included Exercise Settings'**
  String get sharePreviewConfigTitle;

  /// No description provided for @shareSaveAndPractice.
  ///
  /// In en, this message translates to:
  /// **'Save & Practice'**
  String get shareSaveAndPractice;

  /// No description provided for @shareSaveToLibrary.
  ///
  /// In en, this message translates to:
  /// **'Save to Library'**
  String get shareSaveToLibrary;

  /// No description provided for @shareSaveCollection.
  ///
  /// In en, this message translates to:
  /// **'Save Collection to Library'**
  String get shareSaveCollection;

  /// No description provided for @shareItemCount.
  ///
  /// In en, this message translates to:
  /// **'{count} texts'**
  String shareItemCount(int count);

  /// No description provided for @shareRightsConfirmationLabel.
  ///
  /// In en, this message translates to:
  /// **'I confirm that I hold the rights to share this text or that it is published under a Creative Commons / open license.'**
  String get shareRightsConfirmationLabel;

  /// No description provided for @navDictionary.
  ///
  /// In en, this message translates to:
  /// **'Dictionary'**
  String get navDictionary;

  /// No description provided for @dictionarySaveWord.
  ///
  /// In en, this message translates to:
  /// **'Save to Dictionary'**
  String get dictionarySaveWord;

  /// No description provided for @dictionarySavedWord.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get dictionarySavedWord;

  /// No description provided for @dictionaryWordSavedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Saved \"{word}\" to your dictionary'**
  String dictionaryWordSavedSnackbar(String word);

  /// No description provided for @dictionaryWordRemovedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Removed \"{word}\" from your dictionary'**
  String dictionaryWordRemovedSnackbar(String word);

  /// No description provided for @dictionaryUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get dictionaryUndo;

  /// No description provided for @dictionaryAddManual.
  ///
  /// In en, this message translates to:
  /// **'Add Manually'**
  String get dictionaryAddManual;

  /// No description provided for @dictionaryEditNote.
  ///
  /// In en, this message translates to:
  /// **'Edit note'**
  String get dictionaryEditNote;

  /// No description provided for @dictionaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Dictionary'**
  String get dictionaryTitle;

  /// No description provided for @dictionarySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search words, definitions, or notes...'**
  String get dictionarySearchHint;

  /// No description provided for @dictionaryEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No saved words yet'**
  String get dictionaryEmptyTitle;

  /// No description provided for @dictionaryEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Tap any word while reading to save its Wiktionary definition offline, or add a word manually.'**
  String get dictionaryEmptyBody;

  /// No description provided for @dictionaryFilterEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No words match your filter'**
  String get dictionaryFilterEmptyTitle;

  /// No description provided for @dictionaryFilterEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Try another filter or clear your search query.'**
  String get dictionaryFilterEmptyBody;

  /// No description provided for @dictionaryAddWord.
  ///
  /// In en, this message translates to:
  /// **'Add Word'**
  String get dictionaryAddWord;

  /// No description provided for @dictionaryFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get dictionaryFilterAll;

  /// No description provided for @dictionaryFilterDue.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get dictionaryFilterDue;

  /// No description provided for @dictionaryFilterFavorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get dictionaryFilterFavorites;

  /// No description provided for @dictionaryFilterLearning.
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get dictionaryFilterLearning;

  /// No description provided for @dictionaryFilterMastered.
  ///
  /// In en, this message translates to:
  /// **'Mastered'**
  String get dictionaryFilterMastered;

  /// No description provided for @dictionarySortRecent.
  ///
  /// In en, this message translates to:
  /// **'Recently added'**
  String get dictionarySortRecent;

  /// No description provided for @dictionarySortDue.
  ///
  /// In en, this message translates to:
  /// **'Due first'**
  String get dictionarySortDue;

  /// No description provided for @dictionarySortAlpha.
  ///
  /// In en, this message translates to:
  /// **'Alphabetical'**
  String get dictionarySortAlpha;

  /// No description provided for @dictionaryStatsSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get dictionaryStatsSaved;

  /// No description provided for @dictionaryStatsDue.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get dictionaryStatsDue;

  /// No description provided for @dictionaryStatsMastered.
  ///
  /// In en, this message translates to:
  /// **'Mastered'**
  String get dictionaryStatsMastered;

  /// No description provided for @dictionaryDueBadge.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get dictionaryDueBadge;

  /// No description provided for @dictionaryMasteryNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get dictionaryMasteryNew;

  /// No description provided for @dictionaryMasteryLearning.
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get dictionaryMasteryLearning;

  /// No description provided for @dictionaryMasteryReviewing.
  ///
  /// In en, this message translates to:
  /// **'Reviewing'**
  String get dictionaryMasteryReviewing;

  /// No description provided for @dictionaryMasteryMastered.
  ///
  /// In en, this message translates to:
  /// **'Mastered'**
  String get dictionaryMasteryMastered;

  /// No description provided for @dictionaryPersonalNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Personal note'**
  String get dictionaryPersonalNoteLabel;

  /// No description provided for @dictionaryExampleLabel.
  ///
  /// In en, this message translates to:
  /// **'Example'**
  String get dictionaryExampleLabel;

  /// No description provided for @dictionaryReviewStats.
  ///
  /// In en, this message translates to:
  /// **'Review Progress'**
  String get dictionaryReviewStats;

  /// No description provided for @dictionaryAccuracyValue.
  ///
  /// In en, this message translates to:
  /// **'{percent}% accuracy ({correct}/{total})'**
  String dictionaryAccuracyValue(int percent, int correct, int total);

  /// No description provided for @dictionaryReviewsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} reviews'**
  String dictionaryReviewsCount(int count);

  /// No description provided for @dictionaryNextReviewDueNow.
  ///
  /// In en, this message translates to:
  /// **'Due now'**
  String get dictionaryNextReviewDueNow;

  /// No description provided for @dictionaryNextReviewInDays.
  ///
  /// In en, this message translates to:
  /// **'Next in {days}d'**
  String dictionaryNextReviewInDays(int days);

  /// No description provided for @dictionaryDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete word?'**
  String get dictionaryDeleteTitle;

  /// No description provided for @dictionaryDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'This removes \"{word}\" and its review history from your local dictionary.'**
  String dictionaryDeleteBody(String word);

  /// No description provided for @dictionaryEditWord.
  ///
  /// In en, this message translates to:
  /// **'Edit word'**
  String get dictionaryEditWord;

  /// No description provided for @dictionaryFormAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Word'**
  String get dictionaryFormAddTitle;

  /// No description provided for @dictionaryFormEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Word'**
  String get dictionaryFormEditTitle;

  /// No description provided for @dictionaryFormWordLabel.
  ///
  /// In en, this message translates to:
  /// **'Word or phrase'**
  String get dictionaryFormWordLabel;

  /// No description provided for @dictionaryFormWordRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a word'**
  String get dictionaryFormWordRequired;

  /// No description provided for @dictionaryFormDefinitionLabel.
  ///
  /// In en, this message translates to:
  /// **'Definition'**
  String get dictionaryFormDefinitionLabel;

  /// No description provided for @dictionaryFormDefinitionRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a definition'**
  String get dictionaryFormDefinitionRequired;

  /// No description provided for @dictionaryFormNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Personal note or translation (optional)'**
  String get dictionaryFormNoteLabel;

  /// No description provided for @dictionaryFormPosLabel.
  ///
  /// In en, this message translates to:
  /// **'Part of speech (optional)'**
  String get dictionaryFormPosLabel;

  /// No description provided for @dictionaryFormIpaLabel.
  ///
  /// In en, this message translates to:
  /// **'Pronunciation / IPA (optional)'**
  String get dictionaryFormIpaLabel;

  /// No description provided for @dictionaryFormExampleLabel.
  ///
  /// In en, this message translates to:
  /// **'Example sentence (optional)'**
  String get dictionaryFormExampleLabel;

  /// No description provided for @dictionaryDuplicateWordError.
  ///
  /// In en, this message translates to:
  /// **'Another saved entry already uses this word.'**
  String get dictionaryDuplicateWordError;

  /// No description provided for @dictionaryWordUpdatedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Word updated'**
  String get dictionaryWordUpdatedSnackbar;

  /// No description provided for @dictionaryWordAddedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Word added to dictionary'**
  String get dictionaryWordAddedSnackbar;

  /// No description provided for @vocabPracticeButton.
  ///
  /// In en, this message translates to:
  /// **'Practice Words'**
  String get vocabPracticeButton;

  /// No description provided for @vocabPracticeSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Practice Vocabulary'**
  String get vocabPracticeSetupTitle;

  /// No description provided for @vocabPracticeModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Practice Mode'**
  String get vocabPracticeModeLabel;

  /// No description provided for @vocabPracticeModeFlashcards.
  ///
  /// In en, this message translates to:
  /// **'Flashcards'**
  String get vocabPracticeModeFlashcards;

  /// No description provided for @vocabPracticeModeMultipleChoice.
  ///
  /// In en, this message translates to:
  /// **'Multiple Choice'**
  String get vocabPracticeModeMultipleChoice;

  /// No description provided for @vocabPracticeModeTypeIn.
  ///
  /// In en, this message translates to:
  /// **'Type-in Recall'**
  String get vocabPracticeModeTypeIn;

  /// No description provided for @vocabPracticeNeedMoreWords.
  ///
  /// In en, this message translates to:
  /// **'Save at least 2 words in this language for Multiple Choice.'**
  String get vocabPracticeNeedMoreWords;

  /// No description provided for @vocabPracticeScopeLabel.
  ///
  /// In en, this message translates to:
  /// **'Words to Include'**
  String get vocabPracticeScopeLabel;

  /// No description provided for @vocabPracticeScopeDue.
  ///
  /// In en, this message translates to:
  /// **'Due ({count})'**
  String vocabPracticeScopeDue(int count);

  /// No description provided for @vocabPracticeScopeAll.
  ///
  /// In en, this message translates to:
  /// **'All ({count})'**
  String vocabPracticeScopeAll(int count);

  /// No description provided for @vocabPracticeScopeFavorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites ({count})'**
  String vocabPracticeScopeFavorites(int count);

  /// No description provided for @vocabPracticeScopeLearning.
  ///
  /// In en, this message translates to:
  /// **'Learning ({count})'**
  String vocabPracticeScopeLearning(int count);

  /// No description provided for @vocabPracticeDirectionLabel.
  ///
  /// In en, this message translates to:
  /// **'Direction'**
  String get vocabPracticeDirectionLabel;

  /// No description provided for @vocabPracticeDirWordToDef.
  ///
  /// In en, this message translates to:
  /// **'Word to definition'**
  String get vocabPracticeDirWordToDef;

  /// No description provided for @vocabPracticeDirDefToWord.
  ///
  /// In en, this message translates to:
  /// **'Definition to word'**
  String get vocabPracticeDirDefToWord;

  /// No description provided for @vocabPracticeSessionSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Session Size'**
  String get vocabPracticeSessionSizeLabel;

  /// No description provided for @vocabPracticeSessionAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get vocabPracticeSessionAll;

  /// No description provided for @vocabPracticeStart.
  ///
  /// In en, this message translates to:
  /// **'Start Practice'**
  String get vocabPracticeStart;

  /// No description provided for @vocabPracticeShowAnswer.
  ///
  /// In en, this message translates to:
  /// **'Show Answer'**
  String get vocabPracticeShowAnswer;

  /// No description provided for @vocabPracticeTapToReveal.
  ///
  /// In en, this message translates to:
  /// **'Tap card to reveal answer'**
  String get vocabPracticeTapToReveal;

  /// No description provided for @vocabPracticeRatingAgain.
  ///
  /// In en, this message translates to:
  /// **'Again'**
  String get vocabPracticeRatingAgain;

  /// No description provided for @vocabPracticeRatingHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get vocabPracticeRatingHard;

  /// No description provided for @vocabPracticeRatingGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get vocabPracticeRatingGood;

  /// No description provided for @vocabPracticeRatingEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get vocabPracticeRatingEasy;

  /// No description provided for @vocabPracticeIntervalNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get vocabPracticeIntervalNow;

  /// No description provided for @vocabPracticeIntervalDays.
  ///
  /// In en, this message translates to:
  /// **'{days}d'**
  String vocabPracticeIntervalDays(int days);

  /// No description provided for @vocabPracticeTypeAnswerHint.
  ///
  /// In en, this message translates to:
  /// **'Type the word...'**
  String get vocabPracticeTypeAnswerHint;

  /// No description provided for @vocabPracticeRevealAnswer.
  ///
  /// In en, this message translates to:
  /// **'Reveal'**
  String get vocabPracticeRevealAnswer;

  /// No description provided for @vocabPracticeCorrectFeedback.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get vocabPracticeCorrectFeedback;

  /// No description provided for @vocabPracticeWrongFeedback.
  ///
  /// In en, this message translates to:
  /// **'Answer: {answer}'**
  String vocabPracticeWrongFeedback(String answer);

  /// No description provided for @vocabPracticeExitTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave practice?'**
  String get vocabPracticeExitTitle;

  /// No description provided for @vocabPracticeExitBody.
  ///
  /// In en, this message translates to:
  /// **'Reviews completed so far have already been saved.'**
  String get vocabPracticeExitBody;

  /// No description provided for @vocabPracticeSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Session Complete'**
  String get vocabPracticeSummaryTitle;

  /// No description provided for @vocabPracticeSummaryAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Accuracy'**
  String get vocabPracticeSummaryAccuracy;

  /// No description provided for @vocabPracticeSummaryReviewed.
  ///
  /// In en, this message translates to:
  /// **'Reviewed'**
  String get vocabPracticeSummaryReviewed;

  /// No description provided for @vocabPracticeMissedWords.
  ///
  /// In en, this message translates to:
  /// **'Words to Review'**
  String get vocabPracticeMissedWords;

  /// No description provided for @vocabPracticeAllCorrect.
  ///
  /// In en, this message translates to:
  /// **'Every word answered correctly in this session.'**
  String get vocabPracticeAllCorrect;

  /// No description provided for @vocabPracticePracticeMissed.
  ///
  /// In en, this message translates to:
  /// **'Practice Missed Words'**
  String get vocabPracticePracticeMissed;

  /// No description provided for @vocabPracticePracticeAgain.
  ///
  /// In en, this message translates to:
  /// **'Practice Again'**
  String get vocabPracticePracticeAgain;

  /// No description provided for @vocabPracticeBackToDictionary.
  ///
  /// In en, this message translates to:
  /// **'Back to Dictionary'**
  String get vocabPracticeBackToDictionary;

  /// No description provided for @vocabPracticeNoWordsForFilter.
  ///
  /// In en, this message translates to:
  /// **'No words match this practice selection.'**
  String get vocabPracticeNoWordsForFilter;

  /// No description provided for @vocabPracticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Vocabulary Practice'**
  String get vocabPracticeTitle;

  /// No description provided for @vocabPracticeRequeuedNotice.
  ///
  /// In en, this message translates to:
  /// **'Added back to the end of this session'**
  String get vocabPracticeRequeuedNotice;

  /// No description provided for @backupExportSuccessWithWords.
  ///
  /// In en, this message translates to:
  /// **'Backup exported ({texts} texts, {sessions} sessions, {words} words)'**
  String backupExportSuccessWithWords(int texts, int sessions, int words);

  /// No description provided for @backupImportSummaryWithWords.
  ///
  /// In en, this message translates to:
  /// **'Backup from {date}: {texts} texts, {sessions} completed sessions, and {words} dictionary words.'**
  String backupImportSummaryWithWords(
    String date,
    int texts,
    int sessions,
    int words,
  );

  /// No description provided for @backupImportSuccessWithWords.
  ///
  /// In en, this message translates to:
  /// **'Restored {texts} texts, {sessions} sessions, and {words} words'**
  String backupImportSuccessWithWords(int texts, int sessions, int words);

  /// No description provided for @onboardingOpenTutorial.
  ///
  /// In en, this message translates to:
  /// **'Interactive Tutorial'**
  String get onboardingOpenTutorial;

  /// No description provided for @settingsHelpSection.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get settingsHelpSection;

  /// No description provided for @settingsTutorialTitle.
  ///
  /// In en, this message translates to:
  /// **'Interactive Tutorial'**
  String get settingsTutorialTitle;

  /// No description provided for @settingsTutorialSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Revisit the guided walkthrough and practice demos'**
  String get settingsTutorialSubtitle;

  /// No description provided for @tutorialTitle.
  ///
  /// In en, this message translates to:
  /// **'Interactive Tutorial'**
  String get tutorialTitle;

  /// No description provided for @tutorialStepProgress.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String tutorialStepProgress(int current, int total);

  /// No description provided for @tutorialSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get tutorialSkip;

  /// No description provided for @tutorialBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get tutorialBack;

  /// No description provided for @tutorialNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get tutorialNext;

  /// No description provided for @tutorialDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get tutorialDone;

  /// No description provided for @tutorialBackToSetup.
  ///
  /// In en, this message translates to:
  /// **'Back to Setup'**
  String get tutorialBackToSetup;

  /// No description provided for @tutorialTryItLabel.
  ///
  /// In en, this message translates to:
  /// **'Try it here'**
  String get tutorialTryItLabel;

  /// No description provided for @tutorialResetDemo.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get tutorialResetDemo;

  /// No description provided for @tutorialIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to GapLingo'**
  String get tutorialIntroTitle;

  /// No description provided for @tutorialIntroBody.
  ///
  /// In en, this message translates to:
  /// **'GapLingo helps you learn English, French, German, and Czech from real texts using interactive exercises and spaced-repetition vocabulary review.'**
  String get tutorialIntroBody;

  /// No description provided for @tutorialIntroPointRealTexts.
  ///
  /// In en, this message translates to:
  /// **'Read and practice with built-in example stories, open-licensed articles, multi-chapter books, or your own pasted texts.'**
  String get tutorialIntroPointRealTexts;

  /// No description provided for @tutorialIntroPointExercises.
  ///
  /// In en, this message translates to:
  /// **'Train grammar and comprehension with gap-fill, word order, and sequence exercises matched to your CEFR level (A1 to C2).'**
  String get tutorialIntroPointExercises;

  /// No description provided for @tutorialIntroPointVocab.
  ///
  /// In en, this message translates to:
  /// **'Tap unfamiliar words while reading to look up definitions and save them for later vocabulary practice.'**
  String get tutorialIntroPointVocab;

  /// No description provided for @tutorialIntroPointOffline.
  ///
  /// In en, this message translates to:
  /// **'Works offline and keeps your library, dictionary, and progress privately on your device.'**
  String get tutorialIntroPointOffline;

  /// No description provided for @tutorialStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Explore the main menu'**
  String get tutorialStep1Title;

  /// No description provided for @tutorialStep1Body.
  ///
  /// In en, this message translates to:
  /// **'Tap any tab below to see what you can do in Library, Discover, Dictionary, Progress, and Settings.'**
  String get tutorialStep1Body;

  /// No description provided for @tutorialWorkflowLibraryDesc.
  ///
  /// In en, this message translates to:
  /// **'Open your saved texts and exercises. Several example texts are already included so you can start right away.'**
  String get tutorialWorkflowLibraryDesc;

  /// No description provided for @tutorialWorkflowDiscoverDesc.
  ///
  /// In en, this message translates to:
  /// **'Find and download new articles and multi-chapter books from Wikipedia, Wikisource, Klexikon, Vikidia, and Global Voices, or import from a URL.'**
  String get tutorialWorkflowDiscoverDesc;

  /// No description provided for @tutorialWorkflowDictionaryDesc.
  ///
  /// In en, this message translates to:
  /// **'Store vocabulary words from your reading and practice them with flashcards, multiple choice, and type-in review.'**
  String get tutorialWorkflowDictionaryDesc;

  /// No description provided for @tutorialWorkflowProgressDesc.
  ///
  /// In en, this message translates to:
  /// **'Track your exercise accuracy, completed sessions, and learning streaks over time.'**
  String get tutorialWorkflowProgressDesc;

  /// No description provided for @tutorialWorkflowSettingsDesc.
  ///
  /// In en, this message translates to:
  /// **'Change languages, CEFR level, reading theme, exercise mode, JSON backups, or reopen this tutorial anytime.'**
  String get tutorialWorkflowSettingsDesc;

  /// No description provided for @tutorialStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Find and organize texts'**
  String get tutorialStep2Title;

  /// No description provided for @tutorialStep2Body.
  ///
  /// In en, this message translates to:
  /// **'Filter your Library by CEFR level, group multi-chapter books into Collections, or fetch articles from Discover and public URLs.'**
  String get tutorialStep2Body;

  /// No description provided for @tutorialSampleStarterTitle.
  ///
  /// In en, this message translates to:
  /// **'Starter Story'**
  String get tutorialSampleStarterTitle;

  /// No description provided for @tutorialSampleStarterMeta.
  ///
  /// In en, this message translates to:
  /// **'Built-in offline text'**
  String get tutorialSampleStarterMeta;

  /// No description provided for @tutorialSampleCollectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Classic Fables Collection'**
  String get tutorialSampleCollectionTitle;

  /// No description provided for @tutorialSampleCollectionMeta.
  ///
  /// In en, this message translates to:
  /// **'Wikisource book with chapters'**
  String get tutorialSampleCollectionMeta;

  /// No description provided for @tutorialSamplePastedTitle.
  ///
  /// In en, this message translates to:
  /// **'Imported News Article'**
  String get tutorialSamplePastedTitle;

  /// No description provided for @tutorialSamplePastedMeta.
  ///
  /// In en, this message translates to:
  /// **'Pasted or fetched from URL'**
  String get tutorialSamplePastedMeta;

  /// No description provided for @tutorialStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Practice with interactive exercises'**
  String get tutorialStep3Title;

  /// No description provided for @tutorialStep3Body.
  ///
  /// In en, this message translates to:
  /// **'Try a short gap-fill demo below. Use Hint when you need a clue, or toggle Original to check the full sentence.'**
  String get tutorialStep3Body;

  /// No description provided for @tutorialExerciseTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try another option or tap Hint.'**
  String get tutorialExerciseTryAgain;

  /// No description provided for @tutorialExerciseSolved.
  ///
  /// In en, this message translates to:
  /// **'All gaps solved.'**
  String get tutorialExerciseSolved;

  /// No description provided for @tutorialExerciseOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get tutorialExerciseOriginal;

  /// No description provided for @tutorialStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Review saved vocabulary'**
  String get tutorialStep4Title;

  /// No description provided for @tutorialStep4Body.
  ///
  /// In en, this message translates to:
  /// **'Words you save while reading become review cards. Reveal the meaning and rate how well you knew it to schedule the next review.'**
  String get tutorialStep4Body;

  /// No description provided for @tutorialVocabScheduledFeedback.
  ///
  /// In en, this message translates to:
  /// **'Sample next review: {interval}'**
  String tutorialVocabScheduledFeedback(String interval);

  /// No description provided for @tutorialStep5Title.
  ///
  /// In en, this message translates to:
  /// **'Ready to start'**
  String get tutorialStep5Title;

  /// No description provided for @tutorialStep5Body.
  ///
  /// In en, this message translates to:
  /// **'Everything stays on your device by default. You can always customize exercise modes, themes, and backups in Settings.'**
  String get tutorialStep5Body;

  /// No description provided for @tutorialSummaryProgress.
  ///
  /// In en, this message translates to:
  /// **'Track accuracy, completed sessions, and streaks in Progress.'**
  String get tutorialSummaryProgress;

  /// No description provided for @tutorialSummaryShare.
  ///
  /// In en, this message translates to:
  /// **'Share exercises or collections via link or GitHub Gist.'**
  String get tutorialSummaryShare;

  /// No description provided for @tutorialSummaryBackup.
  ///
  /// In en, this message translates to:
  /// **'Export and import full JSON backups anytime in Settings.'**
  String get tutorialSummaryBackup;

  /// No description provided for @tutorialSummaryReopen.
  ///
  /// In en, this message translates to:
  /// **'Reopen this tutorial anytime under Help in Settings.'**
  String get tutorialSummaryReopen;

  /// No description provided for @readerContinueExercise.
  ///
  /// In en, this message translates to:
  /// **'Continue Exercise'**
  String get readerContinueExercise;

  /// No description provided for @readerChooseExercise.
  ///
  /// In en, this message translates to:
  /// **'Choose Exercise'**
  String get readerChooseExercise;

  /// No description provided for @readerInProgressBanner.
  ///
  /// In en, this message translates to:
  /// **'In progress: {type} · {done}/{total}'**
  String readerInProgressBanner(String type, int done, int total);

  /// No description provided for @pickerStartOver.
  ///
  /// In en, this message translates to:
  /// **'Start Over'**
  String get pickerStartOver;

  /// No description provided for @progressInProgress.
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get progressInProgress;

  /// No description provided for @progressContinueSession.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get progressContinueSession;

  /// No description provided for @progressDiscardSession.
  ///
  /// In en, this message translates to:
  /// **'Discard session'**
  String get progressDiscardSession;

  /// No description provided for @progressDiscardSessionTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard unfinished exercise?'**
  String get progressDiscardSessionTitle;

  /// No description provided for @progressDiscardSessionBody.
  ///
  /// In en, this message translates to:
  /// **'Your saved progress for this session will be removed.'**
  String get progressDiscardSessionBody;

  /// No description provided for @progressDiscardConfirm.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get progressDiscardConfirm;

  /// No description provided for @exerciseInsufficientItemsPart.
  ///
  /// In en, this message translates to:
  /// **'Not enough matching items in this part for {exercise}.'**
  String exerciseInsufficientItemsPart(String exercise);

  /// No description provided for @exerciseInsufficientItemsText.
  ///
  /// In en, this message translates to:
  /// **'Not enough matching items in this text for {exercise}.'**
  String exerciseInsufficientItemsText(String exercise);

  /// No description provided for @exerciseNeedsMoreParagraphsPart.
  ///
  /// In en, this message translates to:
  /// **'This part needs at least 2 paragraphs for {exercise}.'**
  String exerciseNeedsMoreParagraphsPart(String exercise);

  /// No description provided for @exerciseNeedsMoreParagraphsText.
  ///
  /// In en, this message translates to:
  /// **'This text needs at least 2 paragraphs for {exercise}.'**
  String exerciseNeedsMoreParagraphsText(String exercise);

  /// No description provided for @exerciseNeedsMoreSentencesPart.
  ///
  /// In en, this message translates to:
  /// **'This part needs at least 2 sentences for {exercise}.'**
  String exerciseNeedsMoreSentencesPart(String exercise);

  /// No description provided for @exerciseNeedsMoreSentencesText.
  ///
  /// In en, this message translates to:
  /// **'This text needs at least 2 sentences for {exercise}.'**
  String exerciseNeedsMoreSentencesText(String exercise);

  /// No description provided for @exerciseInsufficientContinuePartHint.
  ///
  /// In en, this message translates to:
  /// **'You can continue reading this part below and practice other parts of the text.'**
  String get exerciseInsufficientContinuePartHint;

  /// No description provided for @exerciseInsufficientContinueTextHint.
  ///
  /// In en, this message translates to:
  /// **'You can continue reading the text below or try a different exercise.'**
  String get exerciseInsufficientContinueTextHint;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['cs', 'de', 'en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'cs':
      return AppLocalizationsCs();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
