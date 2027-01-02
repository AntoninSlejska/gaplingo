// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'GapLingo';

  @override
  String get navLibrary => 'Bibliothèque';

  @override
  String get navDiscover => 'Découvrir';

  @override
  String get navProgress => 'Progrès';

  @override
  String get navSettings => 'Paramètres';

  @override
  String get onboardingTitle => 'Apprenez avec de vrais textes';

  @override
  String get onboardingSubtitle =>
      'Transformez des articles, des histoires et des fables en exercices interactifs, entièrement hors ligne.';

  @override
  String get onboardingUiLanguage => 'Langue de l\'interface';

  @override
  String get onboardingTargetLanguage => 'Langue à pratiquer';

  @override
  String get onboardingCefrLevel => 'Votre niveau actuel';

  @override
  String get onboardingExerciseMode => 'Mode d\'exercices';

  @override
  String get exerciseModeSimple => 'Simple';

  @override
  String get exerciseModeAdvanced => 'Avancé';

  @override
  String get exerciseModeSimpleDesc =>
      '4 exercices essentiels : Articles, Prépositions, Mots manquants, Ordre des mots';

  @override
  String get exerciseModeAdvancedDesc =>
      'Les 9 exercices, personnalisables dans les Paramètres';

  @override
  String get onboardingGetStarted => 'Commencer';

  @override
  String get cefrAll => 'Tous';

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
  String get librarySearchHint => 'Rechercher un titre ou un texte...';

  @override
  String get libraryFavoritesOnly => 'Favoris';

  @override
  String get favoriteAddTooltip => 'Ajouter aux favoris';

  @override
  String get favoriteRemoveTooltip => 'Retirer des favoris';

  @override
  String get libraryEmptyTitle => 'Aucun texte ne correspond à votre filtre';

  @override
  String get libraryEmptyBody =>
      'Essayez un autre niveau CECRL, effacez la recherche ou collez votre propre texte.';

  @override
  String get libraryAddText => 'Coller un texte';

  @override
  String libraryWordCount(int count) {
    return '$count mots';
  }

  @override
  String libraryReadMinutes(int minutes) {
    return '$minutes min de lecture';
  }

  @override
  String libraryBestScore(int percent) {
    return 'Meilleur $percent %';
  }

  @override
  String get importTitle => 'Coller votre propre texte';

  @override
  String get importTitleField => 'Titre';

  @override
  String get importLanguageField => 'Langue du texte';

  @override
  String get importTitleRequired => 'Veuillez saisir un titre';

  @override
  String get importBodyField => 'Contenu du texte';

  @override
  String importBodyHint(String language) {
    return 'Collez ou écrivez un texte en $language (au moins 40 caractères)...';
  }

  @override
  String get importBodyTooShort => 'Veuillez saisir au moins 40 caractères';

  @override
  String get importSourceField => 'Source (facultatif)';

  @override
  String get importUrlField => 'URL source (facultatif)';

  @override
  String get importEstimatedLevel => 'Niveau CECRL estimé';

  @override
  String get importSaveButton => 'Enregistrer dans la bibliothèque';

  @override
  String get importSavedSuccess => 'Texte enregistré dans la bibliothèque';

  @override
  String get readerPracticeButton => 'S\'exercer sur ce texte';

  @override
  String get readerTypography => 'Style de lecture';

  @override
  String get readerFontSize => 'Taille du texte';

  @override
  String get readerTheme => 'Thème';

  @override
  String get readerThemeSystem => 'Système';

  @override
  String get readerThemeLight => 'Clair';

  @override
  String get readerThemeSepia => 'Sépia';

  @override
  String get readerThemeDark => 'Sombre';

  @override
  String get readerHighlightLabel => 'Surlignage d\'étude :';

  @override
  String get readerHighlightOff => 'Désactivé';

  @override
  String get readerHighlightArticles => 'Articles';

  @override
  String get readerHighlightPrepositions => 'Prépositions';

  @override
  String get readerHighlightConjunctions => 'Conjonctions';

  @override
  String get readerHighlightAuxiliaries => 'Auxiliaires';

  @override
  String get readerTestHighlighted => 'Tester les mots surlignés';

  @override
  String readerSourceAttribution(String source, String license) {
    return 'Source : $source ($license)';
  }

  @override
  String get pickerTitle => 'Choisir un exercice';

  @override
  String get pickerExerciseArticles => 'Articles à compléter';

  @override
  String get pickerExerciseArticlesDesc =>
      'Complétez les articles manquants en contexte';

  @override
  String get pickerExercisePrepositions => 'Prépositions à compléter';

  @override
  String get pickerExercisePrepositionsDesc =>
      'Pratiquez les prépositions dans de vraies phrases';

  @override
  String get pickerExerciseConjunctions => 'Conjonctions et connecteurs';

  @override
  String get pickerExerciseConjunctionsDesc =>
      'Reliez les propositions avec le bon mot de liaison';

  @override
  String get pickerExerciseAuxiliaries => 'Auxiliaires et modaux';

  @override
  String get pickerExerciseAuxiliariesDesc =>
      'Pratiquez les temps composés, le passif et les modaux';

  @override
  String get pickerExerciseMissingWords => 'Mots manquants';

  @override
  String get pickerExerciseMissingWordsDesc =>
      'Replacez le vocabulaire clé dans le texte';

  @override
  String get pickerExerciseCTest => 'Test C (terminaisons)';

  @override
  String get pickerExerciseCTestDesc =>
      'Complétez la seconde moitié des mots en contexte';

  @override
  String get pickerExerciseParagraphOrder => 'Ordre des paragraphes';

  @override
  String get pickerExerciseParagraphOrderDesc =>
      'Remettez les paragraphes dans le bon ordre';

  @override
  String get pickerExerciseSentenceOrder => 'Ordre des phrases';

  @override
  String get pickerExerciseSentenceOrderDesc =>
      'Remettez les phrases dans le bon ordre';

  @override
  String get pickerExerciseWordOrder => 'Ordre des mots';

  @override
  String get pickerExerciseWordOrderDesc =>
      'Reconstruisez chaque phrase mot par mot';

  @override
  String pickerItemsCount(int count) {
    return '$count éléments';
  }

  @override
  String get pickerNeedsMoreParagraphs => 'Requiert au moins 2 paragraphes';

  @override
  String get pickerNeedsMoreSentences => 'Requiert au moins 2 phrases';

  @override
  String get pickerNotEnoughItems =>
      'Pas assez d\'éléments correspondants dans ce texte';

  @override
  String get pickerInputMode => 'Mode de réponse';

  @override
  String get pickerModeMultipleChoice => 'Facile (choix)';

  @override
  String get pickerModeWordBank => 'Moyen (banque)';

  @override
  String get pickerModeTypeIn => 'Difficile (saisie)';

  @override
  String get pickerDensity => 'Densité des trous';

  @override
  String get pickerDensityLight => 'Légère';

  @override
  String get pickerDensityStandard => 'Standard';

  @override
  String get pickerDensityFull => 'Complète';

  @override
  String get pickerInstantFeedback => 'Correction immédiate';

  @override
  String get pickerCaseSensitive => 'Respecter la casse';

  @override
  String get pickerStartExercise => 'Démarrer l\'exercice';

  @override
  String exerciseProgress(int done, int total) {
    return '$done / $total';
  }

  @override
  String get exerciseShowOriginal => 'Original';

  @override
  String get exerciseShowTest => 'Exercice';

  @override
  String get exerciseHint => 'Indice';

  @override
  String get exerciseReveal => 'Révéler';

  @override
  String get exerciseCheck => 'Vérifier';

  @override
  String get exerciseFinish => 'Terminer';

  @override
  String get exerciseNext => 'Suivant';

  @override
  String get exercisePrev => 'Préc.';

  @override
  String get exerciseTypeAnswerHint => 'Saisissez le mot manquant...';

  @override
  String get exerciseTypeEndingHint => 'Saisissez la fin du mot...';

  @override
  String get exerciseTapBlankHint => 'Touchez une case pour commencer';

  @override
  String get exerciseWordBankEmpty => 'Tous les mots sont placés.';

  @override
  String get exerciseParagraphInstruction =>
      'Faites glisser les paragraphes ou utilisez les flèches pour les remettre dans l\'ordre.';

  @override
  String get exerciseParagraphPerfect =>
      'Tous les paragraphes sont dans le bon ordre.';

  @override
  String exerciseParagraphWrongCount(int wrong, int total) {
    return '$wrong paragraphe(s) sur $total ne sont pas à leur place.';
  }

  @override
  String get exerciseSentenceOrderInstruction =>
      'Faites glisser les phrases ou utilisez les flèches pour les remettre dans l\'ordre.';

  @override
  String get exerciseSentenceOrderPerfect =>
      'Toutes les phrases sont dans le bon ordre.';

  @override
  String exerciseSentenceOrderWrongCount(int wrong, int total) {
    return '$wrong phrase(s) sur $total ne sont pas à leur place.';
  }

  @override
  String exerciseSentenceProgress(int current, int total) {
    return 'Phrase $current sur $total';
  }

  @override
  String get exerciseSentenceInstruction =>
      'Touchez les mots ci-dessous pour remplir les cases, ou faites-les glisser pour les déplacer :';

  @override
  String get exerciseExitTitle => 'Quitter l\'exercice ?';

  @override
  String get exerciseExitBody =>
      'Votre progression actuelle sera enregistrée pour que vous puissiez reprendre plus tard.';

  @override
  String get exerciseExitLeave => 'Quitter';

  @override
  String get exerciseExitStay => 'Continuer';

  @override
  String get resultsTitle => 'Résultats de l\'exercice';

  @override
  String get resultsFirstTry => 'Réussite au 1er essai';

  @override
  String get resultsFinalScore => 'Score final';

  @override
  String get resultsDuration => 'Durée';

  @override
  String get resultsHintsUsed => 'Indices utilisés';

  @override
  String get resultsMistakesTitle => 'Revoir les erreurs';

  @override
  String get resultsNoMistakes => 'Parfait. Aucune erreur sur cette session.';

  @override
  String resultsYourAnswer(String answer) {
    return 'Votre réponse : $answer';
  }

  @override
  String resultsCorrectAnswer(String answer) {
    return 'Réponse attendue : $answer';
  }

  @override
  String get resultsEmptyAnswer => '(vide)';

  @override
  String resultsAttemptsCount(int count) {
    return 'Résolu en $count essais';
  }

  @override
  String get resultsRetry => 'Recommencer';

  @override
  String get resultsTryAnother => 'Autre exercice';

  @override
  String get resultsBackToLibrary => 'Retour à la bibliothèque';

  @override
  String resultsContinuePart(int next, int total) {
    return 'Continuer vers la partie $next sur $total';
  }

  @override
  String resultsReadNextPart(int next) {
    return 'Lire la partie $next';
  }

  @override
  String partIndicator(int current, int total) {
    return 'Partie $current sur $total';
  }

  @override
  String discoverPartsSummary(int paragraphs, int parts) {
    return '$paragraphs paragraphes · $parts parties';
  }

  @override
  String get discoverTitle => 'Découvrir des textes libres';

  @override
  String discoverSubtitle(String language) {
    return 'Parcourez des articles sous licence libre en $language et enregistrez-les pour vous exercer hors ligne.';
  }

  @override
  String discoverSearchHint(String source) {
    return 'Rechercher sur $source...';
  }

  @override
  String get discoverRefresh => 'Charger de nouveaux articles';

  @override
  String get discoverSavedBadge => 'Enregistré';

  @override
  String get discoverOpenInReader => 'Ouvrir dans le lecteur';

  @override
  String get discoverEmptyTitle => 'Aucun article correspondant';

  @override
  String get discoverEmptyBody =>
      'Essayez un autre mot-clé ou actualisez pour charger des articles aléatoires.';

  @override
  String get discoverErrorBody =>
      'Impossible de charger les articles pour le moment. Vérifiez votre connexion Internet et réessayez.';

  @override
  String get discoverRetry => 'Réessayer';

  @override
  String get discoverLoadingArticle => 'Chargement de l\'article...';

  @override
  String discoverExcerptLabel(int words) {
    return 'Extrait ($words m)';
  }

  @override
  String discoverFullTextLabel(int words) {
    return 'Complet ($words m)';
  }

  @override
  String get discoverSaveOffline => 'Enregistrer hors ligne';

  @override
  String get discoverSaveAndRead => 'Enregistrer et lire';

  @override
  String get discoverSavedSnackbar =>
      'Enregistré dans votre bibliothèque hors ligne';

  @override
  String get discoverPasteCta => 'Coller un texte';

  @override
  String get progressTitle => 'Vos progrès';

  @override
  String get progressTestsCompleted => 'Tests terminés';

  @override
  String get progressAvgAccuracy => 'Précision moyenne';

  @override
  String get progressStreakDays => 'Jours consécutifs';

  @override
  String get progressTextsPracticed => 'Textes pratiqués';

  @override
  String get progressByExercise => 'Précision par type d\'exercice';

  @override
  String get progressByLevel => 'Précision par niveau CECRL';

  @override
  String get progressRecentSessions => 'Sessions récentes';

  @override
  String get progressEmpty =>
      'Terminez votre premier exercice pour voir vos statistiques et votre historique ici.';

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get settingsUiLanguage => 'Langue de l\'interface';

  @override
  String get settingsTargetLanguage => 'Langue d\'apprentissage par défaut';

  @override
  String get settingsCefrLevel => 'Niveau CECRL par défaut';

  @override
  String get settingsParagraphsPerPart => 'Paragraphes par partie';

  @override
  String get settingsParagraphsAll => 'Tous (sans découpage)';

  @override
  String get settingsReadingTheme => 'Thème de lecture';

  @override
  String get settingsFontSize => 'Taille de police par défaut';

  @override
  String get settingsFontSizeDescription =>
      'S\'applique aux textes de lecture et aux exercices.';

  @override
  String get settingsFontSizePreviewLabel => 'Aperçu';

  @override
  String get settingsFontSizePreviewText =>
      'Lire de courts textes chaque jour aide le nouveau vocabulaire à devenir naturel en contexte.';

  @override
  String get settingsLanguagePacks => 'Packs de langues installés';

  @override
  String settingsLanguagePacksSubtitle(int count, String codes) {
    return '$count packs chargés ($codes)';
  }

  @override
  String get settingsAbout => 'À propos et licences open source';

  @override
  String settingsVersion(String version) {
    return 'GapLingo $version (licence MIT)';
  }

  @override
  String get settingsCurrentVersion => 'Version installée';

  @override
  String get settingsLatestRelease => 'Dernière version';

  @override
  String get settingsLatestReleaseChecking =>
      'Vérification des versions GitHub…';

  @override
  String settingsLatestReleaseUpToDate(String version) {
    return '$version · À jour';
  }

  @override
  String settingsLatestReleaseUpdateAvailable(String version) {
    return '$version · Mise à jour disponible';
  }

  @override
  String get settingsLatestReleaseUnavailable =>
      'Indisponible hors ligne · Touchez pour ouvrir GitHub Releases';

  @override
  String get settingsLatestReleaseRefresh => 'Vérifier la dernière version';

  @override
  String get settingsRepository => 'Code source (GitHub)';

  @override
  String get settingsRepositorySubtitle => 'github.com/AntoninSlejska/gaplingo';

  @override
  String get settingsReportIssue =>
      'Signaler un problème ou proposer une amélioration';

  @override
  String get settingsReportIssueSubtitle =>
      'Ouvrir GitHub Issues pour les bugs et idées';

  @override
  String get settingsPrivacyPolicy => 'Politique de confidentialité';

  @override
  String get settingsPrivacyPolicySubtitle =>
      'slejska.eu/gaplingo/privacy.html';

  @override
  String get settingsExerciseSection => 'Exercices';

  @override
  String get settingsExerciseMode => 'Mode d\'exercices';

  @override
  String get settingsAvailableExercises => 'Exercices disponibles';

  @override
  String get settingsAvailableExercisesHint =>
      'Sélectionnez au moins un type d\'exercice';

  @override
  String get cancel => 'Annuler';

  @override
  String get save => 'Enregistrer';

  @override
  String get delete => 'Supprimer';

  @override
  String get readerTapWordHint =>
      'Touchez un mot pour voir sa définition Wiktionary';

  @override
  String get dictionaryLoading => 'Recherche de la définition…';

  @override
  String dictionaryNotFound(String word) {
    return 'Aucune définition Wiktionary trouvée pour \"$word\".';
  }

  @override
  String get dictionaryError =>
      'Impossible de charger la définition depuis Wiktionary.';

  @override
  String get dictionaryRetry => 'Réessayer';

  @override
  String get dictionaryBack => 'Retour';

  @override
  String get dictionaryOpenWiktionary => 'Ouvrir sur Wiktionary';

  @override
  String get dictionaryAttribution =>
      'Définitions issues de Wiktionary (CC BY-SA 4.0)';

  @override
  String get sourceOpenLink => 'Ouvrir le lien source';

  @override
  String get sourceCopyLink => 'Copier le lien source';

  @override
  String get sourceLinkCopied => 'Lien source copié dans le presse-papiers';

  @override
  String get readerEditText => 'Modifier le texte';

  @override
  String get readerDeleteText => 'Supprimer le texte';

  @override
  String get editTextTitle => 'Modifier le texte';

  @override
  String get editTextSaveButton => 'Enregistrer les modifications';

  @override
  String get editTextSaved => 'Texte mis à jour';

  @override
  String get editTextRecalculateLevel => 'Estimer le CECRL';

  @override
  String get editTextDuplicateUrl =>
      'Un autre texte dans cette langue utilise déjà cette URL.';

  @override
  String get importFromUrlTitle => 'Importer depuis une URL';

  @override
  String get importFromUrlHint => 'https://example.org/article...';

  @override
  String get importFetchButton => 'Importer';

  @override
  String get importFetching => 'Récupération de l\'article…';

  @override
  String get importFetchSuccess => 'Article chargé dans le formulaire';

  @override
  String get importFetchError =>
      'Impossible de récupérer un article à cette URL.';

  @override
  String get importInvalidUrl =>
      'Saisissez une URL http:// ou https:// valide.';

  @override
  String get importLegalDisclaimer =>
      'Les textes importés sont stockés localement sur votre appareil pour votre étude personnelle uniquement. Seules les pages publiques sont prises en charge. Veuillez respecter le droit d\'auteur et les licences des sources.';

  @override
  String get importPrivateUrlBlocked =>
      'Les adresses locales et privées sont bloquées par sécurité.';

  @override
  String get importPaywallOrLoginError =>
      'Cette page semble nécessiter une connexion ou un abonnement. GapLingo importe uniquement les pages publiques.';

  @override
  String get importCorsBlockedError =>
      'Ce site bloque les requêtes directes du navigateur. Utilisez le bookmarklet ou copiez-collez le texte ci-dessous.';

  @override
  String get importUnsupportedContentError =>
      'Cette URL n\'a pas renvoyé une page HTML ou texte brut prise en charge.';

  @override
  String get importResponseTooLargeError =>
      'Cette page est trop volumineuse pour être importée (limite : 10 Mo).';

  @override
  String get importEmptyContentError =>
      'Impossible de trouver assez de texte lisible sur cette page.';

  @override
  String get importDuplicateUrlError =>
      'Un texte provenant de cette URL est déjà enregistré dans votre bibliothèque.';

  @override
  String get importBookmarkletButton => 'Bookmarklet';

  @override
  String get importBookmarkletTitle => 'Bookmarklet web';

  @override
  String get importBookmarkletDescription =>
      'Envoyez le texte de l\'onglet actif directement vers GapLingo sur cet appareil via le fragment d\'URL.';

  @override
  String get importBookmarkletSteps =>
      '1. Copiez le code ci-dessous.\n2. Créez un nouveau favori dans votre navigateur et collez le code dans son champ URL.\n3. Ouvrez un article public (sélectionnez du texte si vous le souhaitez) puis cliquez sur le favori.';

  @override
  String get importBookmarkletCopy => 'Copier le bookmarklet';

  @override
  String get importBookmarkletCopied =>
      'Code du bookmarklet copié dans le presse-papiers';

  @override
  String get importBookmarkletInvalid =>
      'Impossible de lire les données importées par le bookmarklet.';

  @override
  String get importPasteClipboardButton => 'Coller du presse-papiers';

  @override
  String get importClipboardPastedText =>
      'Texte collé depuis le presse-papiers';

  @override
  String get importClipboardEmpty =>
      'Le presse-papiers est vide. Copiez d\'abord une URL ou un texte.';

  @override
  String get importClipboardTooShort =>
      'Copiez une URL valide ou au moins 40 caractères de texte.';

  @override
  String get importCorsBlockedMobileError =>
      'Ce site bloque les requêtes directes du navigateur. Copiez le texte de l\'article puis touchez Coller du presse-papiers, ou utilisez le raccourci de partage.';

  @override
  String get importIosShortcutButton => 'Raccourci iPhone';

  @override
  String get importIosShortcutTitle => 'Raccourci Envoyer vers GapLingo';

  @override
  String get importIosShortcutDescription =>
      'Importez des articles depuis Safari via le menu Partager d\'iOS sans bookmarklet.';

  @override
  String get importIosShortcutInstall => 'Installer le raccourci Apple';

  @override
  String get importIosShortcutSteps =>
      '1. Ouvrez Raccourcis et créez un raccourci avec Afficher dans la feuille de partage activé pour les pages web Safari et les URL.\n2. Ajoutez Encoder l\'URL avec l\'entrée du raccourci.\n3. Ajoutez Ouvrir les URL avec le modèle ci-dessous suivi de l\'URL encodée.';

  @override
  String get importIosShortcutCopyTemplate =>
      'Copier le modèle d\'URL d\'import';

  @override
  String get importIosShortcutTemplateCopied =>
      'Modèle d\'URL d\'import copié dans le presse-papiers';

  @override
  String get importAndroidPwaShareButton => 'Partager depuis Chrome';

  @override
  String get importAndroidPwaShareTitle =>
      'Partager depuis un navigateur Android';

  @override
  String get importAndroidPwaShareDescription =>
      'Installez GapLingo sur l\'écran d\'accueil pour envoyer des articles en un geste depuis Chrome.';

  @override
  String get importAndroidPwaShareSteps =>
      '1. Ouvrez le menu de Chrome et touchez Ajouter à l\'écran d\'accueil ou Installer l\'application.\n2. Ouvrez un article public puis touchez Partager -> GapLingo.\n3. Vous pouvez aussi copier le texte et toucher Coller du presse-papiers ci-dessus.';

  @override
  String get importAndroidNativeShareButton => 'Partager depuis une appli';

  @override
  String get importAndroidNativeShareTitle =>
      'Importer depuis n\'importe quelle application Android';

  @override
  String get importAndroidNativeShareDescription =>
      'Envoyez des articles complets ou des passages sélectionnés directement dans GapLingo sans bookmarklet.';

  @override
  String get importAndroidNativeShareSteps =>
      '1. Dans votre navigateur, touchez Partager -> GapLingo pour importer automatiquement l\'URL d\'un article.\n2. Dans n\'importe quelle application, sélectionnez un paragraphe et touchez GapLingo dans le menu de sélection.';

  @override
  String get settingsBackupSection => 'Sauvegarde et restauration';

  @override
  String get settingsExportBackup => 'Exporter une sauvegarde (.json)';

  @override
  String get settingsExportSubtitle =>
      'Enregistrer les textes, paramètres et l\'historique';

  @override
  String get settingsImportBackup => 'Importer une sauvegarde (.json)';

  @override
  String get settingsImportSubtitle =>
      'Restaurer ou fusionner un fichier de sauvegarde';

  @override
  String backupExportSuccess(int texts, int sessions) {
    return 'Sauvegarde exportée ($texts textes, $sessions sessions)';
  }

  @override
  String backupExportedToPath(String path) {
    return 'Sauvegarde enregistrée dans $path';
  }

  @override
  String get backupImportTitle => 'Importer une sauvegarde';

  @override
  String backupImportSummary(String date, int texts, int sessions) {
    return 'Sauvegarde du $date : $texts textes et $sessions sessions terminées.';
  }

  @override
  String get backupImportMerge => 'Fusionner';

  @override
  String get backupImportReplace => 'Tout remplacer';

  @override
  String backupImportSuccess(int texts, int sessions) {
    return '$texts textes et $sessions sessions restaurés';
  }

  @override
  String get backupImportInvalid =>
      'Fichier de sauvegarde GapLingo invalide ou non pris en charge.';

  @override
  String get collectionsSectionTitle => 'Collections';

  @override
  String get collectionNewButton => 'Nouvelle collection';

  @override
  String get collectionCreateTitle => 'Créer une collection';

  @override
  String get collectionEditTitle => 'Modifier la collection';

  @override
  String get collectionNameField => 'Titre de la collection';

  @override
  String get collectionDescriptionField => 'Description (facultatif)';

  @override
  String get collectionCreated => 'Collection créée';

  @override
  String get collectionUpdated => 'Collection mise à jour';

  @override
  String get collectionDeleteTitle => 'Supprimer la collection ?';

  @override
  String get collectionDeleteAction => 'Supprimer la collection';

  @override
  String get collectionDeleteBody =>
      'Cette action supprime la collection ainsi que ses chapitres téléchargés et son historique d\'exercices.';

  @override
  String collectionChapterCount(int count) {
    return '$count chapitres';
  }

  @override
  String collectionProgressSummary(int downloaded, int total, int practiced) {
    return '$downloaded sur $total téléchargés · $practiced pratiqués';
  }

  @override
  String collectionBookDetected(int count) {
    return 'Livre / Collection · $count chapitres';
  }

  @override
  String get collectionSaveButton => 'Enregistrer en collection';

  @override
  String get collectionSavedSnackbar => 'Collection enregistrée';

  @override
  String collectionChaptersTab(int count) {
    return 'Chapitres ($count)';
  }

  @override
  String get collectionOverviewTab => 'Aperçu';

  @override
  String get collectionDownloadAll => 'Tout télécharger';

  @override
  String collectionDownloadingProgress(int done, int total) {
    return 'Téléchargement $done / $total…';
  }

  @override
  String get collectionDownloadChapter => 'Touchez pour télécharger';

  @override
  String get collectionDownloadError =>
      'Impossible de télécharger le chapitre.';

  @override
  String get collectionAddText => 'Ajouter un texte';

  @override
  String get collectionAddExistingText => 'Ajouter un texte existant';

  @override
  String get collectionNoStandaloneTexts =>
      'Aucun autre texte indépendant pour cette langue dans la bibliothèque.';

  @override
  String get collectionEmptyChapters =>
      'Aucun chapitre pour le moment. Ajoutez des textes existants ou créez un nouveau chapitre ci-dessous.';

  @override
  String get collectionRemoveChapter => 'Retirer de la collection';

  @override
  String collectionBreadcrumb(String title, int current, int total) {
    return '$title · Chapitre $current sur $total';
  }

  @override
  String collectionNextChapter(String title) {
    return 'Chapitre suivant : $title';
  }

  @override
  String get collectionPrevChapter => 'Chapitre précédent';

  @override
  String importAsCollectionButton(int count) {
    return 'Importer comme collection ($count chapitres)';
  }

  @override
  String get deleteTextTitle => 'Supprimer le texte ?';

  @override
  String get deleteTextBody =>
      'Cette action supprime le texte et son historique d\'exercices de votre appareil.';

  @override
  String get discoverCollectionBadge => 'Collection';

  @override
  String discoverCollectionChaptersBadge(int count) {
    return 'Collection · $count chapitres';
  }

  @override
  String get discoverLoadMore => 'Charger plus de textes';

  @override
  String get discoverLoadingMore => 'Chargement…';

  @override
  String get discoverNoMoreTexts => 'Aucun autre texte disponible';

  @override
  String get collectionSettingsTitle => 'Paramètres d\'exercice';

  @override
  String get collectionSettingsButton => 'Paramètres d\'exercice';

  @override
  String get collectionSettingsSummaryDefault =>
      'Utilise les paramètres d\'exercice par défaut de l\'application';

  @override
  String get collectionSettingsSaved =>
      'Paramètres de la collection enregistrés';

  @override
  String get collectionSettingsReset => 'Réinitialiser par défaut';

  @override
  String get collectionSettingsExerciseType => 'Type d\'exercice par défaut';

  @override
  String get collectionSettingsAutoType => 'Auto (aléatoire)';

  @override
  String collectionSettingsUseAppDefault(String value) {
    return 'Par défaut ($value)';
  }

  @override
  String get textSettingsSaved => 'Paramètres du texte enregistrés';

  @override
  String textSettingsUseCollectionDefault(String value) {
    return 'Par défaut de la collection ($value)';
  }

  @override
  String get textSettingsCustomBadge => 'Paramètres personnalisés';

  @override
  String get collectionStartExercise => 'Démarrer l\'exercice';

  @override
  String get dictionaryPlayPronunciation => 'Écouter la prononciation';

  @override
  String get dictionaryAudioError =>
      'Impossible de lire l\'audio de prononciation.';

  @override
  String get pwaUpdateAvailableBanner =>
      'Une nouvelle version de GapLingo est disponible.';

  @override
  String get pwaUpdateNow => 'Mettre à jour';

  @override
  String get pwaUpdateDismiss => 'Ignorer la notification de mise à jour';

  @override
  String get settingsWebAppUpdate => 'Mise à jour de l\'app web';

  @override
  String get settingsWebAppUpdateCheckSubtitle =>
      'Vérifier si une version plus récente est déployée';

  @override
  String get settingsWebAppUpdateChecking =>
      'Vérification des mises à jour web…';

  @override
  String get settingsWebAppUpdateReady =>
      'Nouvelle version prête · Rechargez pour mettre à jour';

  @override
  String get settingsWebAppUpdating => 'Mise à jour de GapLingo…';

  @override
  String get settingsWebAppUpToDate =>
      'GapLingo utilise déjà la dernière version web déployée.';

  @override
  String get settingsWebAppUpdateCheckFailed =>
      'Impossible de vérifier les mises à jour web. Vérifiez votre connexion et réessayez.';

  @override
  String get shareExerciseTitle => 'Partager l\'exercice';

  @override
  String get shareExerciseSubtitle =>
      'Générez un lien compressé contenant ce texte et ses paramètres d\'exercice.';

  @override
  String get shareCollectionTitle => 'Partager la collection';

  @override
  String get shareCollectionSubtitle =>
      'Publiez cette collection et ses paramètres d\'exercice dans un GitHub Gist.';

  @override
  String get shareCopyLink => 'Copier le lien de partage';

  @override
  String get shareLinkCopied => 'Lien de partage copié dans le presse-papiers';

  @override
  String get shareCopyJson => 'Copier le JSON de la collection';

  @override
  String get shareJsonCopied =>
      'JSON de la collection copié dans le presse-papiers';

  @override
  String shareLinkLengthLabel(int count) {
    return 'Longueur du lien : $count caractères';
  }

  @override
  String get shareLinkLongWarning =>
      'Ce texte est long ; certaines messageries peuvent tronquer le lien.';

  @override
  String get shareGistTokenLabel => 'Jeton personnel GitHub (portée gist)';

  @override
  String get shareGistTokenRequired =>
      'Saisissez un jeton personnel GitHub (portée gist).';

  @override
  String get shareGistTokenHint =>
      'ghp_... (stocké localement sur cet appareil)';

  @override
  String get shareGistRememberToken => 'Mémoriser le jeton sur cet appareil';

  @override
  String get shareGistClearToken => 'Effacer le jeton enregistré';

  @override
  String get shareGistPublicToggle =>
      'Gist public (non répertorié si désactivé)';

  @override
  String get shareGistPublishButton => 'Créer le GitHub Gist';

  @override
  String get shareGistOpenManual => 'Ouvrir gist.github.com';

  @override
  String get shareGistManualHint =>
      'Pas de jeton ? Copiez le JSON de la collection, collez-le dans un nouveau Gist sur gist.github.com sous le nom gaplingo-collection.json, puis partagez le lien du Gist.';

  @override
  String get shareGistUrlLabel => 'URL du GitHub Gist';

  @override
  String get shareImportTitle =>
      'Importer un exercice ou une collection partagés';

  @override
  String get shareImportInputHint =>
      'Collez un lien de partage GapLingo, une URL GitHub Gist, un ID de Gist ou du JSON';

  @override
  String get shareImportContinue => 'Ouvrir';

  @override
  String get shareImportInvalid =>
      'Lien de partage, URL Gist ou JSON non reconnu.';

  @override
  String get shareImportMissingLink =>
      'Aucun lien d\'exercice ou de collection partagé n\'a été fourni.';

  @override
  String get sharePreviewExerciseTitle => 'Exercice partagé';

  @override
  String get sharePreviewCollectionTitle => 'Collection partagée';

  @override
  String get sharePreviewLoading => 'Chargement de la collection partagée...';

  @override
  String get sharePreviewConfigTitle => 'Paramètres d\'exercice inclus';

  @override
  String get shareSaveAndPractice => 'Enregistrer et pratiquer';

  @override
  String get shareSaveToLibrary => 'Enregistrer dans la bibliothèque';

  @override
  String get shareSaveCollection => 'Enregistrer la collection';

  @override
  String shareItemCount(int count) {
    return '$count textes';
  }

  @override
  String get shareRightsConfirmationLabel =>
      'Je confirme détenir les droits de partage de ce texte ou qu\'il est publié sous licence Creative Commons / libre.';

  @override
  String get navDictionary => 'Dictionnaire';

  @override
  String get dictionarySaveWord => 'Enregistrer dans le dictionnaire';

  @override
  String get dictionarySavedWord => 'Enregistré';

  @override
  String dictionaryWordSavedSnackbar(String word) {
    return '\"$word\" enregistré dans votre dictionnaire';
  }

  @override
  String dictionaryWordRemovedSnackbar(String word) {
    return '\"$word\" retiré de votre dictionnaire';
  }

  @override
  String get dictionaryUndo => 'Annuler';

  @override
  String get dictionaryAddManual => 'Ajouter manuellement';

  @override
  String get dictionaryEditNote => 'Modifier la note';

  @override
  String get dictionaryTitle => 'Dictionnaire';

  @override
  String get dictionarySearchHint =>
      'Rechercher des mots, définitions ou notes...';

  @override
  String get dictionaryEmptyTitle => 'Aucun mot enregistré';

  @override
  String get dictionaryEmptyBody =>
      'Touchez un mot pendant la lecture pour enregistrer sa définition Wiktionary hors ligne, ou ajoutez un mot manuellement.';

  @override
  String get dictionaryFilterEmptyTitle => 'Aucun mot ne correspond au filtre';

  @override
  String get dictionaryFilterEmptyBody =>
      'Essayez un autre filtre ou effacez votre recherche.';

  @override
  String get dictionaryAddWord => 'Ajouter un mot';

  @override
  String get dictionaryFilterAll => 'Tous';

  @override
  String get dictionaryFilterDue => 'À revoir';

  @override
  String get dictionaryFilterFavorites => 'Favoris';

  @override
  String get dictionaryFilterLearning => 'En cours';

  @override
  String get dictionaryFilterMastered => 'Maîtrisés';

  @override
  String get dictionarySortRecent => 'Récents';

  @override
  String get dictionarySortDue => 'À revoir d\'abord';

  @override
  String get dictionarySortAlpha => 'Alphabétique';

  @override
  String get dictionaryStatsSaved => 'Enregistrés';

  @override
  String get dictionaryStatsDue => 'À revoir';

  @override
  String get dictionaryStatsMastered => 'Maîtrisés';

  @override
  String get dictionaryDueBadge => 'À revoir';

  @override
  String get dictionaryMasteryNew => 'Nouveau';

  @override
  String get dictionaryMasteryLearning => 'En cours';

  @override
  String get dictionaryMasteryReviewing => 'En révision';

  @override
  String get dictionaryMasteryMastered => 'Maîtrisé';

  @override
  String get dictionaryPersonalNoteLabel => 'Note personnelle';

  @override
  String get dictionaryExampleLabel => 'Exemple';

  @override
  String get dictionaryReviewStats => 'Suivi des révisions';

  @override
  String dictionaryAccuracyValue(int percent, int correct, int total) {
    return '$percent % de précision ($correct/$total)';
  }

  @override
  String dictionaryReviewsCount(int count) {
    return '$count révisions';
  }

  @override
  String get dictionaryNextReviewDueNow => 'À revoir maintenant';

  @override
  String dictionaryNextReviewInDays(int days) {
    return 'Suivante dans $days j';
  }

  @override
  String get dictionaryDeleteTitle => 'Supprimer le mot ?';

  @override
  String dictionaryDeleteBody(String word) {
    return 'Cette action supprime \"$word\" et son historique de révision de votre dictionnaire local.';
  }

  @override
  String get dictionaryEditWord => 'Modifier le mot';

  @override
  String get dictionaryFormAddTitle => 'Ajouter un mot';

  @override
  String get dictionaryFormEditTitle => 'Modifier le mot';

  @override
  String get dictionaryFormWordLabel => 'Mot ou expression';

  @override
  String get dictionaryFormWordRequired => 'Veuillez saisir un mot';

  @override
  String get dictionaryFormDefinitionLabel => 'Définition';

  @override
  String get dictionaryFormDefinitionRequired =>
      'Veuillez saisir une définition';

  @override
  String get dictionaryFormNoteLabel =>
      'Note personnelle ou traduction (facultatif)';

  @override
  String get dictionaryFormPosLabel => 'Catégorie grammaticale (facultatif)';

  @override
  String get dictionaryFormIpaLabel => 'Prononciation / API (facultatif)';

  @override
  String get dictionaryFormExampleLabel => 'Phrase d\'exemple (facultatif)';

  @override
  String get dictionaryDuplicateWordError =>
      'Une autre entrée utilise déjà ce mot.';

  @override
  String get dictionaryWordUpdatedSnackbar => 'Mot mis à jour';

  @override
  String get dictionaryWordAddedSnackbar => 'Mot ajouté au dictionnaire';

  @override
  String get vocabPracticeButton => 'Réviser les mots';

  @override
  String get vocabPracticeSetupTitle => 'Réviser le vocabulaire';

  @override
  String get vocabPracticeModeLabel => 'Mode de révision';

  @override
  String get vocabPracticeModeFlashcards => 'Cartes mémoire';

  @override
  String get vocabPracticeModeMultipleChoice => 'Choix multiple';

  @override
  String get vocabPracticeModeTypeIn => 'Saisie';

  @override
  String get vocabPracticeNeedMoreWords =>
      'Enregistrez au moins 2 mots dans cette langue pour le choix multiple.';

  @override
  String get vocabPracticeScopeLabel => 'Mots à inclure';

  @override
  String vocabPracticeScopeDue(int count) {
    return 'À revoir ($count)';
  }

  @override
  String vocabPracticeScopeAll(int count) {
    return 'Tous ($count)';
  }

  @override
  String vocabPracticeScopeFavorites(int count) {
    return 'Favoris ($count)';
  }

  @override
  String vocabPracticeScopeLearning(int count) {
    return 'En cours ($count)';
  }

  @override
  String get vocabPracticeDirectionLabel => 'Direction';

  @override
  String get vocabPracticeDirWordToDef => 'Mot vers définition';

  @override
  String get vocabPracticeDirDefToWord => 'Définition vers mot';

  @override
  String get vocabPracticeSessionSizeLabel => 'Taille de la session';

  @override
  String get vocabPracticeSessionAll => 'Tous';

  @override
  String get vocabPracticeStart => 'Démarrer';

  @override
  String get vocabPracticeShowAnswer => 'Afficher la réponse';

  @override
  String get vocabPracticeTapToReveal =>
      'Touchez la carte pour révéler la réponse';

  @override
  String get vocabPracticeRatingAgain => 'À revoir';

  @override
  String get vocabPracticeRatingHard => 'Difficile';

  @override
  String get vocabPracticeRatingGood => 'Bien';

  @override
  String get vocabPracticeRatingEasy => 'Facile';

  @override
  String get vocabPracticeIntervalNow => 'Maintenant';

  @override
  String vocabPracticeIntervalDays(int days) {
    return '$days j';
  }

  @override
  String get vocabPracticeTypeAnswerHint => 'Saisissez le mot...';

  @override
  String get vocabPracticeRevealAnswer => 'Révéler';

  @override
  String get vocabPracticeCorrectFeedback => 'Correct';

  @override
  String vocabPracticeWrongFeedback(String answer) {
    return 'Réponse : $answer';
  }

  @override
  String get vocabPracticeExitTitle => 'Quitter la révision ?';

  @override
  String get vocabPracticeExitBody =>
      'Les révisions déjà effectuées sont enregistrées.';

  @override
  String get vocabPracticeSummaryTitle => 'Session terminée';

  @override
  String get vocabPracticeSummaryAccuracy => 'Précision';

  @override
  String get vocabPracticeSummaryReviewed => 'Révisés';

  @override
  String get vocabPracticeMissedWords => 'Mots à revoir';

  @override
  String get vocabPracticeAllCorrect =>
      'Tous les mots ont été réussis pendant cette session.';

  @override
  String get vocabPracticePracticeMissed => 'Réviser les erreurs';

  @override
  String get vocabPracticePracticeAgain => 'Recommencer';

  @override
  String get vocabPracticeBackToDictionary => 'Retour au dictionnaire';

  @override
  String get vocabPracticeNoWordsForFilter =>
      'Aucun mot ne correspond à cette sélection.';

  @override
  String get vocabPracticeTitle => 'Révision du vocabulaire';

  @override
  String get vocabPracticeRequeuedNotice => 'Replacé à la fin de cette session';

  @override
  String backupExportSuccessWithWords(int texts, int sessions, int words) {
    return 'Sauvegarde exportée ($texts textes, $sessions sessions, $words mots)';
  }

  @override
  String backupImportSummaryWithWords(
    String date,
    int texts,
    int sessions,
    int words,
  ) {
    return 'Sauvegarde du $date : $texts textes, $sessions sessions terminées et $words mots du dictionnaire.';
  }

  @override
  String backupImportSuccessWithWords(int texts, int sessions, int words) {
    return '$texts textes, $sessions sessions et $words mots restaurés';
  }

  @override
  String get onboardingOpenTutorial => 'Tutoriel interactif';

  @override
  String get settingsHelpSection => 'Aide';

  @override
  String get settingsTutorialTitle => 'Tutoriel interactif';

  @override
  String get settingsTutorialSubtitle =>
      'Revoir le guide interactif et les démos';

  @override
  String get tutorialTitle => 'Tutoriel interactif';

  @override
  String tutorialStepProgress(int current, int total) {
    return 'Étape $current sur $total';
  }

  @override
  String get tutorialSkip => 'Passer';

  @override
  String get tutorialBack => 'Retour';

  @override
  String get tutorialNext => 'Suivant';

  @override
  String get tutorialDone => 'Terminé';

  @override
  String get tutorialBackToSetup => 'Retour à la configuration';

  @override
  String get tutorialTryItLabel => 'Essayez ici';

  @override
  String get tutorialResetDemo => 'Réinitialiser';

  @override
  String get tutorialIntroTitle => 'Bienvenue sur GapLingo';

  @override
  String get tutorialIntroBody =>
      'GapLingo vous aide à apprendre l\'anglais, le français, l\'allemand et le tchèque à partir de vrais textes avec des exercices interactifs et une révision espacée du vocabulaire.';

  @override
  String get tutorialIntroPointRealTexts =>
      'Lisez et pratiquez avec des histoires intégrées, des articles sous licence libre, des livres à chapitres ou vos propres textes.';

  @override
  String get tutorialIntroPointExercises =>
      'Entraînez votre grammaire et votre compréhension avec des textes à trous et des exercices d\'ordre adaptés à votre niveau CECRL (A1 à C2).';

  @override
  String get tutorialIntroPointVocab =>
      'Touchez les mots inconnus pendant la lecture pour voir leur définition et les enregistrer pour vos révisions.';

  @override
  String get tutorialIntroPointOffline =>
      'Fonctionne hors ligne et conserve votre bibliothèque, votre dictionnaire et vos progrès sur votre appareil.';

  @override
  String get tutorialStep1Title => 'Découvrir le menu principal';

  @override
  String get tutorialStep1Body =>
      'Touchez un onglet ci-dessous pour découvrir Bibliothèque, Découvrir, Dictionnaire, Progrès et Paramètres.';

  @override
  String get tutorialWorkflowLibraryDesc =>
      'Ouvrez vos textes et exercices enregistrés. Plusieurs exemples sont déjà inclus pour commencer immédiatement.';

  @override
  String get tutorialWorkflowDiscoverDesc =>
      'Trouvez et téléchargez de nouveaux articles et livres depuis Wikipedia, Wikisource, Klexikon, Vikidia et Global Voices, ou importez une URL.';

  @override
  String get tutorialWorkflowDictionaryDesc =>
      'Enregistrez des mots pendant votre lecture et révisez-les avec des cartes mémoire, des choix multiples ou la saisie.';

  @override
  String get tutorialWorkflowProgressDesc =>
      'Suivez votre précision, vos sessions terminées et votre série de jours dans le temps.';

  @override
  String get tutorialWorkflowSettingsDesc =>
      'Modifiez les langues, le niveau CECRL, le thème de lecture, le mode d\'exercices, les sauvegardes JSON ou rouvrez ce tutoriel.';

  @override
  String get tutorialStep2Title => 'Trouver et organiser des textes';

  @override
  String get tutorialStep2Body =>
      'Filtrez la Bibliothèque par niveau CECRL, regroupez les livres en Collections ou importez des articles depuis Découvrir et des URL publiques.';

  @override
  String get tutorialSampleStarterTitle => 'Histoire de départ';

  @override
  String get tutorialSampleStarterMeta => 'Texte intégré hors ligne';

  @override
  String get tutorialSampleCollectionTitle => 'Recueil de fables classiques';

  @override
  String get tutorialSampleCollectionMeta => 'Livre Wikisource avec chapitres';

  @override
  String get tutorialSamplePastedTitle => 'Article d\'actualité importé';

  @override
  String get tutorialSamplePastedMeta => 'Collé ou récupéré depuis une URL';

  @override
  String get tutorialStep3Title =>
      'S\'entraîner avec des exercices interactifs';

  @override
  String get tutorialStep3Body =>
      'Essayez une courte démo à trous ci-dessous. Utilisez Indice si besoin, ou affichez Original pour vérifier la phrase complète.';

  @override
  String get tutorialExerciseTryAgain =>
      'Essayez une autre option ou touchez Indice.';

  @override
  String get tutorialExerciseSolved => 'Tous les trous sont résolus.';

  @override
  String get tutorialExerciseOriginal => 'Original';

  @override
  String get tutorialStep4Title => 'Réviser le vocabulaire enregistré';

  @override
  String get tutorialStep4Body =>
      'Les mots enregistrés pendant la lecture deviennent des cartes de révision. Révélez le sens et évaluez votre réponse pour planifier la prochaine révision.';

  @override
  String tutorialVocabScheduledFeedback(String interval) {
    return 'Prochaine révision (exemple) : $interval';
  }

  @override
  String get tutorialStep5Title => 'Prêt à commencer';

  @override
  String get tutorialStep5Body =>
      'Tout reste sur votre appareil par défaut. Vous pouvez personnaliser les modes d\'exercices, les thèmes et les sauvegardes dans les Paramètres.';

  @override
  String get tutorialSummaryProgress =>
      'Suivez votre précision, vos sessions terminées et vos séries dans Progrès.';

  @override
  String get tutorialSummaryShare =>
      'Partagez des exercices ou des collections par lien ou GitHub Gist.';

  @override
  String get tutorialSummaryBackup =>
      'Exportez et importez des sauvegardes JSON complètes dans les Paramètres.';

  @override
  String get tutorialSummaryReopen =>
      'Rouvrez ce tutoriel à tout moment sous Aide dans les Paramètres.';

  @override
  String get readerContinueExercise => 'Reprendre l\'exercice';

  @override
  String get readerChooseExercise => 'Choisir un exercice';

  @override
  String readerInProgressBanner(String type, int done, int total) {
    return 'En cours : $type · $done/$total';
  }

  @override
  String get pickerStartOver => 'Recommencer';

  @override
  String get progressInProgress => 'En cours';

  @override
  String get progressContinueSession => 'Reprendre';

  @override
  String get progressDiscardSession => 'Supprimer la session';

  @override
  String get progressDiscardSessionTitle => 'Supprimer l\'exercice en cours ?';

  @override
  String get progressDiscardSessionBody =>
      'Votre progression enregistrée pour cette session sera supprimée.';

  @override
  String get progressDiscardConfirm => 'Supprimer';

  @override
  String exerciseInsufficientItemsPart(String exercise) {
    return 'Pas assez d\'éléments correspondants dans cette partie pour $exercise.';
  }

  @override
  String exerciseInsufficientItemsText(String exercise) {
    return 'Pas assez d\'éléments correspondants dans ce texte pour $exercise.';
  }

  @override
  String exerciseNeedsMoreParagraphsPart(String exercise) {
    return 'Cette partie nécessite au moins 2 paragraphes pour $exercise.';
  }

  @override
  String exerciseNeedsMoreParagraphsText(String exercise) {
    return 'Ce texte nécessite au moins 2 paragraphes pour $exercise.';
  }

  @override
  String exerciseNeedsMoreSentencesPart(String exercise) {
    return 'Cette partie nécessite au moins 2 phrases pour $exercise.';
  }

  @override
  String exerciseNeedsMoreSentencesText(String exercise) {
    return 'Ce texte nécessite au moins 2 phrases pour $exercise.';
  }

  @override
  String get exerciseInsufficientContinuePartHint =>
      'Vous pouvez continuer à lire cette partie ci-dessous et pratiquer d\'autres parties du texte.';

  @override
  String get exerciseInsufficientContinueTextHint =>
      'Vous pouvez continuer à lire le texte ci-dessous ou essayer un autre exercice.';
}
