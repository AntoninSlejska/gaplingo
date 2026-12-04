// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $LanguagesTable extends Languages
    with TableInfo<$LanguagesTable, Language> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LanguagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 2,
      maxTextLength: 10,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nativeNameMeta = const VerificationMeta(
    'nativeName',
  );
  @override
  late final GeneratedColumn<String> nativeName = GeneratedColumn<String>(
    'native_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _englishNameMeta = const VerificationMeta(
    'englishName',
  );
  @override
  late final GeneratedColumn<String> englishName = GeneratedColumn<String>(
    'english_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isEnabledMeta = const VerificationMeta(
    'isEnabled',
  );
  @override
  late final GeneratedColumn<bool> isEnabled = GeneratedColumn<bool>(
    'is_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    code,
    nativeName,
    englishName,
    isEnabled,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'languages';
  @override
  VerificationContext validateIntegrity(
    Insertable<Language> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('native_name')) {
      context.handle(
        _nativeNameMeta,
        nativeName.isAcceptableOrUnknown(data['native_name']!, _nativeNameMeta),
      );
    } else if (isInserting) {
      context.missing(_nativeNameMeta);
    }
    if (data.containsKey('english_name')) {
      context.handle(
        _englishNameMeta,
        englishName.isAcceptableOrUnknown(
          data['english_name']!,
          _englishNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_englishNameMeta);
    }
    if (data.containsKey('is_enabled')) {
      context.handle(
        _isEnabledMeta,
        isEnabled.isAcceptableOrUnknown(data['is_enabled']!, _isEnabledMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {code};
  @override
  Language map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Language(
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      nativeName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}native_name'],
      )!,
      englishName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}english_name'],
      )!,
      isEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_enabled'],
      )!,
    );
  }

  @override
  $LanguagesTable createAlias(String alias) {
    return $LanguagesTable(attachedDatabase, alias);
  }
}

class Language extends DataClass implements Insertable<Language> {
  final String code;
  final String nativeName;
  final String englishName;
  final bool isEnabled;
  const Language({
    required this.code,
    required this.nativeName,
    required this.englishName,
    required this.isEnabled,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['code'] = Variable<String>(code);
    map['native_name'] = Variable<String>(nativeName);
    map['english_name'] = Variable<String>(englishName);
    map['is_enabled'] = Variable<bool>(isEnabled);
    return map;
  }

  LanguagesCompanion toCompanion(bool nullToAbsent) {
    return LanguagesCompanion(
      code: Value(code),
      nativeName: Value(nativeName),
      englishName: Value(englishName),
      isEnabled: Value(isEnabled),
    );
  }

  factory Language.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Language(
      code: serializer.fromJson<String>(json['code']),
      nativeName: serializer.fromJson<String>(json['nativeName']),
      englishName: serializer.fromJson<String>(json['englishName']),
      isEnabled: serializer.fromJson<bool>(json['isEnabled']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'code': serializer.toJson<String>(code),
      'nativeName': serializer.toJson<String>(nativeName),
      'englishName': serializer.toJson<String>(englishName),
      'isEnabled': serializer.toJson<bool>(isEnabled),
    };
  }

  Language copyWith({
    String? code,
    String? nativeName,
    String? englishName,
    bool? isEnabled,
  }) => Language(
    code: code ?? this.code,
    nativeName: nativeName ?? this.nativeName,
    englishName: englishName ?? this.englishName,
    isEnabled: isEnabled ?? this.isEnabled,
  );
  Language copyWithCompanion(LanguagesCompanion data) {
    return Language(
      code: data.code.present ? data.code.value : this.code,
      nativeName: data.nativeName.present
          ? data.nativeName.value
          : this.nativeName,
      englishName: data.englishName.present
          ? data.englishName.value
          : this.englishName,
      isEnabled: data.isEnabled.present ? data.isEnabled.value : this.isEnabled,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Language(')
          ..write('code: $code, ')
          ..write('nativeName: $nativeName, ')
          ..write('englishName: $englishName, ')
          ..write('isEnabled: $isEnabled')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(code, nativeName, englishName, isEnabled);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Language &&
          other.code == this.code &&
          other.nativeName == this.nativeName &&
          other.englishName == this.englishName &&
          other.isEnabled == this.isEnabled);
}

class LanguagesCompanion extends UpdateCompanion<Language> {
  final Value<String> code;
  final Value<String> nativeName;
  final Value<String> englishName;
  final Value<bool> isEnabled;
  final Value<int> rowid;
  const LanguagesCompanion({
    this.code = const Value.absent(),
    this.nativeName = const Value.absent(),
    this.englishName = const Value.absent(),
    this.isEnabled = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LanguagesCompanion.insert({
    required String code,
    required String nativeName,
    required String englishName,
    this.isEnabled = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : code = Value(code),
       nativeName = Value(nativeName),
       englishName = Value(englishName);
  static Insertable<Language> custom({
    Expression<String>? code,
    Expression<String>? nativeName,
    Expression<String>? englishName,
    Expression<bool>? isEnabled,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (code != null) 'code': code,
      if (nativeName != null) 'native_name': nativeName,
      if (englishName != null) 'english_name': englishName,
      if (isEnabled != null) 'is_enabled': isEnabled,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LanguagesCompanion copyWith({
    Value<String>? code,
    Value<String>? nativeName,
    Value<String>? englishName,
    Value<bool>? isEnabled,
    Value<int>? rowid,
  }) {
    return LanguagesCompanion(
      code: code ?? this.code,
      nativeName: nativeName ?? this.nativeName,
      englishName: englishName ?? this.englishName,
      isEnabled: isEnabled ?? this.isEnabled,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (nativeName.present) {
      map['native_name'] = Variable<String>(nativeName.value);
    }
    if (englishName.present) {
      map['english_name'] = Variable<String>(englishName.value);
    }
    if (isEnabled.present) {
      map['is_enabled'] = Variable<bool>(isEnabled.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LanguagesCompanion(')
          ..write('code: $code, ')
          ..write('nativeName: $nativeName, ')
          ..write('englishName: $englishName, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TextsTable extends Texts with TableInfo<$TextsTable, TextEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TextsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _languageCodeMeta = const VerificationMeta(
    'languageCode',
  );
  @override
  late final GeneratedColumn<String> languageCode = GeneratedColumn<String>(
    'language_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cefrLevelMeta = const VerificationMeta(
    'cefrLevel',
  );
  @override
  late final GeneratedColumn<String> cefrLevel = GeneratedColumn<String>(
    'cefr_level',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 2,
      maxTextLength: 2,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wordCountMeta = const VerificationMeta(
    'wordCount',
  );
  @override
  late final GeneratedColumn<int> wordCount = GeneratedColumn<int>(
    'word_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceTypeMeta = const VerificationMeta(
    'sourceType',
  );
  @override
  late final GeneratedColumn<String> sourceType = GeneratedColumn<String>(
    'source_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceNameMeta = const VerificationMeta(
    'sourceName',
  );
  @override
  late final GeneratedColumn<String> sourceName = GeneratedColumn<String>(
    'source_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceUrlMeta = const VerificationMeta(
    'sourceUrl',
  );
  @override
  late final GeneratedColumn<String> sourceUrl = GeneratedColumn<String>(
    'source_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _authorMeta = const VerificationMeta('author');
  @override
  late final GeneratedColumn<String> author = GeneratedColumn<String>(
    'author',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _licenseMeta = const VerificationMeta(
    'license',
  );
  @override
  late final GeneratedColumn<String> license = GeneratedColumn<String>(
    'license',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isFavoriteMeta = const VerificationMeta(
    'isFavorite',
  );
  @override
  late final GeneratedColumn<bool> isFavorite = GeneratedColumn<bool>(
    'is_favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_favorite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _collectionIdMeta = const VerificationMeta(
    'collectionId',
  );
  @override
  late final GeneratedColumn<int> collectionId = GeneratedColumn<int>(
    'collection_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _chapterOrderMeta = const VerificationMeta(
    'chapterOrder',
  );
  @override
  late final GeneratedColumn<int> chapterOrder = GeneratedColumn<int>(
    'chapter_order',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _defaultExerciseTypeMeta =
      const VerificationMeta('defaultExerciseType');
  @override
  late final GeneratedColumn<String> defaultExerciseType =
      GeneratedColumn<String>(
        'default_exercise_type',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _defaultInputModeMeta = const VerificationMeta(
    'defaultInputMode',
  );
  @override
  late final GeneratedColumn<String> defaultInputMode = GeneratedColumn<String>(
    'default_input_mode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _defaultDensityMeta = const VerificationMeta(
    'defaultDensity',
  );
  @override
  late final GeneratedColumn<String> defaultDensity = GeneratedColumn<String>(
    'default_density',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _defaultParagraphsPerPartMeta =
      const VerificationMeta('defaultParagraphsPerPart');
  @override
  late final GeneratedColumn<int> defaultParagraphsPerPart =
      GeneratedColumn<int>(
        'default_paragraphs_per_part',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _defaultInstantFeedbackMeta =
      const VerificationMeta('defaultInstantFeedback');
  @override
  late final GeneratedColumn<bool> defaultInstantFeedback =
      GeneratedColumn<bool>(
        'default_instant_feedback',
        aliasedName,
        true,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("default_instant_feedback" IN (0, 1))',
        ),
      );
  static const VerificationMeta _defaultCaseSensitiveMeta =
      const VerificationMeta('defaultCaseSensitive');
  @override
  late final GeneratedColumn<bool> defaultCaseSensitive = GeneratedColumn<bool>(
    'default_case_sensitive',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("default_case_sensitive" IN (0, 1))',
    ),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _lastPracticedAtMeta = const VerificationMeta(
    'lastPracticedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastPracticedAt =
      GeneratedColumn<DateTime>(
        'last_practiced_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    languageCode,
    title,
    body,
    cefrLevel,
    wordCount,
    sourceType,
    sourceName,
    sourceUrl,
    author,
    license,
    isFavorite,
    collectionId,
    chapterOrder,
    defaultExerciseType,
    defaultInputMode,
    defaultDensity,
    defaultParagraphsPerPart,
    defaultInstantFeedback,
    defaultCaseSensitive,
    createdAt,
    lastPracticedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'texts';
  @override
  VerificationContext validateIntegrity(
    Insertable<TextEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('language_code')) {
      context.handle(
        _languageCodeMeta,
        languageCode.isAcceptableOrUnknown(
          data['language_code']!,
          _languageCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_languageCodeMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('cefr_level')) {
      context.handle(
        _cefrLevelMeta,
        cefrLevel.isAcceptableOrUnknown(data['cefr_level']!, _cefrLevelMeta),
      );
    } else if (isInserting) {
      context.missing(_cefrLevelMeta);
    }
    if (data.containsKey('word_count')) {
      context.handle(
        _wordCountMeta,
        wordCount.isAcceptableOrUnknown(data['word_count']!, _wordCountMeta),
      );
    } else if (isInserting) {
      context.missing(_wordCountMeta);
    }
    if (data.containsKey('source_type')) {
      context.handle(
        _sourceTypeMeta,
        sourceType.isAcceptableOrUnknown(data['source_type']!, _sourceTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceTypeMeta);
    }
    if (data.containsKey('source_name')) {
      context.handle(
        _sourceNameMeta,
        sourceName.isAcceptableOrUnknown(data['source_name']!, _sourceNameMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceNameMeta);
    }
    if (data.containsKey('source_url')) {
      context.handle(
        _sourceUrlMeta,
        sourceUrl.isAcceptableOrUnknown(data['source_url']!, _sourceUrlMeta),
      );
    }
    if (data.containsKey('author')) {
      context.handle(
        _authorMeta,
        author.isAcceptableOrUnknown(data['author']!, _authorMeta),
      );
    }
    if (data.containsKey('license')) {
      context.handle(
        _licenseMeta,
        license.isAcceptableOrUnknown(data['license']!, _licenseMeta),
      );
    } else if (isInserting) {
      context.missing(_licenseMeta);
    }
    if (data.containsKey('is_favorite')) {
      context.handle(
        _isFavoriteMeta,
        isFavorite.isAcceptableOrUnknown(data['is_favorite']!, _isFavoriteMeta),
      );
    }
    if (data.containsKey('collection_id')) {
      context.handle(
        _collectionIdMeta,
        collectionId.isAcceptableOrUnknown(
          data['collection_id']!,
          _collectionIdMeta,
        ),
      );
    }
    if (data.containsKey('chapter_order')) {
      context.handle(
        _chapterOrderMeta,
        chapterOrder.isAcceptableOrUnknown(
          data['chapter_order']!,
          _chapterOrderMeta,
        ),
      );
    }
    if (data.containsKey('default_exercise_type')) {
      context.handle(
        _defaultExerciseTypeMeta,
        defaultExerciseType.isAcceptableOrUnknown(
          data['default_exercise_type']!,
          _defaultExerciseTypeMeta,
        ),
      );
    }
    if (data.containsKey('default_input_mode')) {
      context.handle(
        _defaultInputModeMeta,
        defaultInputMode.isAcceptableOrUnknown(
          data['default_input_mode']!,
          _defaultInputModeMeta,
        ),
      );
    }
    if (data.containsKey('default_density')) {
      context.handle(
        _defaultDensityMeta,
        defaultDensity.isAcceptableOrUnknown(
          data['default_density']!,
          _defaultDensityMeta,
        ),
      );
    }
    if (data.containsKey('default_paragraphs_per_part')) {
      context.handle(
        _defaultParagraphsPerPartMeta,
        defaultParagraphsPerPart.isAcceptableOrUnknown(
          data['default_paragraphs_per_part']!,
          _defaultParagraphsPerPartMeta,
        ),
      );
    }
    if (data.containsKey('default_instant_feedback')) {
      context.handle(
        _defaultInstantFeedbackMeta,
        defaultInstantFeedback.isAcceptableOrUnknown(
          data['default_instant_feedback']!,
          _defaultInstantFeedbackMeta,
        ),
      );
    }
    if (data.containsKey('default_case_sensitive')) {
      context.handle(
        _defaultCaseSensitiveMeta,
        defaultCaseSensitive.isAcceptableOrUnknown(
          data['default_case_sensitive']!,
          _defaultCaseSensitiveMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('last_practiced_at')) {
      context.handle(
        _lastPracticedAtMeta,
        lastPracticedAt.isAcceptableOrUnknown(
          data['last_practiced_at']!,
          _lastPracticedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {languageCode, sourceUrl},
  ];
  @override
  TextEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TextEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      languageCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language_code'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      cefrLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cefr_level'],
      )!,
      wordCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}word_count'],
      )!,
      sourceType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_type'],
      )!,
      sourceName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_name'],
      )!,
      sourceUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_url'],
      ),
      author: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author'],
      ),
      license: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}license'],
      )!,
      isFavorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_favorite'],
      )!,
      collectionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}collection_id'],
      ),
      chapterOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chapter_order'],
      ),
      defaultExerciseType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}default_exercise_type'],
      ),
      defaultInputMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}default_input_mode'],
      ),
      defaultDensity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}default_density'],
      ),
      defaultParagraphsPerPart: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}default_paragraphs_per_part'],
      ),
      defaultInstantFeedback: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}default_instant_feedback'],
      ),
      defaultCaseSensitive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}default_case_sensitive'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      lastPracticedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_practiced_at'],
      ),
    );
  }

  @override
  $TextsTable createAlias(String alias) {
    return $TextsTable(attachedDatabase, alias);
  }
}

class TextEntry extends DataClass implements Insertable<TextEntry> {
  final int id;
  final String languageCode;
  final String title;
  final String body;
  final String cefrLevel;
  final int wordCount;
  final String sourceType;
  final String sourceName;
  final String? sourceUrl;
  final String? author;
  final String license;
  final bool isFavorite;
  final int? collectionId;
  final int? chapterOrder;
  final String? defaultExerciseType;
  final String? defaultInputMode;
  final String? defaultDensity;
  final int? defaultParagraphsPerPart;
  final bool? defaultInstantFeedback;
  final bool? defaultCaseSensitive;
  final DateTime createdAt;
  final DateTime? lastPracticedAt;
  const TextEntry({
    required this.id,
    required this.languageCode,
    required this.title,
    required this.body,
    required this.cefrLevel,
    required this.wordCount,
    required this.sourceType,
    required this.sourceName,
    this.sourceUrl,
    this.author,
    required this.license,
    required this.isFavorite,
    this.collectionId,
    this.chapterOrder,
    this.defaultExerciseType,
    this.defaultInputMode,
    this.defaultDensity,
    this.defaultParagraphsPerPart,
    this.defaultInstantFeedback,
    this.defaultCaseSensitive,
    required this.createdAt,
    this.lastPracticedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['language_code'] = Variable<String>(languageCode);
    map['title'] = Variable<String>(title);
    map['body'] = Variable<String>(body);
    map['cefr_level'] = Variable<String>(cefrLevel);
    map['word_count'] = Variable<int>(wordCount);
    map['source_type'] = Variable<String>(sourceType);
    map['source_name'] = Variable<String>(sourceName);
    if (!nullToAbsent || sourceUrl != null) {
      map['source_url'] = Variable<String>(sourceUrl);
    }
    if (!nullToAbsent || author != null) {
      map['author'] = Variable<String>(author);
    }
    map['license'] = Variable<String>(license);
    map['is_favorite'] = Variable<bool>(isFavorite);
    if (!nullToAbsent || collectionId != null) {
      map['collection_id'] = Variable<int>(collectionId);
    }
    if (!nullToAbsent || chapterOrder != null) {
      map['chapter_order'] = Variable<int>(chapterOrder);
    }
    if (!nullToAbsent || defaultExerciseType != null) {
      map['default_exercise_type'] = Variable<String>(defaultExerciseType);
    }
    if (!nullToAbsent || defaultInputMode != null) {
      map['default_input_mode'] = Variable<String>(defaultInputMode);
    }
    if (!nullToAbsent || defaultDensity != null) {
      map['default_density'] = Variable<String>(defaultDensity);
    }
    if (!nullToAbsent || defaultParagraphsPerPart != null) {
      map['default_paragraphs_per_part'] = Variable<int>(
        defaultParagraphsPerPart,
      );
    }
    if (!nullToAbsent || defaultInstantFeedback != null) {
      map['default_instant_feedback'] = Variable<bool>(defaultInstantFeedback);
    }
    if (!nullToAbsent || defaultCaseSensitive != null) {
      map['default_case_sensitive'] = Variable<bool>(defaultCaseSensitive);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || lastPracticedAt != null) {
      map['last_practiced_at'] = Variable<DateTime>(lastPracticedAt);
    }
    return map;
  }

  TextsCompanion toCompanion(bool nullToAbsent) {
    return TextsCompanion(
      id: Value(id),
      languageCode: Value(languageCode),
      title: Value(title),
      body: Value(body),
      cefrLevel: Value(cefrLevel),
      wordCount: Value(wordCount),
      sourceType: Value(sourceType),
      sourceName: Value(sourceName),
      sourceUrl: sourceUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceUrl),
      author: author == null && nullToAbsent
          ? const Value.absent()
          : Value(author),
      license: Value(license),
      isFavorite: Value(isFavorite),
      collectionId: collectionId == null && nullToAbsent
          ? const Value.absent()
          : Value(collectionId),
      chapterOrder: chapterOrder == null && nullToAbsent
          ? const Value.absent()
          : Value(chapterOrder),
      defaultExerciseType: defaultExerciseType == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultExerciseType),
      defaultInputMode: defaultInputMode == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultInputMode),
      defaultDensity: defaultDensity == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultDensity),
      defaultParagraphsPerPart: defaultParagraphsPerPart == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultParagraphsPerPart),
      defaultInstantFeedback: defaultInstantFeedback == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultInstantFeedback),
      defaultCaseSensitive: defaultCaseSensitive == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultCaseSensitive),
      createdAt: Value(createdAt),
      lastPracticedAt: lastPracticedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastPracticedAt),
    );
  }

  factory TextEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TextEntry(
      id: serializer.fromJson<int>(json['id']),
      languageCode: serializer.fromJson<String>(json['languageCode']),
      title: serializer.fromJson<String>(json['title']),
      body: serializer.fromJson<String>(json['body']),
      cefrLevel: serializer.fromJson<String>(json['cefrLevel']),
      wordCount: serializer.fromJson<int>(json['wordCount']),
      sourceType: serializer.fromJson<String>(json['sourceType']),
      sourceName: serializer.fromJson<String>(json['sourceName']),
      sourceUrl: serializer.fromJson<String?>(json['sourceUrl']),
      author: serializer.fromJson<String?>(json['author']),
      license: serializer.fromJson<String>(json['license']),
      isFavorite: serializer.fromJson<bool>(json['isFavorite']),
      collectionId: serializer.fromJson<int?>(json['collectionId']),
      chapterOrder: serializer.fromJson<int?>(json['chapterOrder']),
      defaultExerciseType: serializer.fromJson<String?>(
        json['defaultExerciseType'],
      ),
      defaultInputMode: serializer.fromJson<String?>(json['defaultInputMode']),
      defaultDensity: serializer.fromJson<String?>(json['defaultDensity']),
      defaultParagraphsPerPart: serializer.fromJson<int?>(
        json['defaultParagraphsPerPart'],
      ),
      defaultInstantFeedback: serializer.fromJson<bool?>(
        json['defaultInstantFeedback'],
      ),
      defaultCaseSensitive: serializer.fromJson<bool?>(
        json['defaultCaseSensitive'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      lastPracticedAt: serializer.fromJson<DateTime?>(json['lastPracticedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'languageCode': serializer.toJson<String>(languageCode),
      'title': serializer.toJson<String>(title),
      'body': serializer.toJson<String>(body),
      'cefrLevel': serializer.toJson<String>(cefrLevel),
      'wordCount': serializer.toJson<int>(wordCount),
      'sourceType': serializer.toJson<String>(sourceType),
      'sourceName': serializer.toJson<String>(sourceName),
      'sourceUrl': serializer.toJson<String?>(sourceUrl),
      'author': serializer.toJson<String?>(author),
      'license': serializer.toJson<String>(license),
      'isFavorite': serializer.toJson<bool>(isFavorite),
      'collectionId': serializer.toJson<int?>(collectionId),
      'chapterOrder': serializer.toJson<int?>(chapterOrder),
      'defaultExerciseType': serializer.toJson<String?>(defaultExerciseType),
      'defaultInputMode': serializer.toJson<String?>(defaultInputMode),
      'defaultDensity': serializer.toJson<String?>(defaultDensity),
      'defaultParagraphsPerPart': serializer.toJson<int?>(
        defaultParagraphsPerPart,
      ),
      'defaultInstantFeedback': serializer.toJson<bool?>(
        defaultInstantFeedback,
      ),
      'defaultCaseSensitive': serializer.toJson<bool?>(defaultCaseSensitive),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'lastPracticedAt': serializer.toJson<DateTime?>(lastPracticedAt),
    };
  }

  TextEntry copyWith({
    int? id,
    String? languageCode,
    String? title,
    String? body,
    String? cefrLevel,
    int? wordCount,
    String? sourceType,
    String? sourceName,
    Value<String?> sourceUrl = const Value.absent(),
    Value<String?> author = const Value.absent(),
    String? license,
    bool? isFavorite,
    Value<int?> collectionId = const Value.absent(),
    Value<int?> chapterOrder = const Value.absent(),
    Value<String?> defaultExerciseType = const Value.absent(),
    Value<String?> defaultInputMode = const Value.absent(),
    Value<String?> defaultDensity = const Value.absent(),
    Value<int?> defaultParagraphsPerPart = const Value.absent(),
    Value<bool?> defaultInstantFeedback = const Value.absent(),
    Value<bool?> defaultCaseSensitive = const Value.absent(),
    DateTime? createdAt,
    Value<DateTime?> lastPracticedAt = const Value.absent(),
  }) => TextEntry(
    id: id ?? this.id,
    languageCode: languageCode ?? this.languageCode,
    title: title ?? this.title,
    body: body ?? this.body,
    cefrLevel: cefrLevel ?? this.cefrLevel,
    wordCount: wordCount ?? this.wordCount,
    sourceType: sourceType ?? this.sourceType,
    sourceName: sourceName ?? this.sourceName,
    sourceUrl: sourceUrl.present ? sourceUrl.value : this.sourceUrl,
    author: author.present ? author.value : this.author,
    license: license ?? this.license,
    isFavorite: isFavorite ?? this.isFavorite,
    collectionId: collectionId.present ? collectionId.value : this.collectionId,
    chapterOrder: chapterOrder.present ? chapterOrder.value : this.chapterOrder,
    defaultExerciseType: defaultExerciseType.present
        ? defaultExerciseType.value
        : this.defaultExerciseType,
    defaultInputMode: defaultInputMode.present
        ? defaultInputMode.value
        : this.defaultInputMode,
    defaultDensity: defaultDensity.present
        ? defaultDensity.value
        : this.defaultDensity,
    defaultParagraphsPerPart: defaultParagraphsPerPart.present
        ? defaultParagraphsPerPart.value
        : this.defaultParagraphsPerPart,
    defaultInstantFeedback: defaultInstantFeedback.present
        ? defaultInstantFeedback.value
        : this.defaultInstantFeedback,
    defaultCaseSensitive: defaultCaseSensitive.present
        ? defaultCaseSensitive.value
        : this.defaultCaseSensitive,
    createdAt: createdAt ?? this.createdAt,
    lastPracticedAt: lastPracticedAt.present
        ? lastPracticedAt.value
        : this.lastPracticedAt,
  );
  TextEntry copyWithCompanion(TextsCompanion data) {
    return TextEntry(
      id: data.id.present ? data.id.value : this.id,
      languageCode: data.languageCode.present
          ? data.languageCode.value
          : this.languageCode,
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
      cefrLevel: data.cefrLevel.present ? data.cefrLevel.value : this.cefrLevel,
      wordCount: data.wordCount.present ? data.wordCount.value : this.wordCount,
      sourceType: data.sourceType.present
          ? data.sourceType.value
          : this.sourceType,
      sourceName: data.sourceName.present
          ? data.sourceName.value
          : this.sourceName,
      sourceUrl: data.sourceUrl.present ? data.sourceUrl.value : this.sourceUrl,
      author: data.author.present ? data.author.value : this.author,
      license: data.license.present ? data.license.value : this.license,
      isFavorite: data.isFavorite.present
          ? data.isFavorite.value
          : this.isFavorite,
      collectionId: data.collectionId.present
          ? data.collectionId.value
          : this.collectionId,
      chapterOrder: data.chapterOrder.present
          ? data.chapterOrder.value
          : this.chapterOrder,
      defaultExerciseType: data.defaultExerciseType.present
          ? data.defaultExerciseType.value
          : this.defaultExerciseType,
      defaultInputMode: data.defaultInputMode.present
          ? data.defaultInputMode.value
          : this.defaultInputMode,
      defaultDensity: data.defaultDensity.present
          ? data.defaultDensity.value
          : this.defaultDensity,
      defaultParagraphsPerPart: data.defaultParagraphsPerPart.present
          ? data.defaultParagraphsPerPart.value
          : this.defaultParagraphsPerPart,
      defaultInstantFeedback: data.defaultInstantFeedback.present
          ? data.defaultInstantFeedback.value
          : this.defaultInstantFeedback,
      defaultCaseSensitive: data.defaultCaseSensitive.present
          ? data.defaultCaseSensitive.value
          : this.defaultCaseSensitive,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      lastPracticedAt: data.lastPracticedAt.present
          ? data.lastPracticedAt.value
          : this.lastPracticedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TextEntry(')
          ..write('id: $id, ')
          ..write('languageCode: $languageCode, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('cefrLevel: $cefrLevel, ')
          ..write('wordCount: $wordCount, ')
          ..write('sourceType: $sourceType, ')
          ..write('sourceName: $sourceName, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('author: $author, ')
          ..write('license: $license, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('collectionId: $collectionId, ')
          ..write('chapterOrder: $chapterOrder, ')
          ..write('defaultExerciseType: $defaultExerciseType, ')
          ..write('defaultInputMode: $defaultInputMode, ')
          ..write('defaultDensity: $defaultDensity, ')
          ..write('defaultParagraphsPerPart: $defaultParagraphsPerPart, ')
          ..write('defaultInstantFeedback: $defaultInstantFeedback, ')
          ..write('defaultCaseSensitive: $defaultCaseSensitive, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastPracticedAt: $lastPracticedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    languageCode,
    title,
    body,
    cefrLevel,
    wordCount,
    sourceType,
    sourceName,
    sourceUrl,
    author,
    license,
    isFavorite,
    collectionId,
    chapterOrder,
    defaultExerciseType,
    defaultInputMode,
    defaultDensity,
    defaultParagraphsPerPart,
    defaultInstantFeedback,
    defaultCaseSensitive,
    createdAt,
    lastPracticedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TextEntry &&
          other.id == this.id &&
          other.languageCode == this.languageCode &&
          other.title == this.title &&
          other.body == this.body &&
          other.cefrLevel == this.cefrLevel &&
          other.wordCount == this.wordCount &&
          other.sourceType == this.sourceType &&
          other.sourceName == this.sourceName &&
          other.sourceUrl == this.sourceUrl &&
          other.author == this.author &&
          other.license == this.license &&
          other.isFavorite == this.isFavorite &&
          other.collectionId == this.collectionId &&
          other.chapterOrder == this.chapterOrder &&
          other.defaultExerciseType == this.defaultExerciseType &&
          other.defaultInputMode == this.defaultInputMode &&
          other.defaultDensity == this.defaultDensity &&
          other.defaultParagraphsPerPart == this.defaultParagraphsPerPart &&
          other.defaultInstantFeedback == this.defaultInstantFeedback &&
          other.defaultCaseSensitive == this.defaultCaseSensitive &&
          other.createdAt == this.createdAt &&
          other.lastPracticedAt == this.lastPracticedAt);
}

class TextsCompanion extends UpdateCompanion<TextEntry> {
  final Value<int> id;
  final Value<String> languageCode;
  final Value<String> title;
  final Value<String> body;
  final Value<String> cefrLevel;
  final Value<int> wordCount;
  final Value<String> sourceType;
  final Value<String> sourceName;
  final Value<String?> sourceUrl;
  final Value<String?> author;
  final Value<String> license;
  final Value<bool> isFavorite;
  final Value<int?> collectionId;
  final Value<int?> chapterOrder;
  final Value<String?> defaultExerciseType;
  final Value<String?> defaultInputMode;
  final Value<String?> defaultDensity;
  final Value<int?> defaultParagraphsPerPart;
  final Value<bool?> defaultInstantFeedback;
  final Value<bool?> defaultCaseSensitive;
  final Value<DateTime> createdAt;
  final Value<DateTime?> lastPracticedAt;
  const TextsCompanion({
    this.id = const Value.absent(),
    this.languageCode = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.cefrLevel = const Value.absent(),
    this.wordCount = const Value.absent(),
    this.sourceType = const Value.absent(),
    this.sourceName = const Value.absent(),
    this.sourceUrl = const Value.absent(),
    this.author = const Value.absent(),
    this.license = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.collectionId = const Value.absent(),
    this.chapterOrder = const Value.absent(),
    this.defaultExerciseType = const Value.absent(),
    this.defaultInputMode = const Value.absent(),
    this.defaultDensity = const Value.absent(),
    this.defaultParagraphsPerPart = const Value.absent(),
    this.defaultInstantFeedback = const Value.absent(),
    this.defaultCaseSensitive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.lastPracticedAt = const Value.absent(),
  });
  TextsCompanion.insert({
    this.id = const Value.absent(),
    required String languageCode,
    required String title,
    required String body,
    required String cefrLevel,
    required int wordCount,
    required String sourceType,
    required String sourceName,
    this.sourceUrl = const Value.absent(),
    this.author = const Value.absent(),
    required String license,
    this.isFavorite = const Value.absent(),
    this.collectionId = const Value.absent(),
    this.chapterOrder = const Value.absent(),
    this.defaultExerciseType = const Value.absent(),
    this.defaultInputMode = const Value.absent(),
    this.defaultDensity = const Value.absent(),
    this.defaultParagraphsPerPart = const Value.absent(),
    this.defaultInstantFeedback = const Value.absent(),
    this.defaultCaseSensitive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.lastPracticedAt = const Value.absent(),
  }) : languageCode = Value(languageCode),
       title = Value(title),
       body = Value(body),
       cefrLevel = Value(cefrLevel),
       wordCount = Value(wordCount),
       sourceType = Value(sourceType),
       sourceName = Value(sourceName),
       license = Value(license);
  static Insertable<TextEntry> custom({
    Expression<int>? id,
    Expression<String>? languageCode,
    Expression<String>? title,
    Expression<String>? body,
    Expression<String>? cefrLevel,
    Expression<int>? wordCount,
    Expression<String>? sourceType,
    Expression<String>? sourceName,
    Expression<String>? sourceUrl,
    Expression<String>? author,
    Expression<String>? license,
    Expression<bool>? isFavorite,
    Expression<int>? collectionId,
    Expression<int>? chapterOrder,
    Expression<String>? defaultExerciseType,
    Expression<String>? defaultInputMode,
    Expression<String>? defaultDensity,
    Expression<int>? defaultParagraphsPerPart,
    Expression<bool>? defaultInstantFeedback,
    Expression<bool>? defaultCaseSensitive,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? lastPracticedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (languageCode != null) 'language_code': languageCode,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (cefrLevel != null) 'cefr_level': cefrLevel,
      if (wordCount != null) 'word_count': wordCount,
      if (sourceType != null) 'source_type': sourceType,
      if (sourceName != null) 'source_name': sourceName,
      if (sourceUrl != null) 'source_url': sourceUrl,
      if (author != null) 'author': author,
      if (license != null) 'license': license,
      if (isFavorite != null) 'is_favorite': isFavorite,
      if (collectionId != null) 'collection_id': collectionId,
      if (chapterOrder != null) 'chapter_order': chapterOrder,
      if (defaultExerciseType != null)
        'default_exercise_type': defaultExerciseType,
      if (defaultInputMode != null) 'default_input_mode': defaultInputMode,
      if (defaultDensity != null) 'default_density': defaultDensity,
      if (defaultParagraphsPerPart != null)
        'default_paragraphs_per_part': defaultParagraphsPerPart,
      if (defaultInstantFeedback != null)
        'default_instant_feedback': defaultInstantFeedback,
      if (defaultCaseSensitive != null)
        'default_case_sensitive': defaultCaseSensitive,
      if (createdAt != null) 'created_at': createdAt,
      if (lastPracticedAt != null) 'last_practiced_at': lastPracticedAt,
    });
  }

  TextsCompanion copyWith({
    Value<int>? id,
    Value<String>? languageCode,
    Value<String>? title,
    Value<String>? body,
    Value<String>? cefrLevel,
    Value<int>? wordCount,
    Value<String>? sourceType,
    Value<String>? sourceName,
    Value<String?>? sourceUrl,
    Value<String?>? author,
    Value<String>? license,
    Value<bool>? isFavorite,
    Value<int?>? collectionId,
    Value<int?>? chapterOrder,
    Value<String?>? defaultExerciseType,
    Value<String?>? defaultInputMode,
    Value<String?>? defaultDensity,
    Value<int?>? defaultParagraphsPerPart,
    Value<bool?>? defaultInstantFeedback,
    Value<bool?>? defaultCaseSensitive,
    Value<DateTime>? createdAt,
    Value<DateTime?>? lastPracticedAt,
  }) {
    return TextsCompanion(
      id: id ?? this.id,
      languageCode: languageCode ?? this.languageCode,
      title: title ?? this.title,
      body: body ?? this.body,
      cefrLevel: cefrLevel ?? this.cefrLevel,
      wordCount: wordCount ?? this.wordCount,
      sourceType: sourceType ?? this.sourceType,
      sourceName: sourceName ?? this.sourceName,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      author: author ?? this.author,
      license: license ?? this.license,
      isFavorite: isFavorite ?? this.isFavorite,
      collectionId: collectionId ?? this.collectionId,
      chapterOrder: chapterOrder ?? this.chapterOrder,
      defaultExerciseType: defaultExerciseType ?? this.defaultExerciseType,
      defaultInputMode: defaultInputMode ?? this.defaultInputMode,
      defaultDensity: defaultDensity ?? this.defaultDensity,
      defaultParagraphsPerPart:
          defaultParagraphsPerPart ?? this.defaultParagraphsPerPart,
      defaultInstantFeedback:
          defaultInstantFeedback ?? this.defaultInstantFeedback,
      defaultCaseSensitive: defaultCaseSensitive ?? this.defaultCaseSensitive,
      createdAt: createdAt ?? this.createdAt,
      lastPracticedAt: lastPracticedAt ?? this.lastPracticedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (languageCode.present) {
      map['language_code'] = Variable<String>(languageCode.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (cefrLevel.present) {
      map['cefr_level'] = Variable<String>(cefrLevel.value);
    }
    if (wordCount.present) {
      map['word_count'] = Variable<int>(wordCount.value);
    }
    if (sourceType.present) {
      map['source_type'] = Variable<String>(sourceType.value);
    }
    if (sourceName.present) {
      map['source_name'] = Variable<String>(sourceName.value);
    }
    if (sourceUrl.present) {
      map['source_url'] = Variable<String>(sourceUrl.value);
    }
    if (author.present) {
      map['author'] = Variable<String>(author.value);
    }
    if (license.present) {
      map['license'] = Variable<String>(license.value);
    }
    if (isFavorite.present) {
      map['is_favorite'] = Variable<bool>(isFavorite.value);
    }
    if (collectionId.present) {
      map['collection_id'] = Variable<int>(collectionId.value);
    }
    if (chapterOrder.present) {
      map['chapter_order'] = Variable<int>(chapterOrder.value);
    }
    if (defaultExerciseType.present) {
      map['default_exercise_type'] = Variable<String>(
        defaultExerciseType.value,
      );
    }
    if (defaultInputMode.present) {
      map['default_input_mode'] = Variable<String>(defaultInputMode.value);
    }
    if (defaultDensity.present) {
      map['default_density'] = Variable<String>(defaultDensity.value);
    }
    if (defaultParagraphsPerPart.present) {
      map['default_paragraphs_per_part'] = Variable<int>(
        defaultParagraphsPerPart.value,
      );
    }
    if (defaultInstantFeedback.present) {
      map['default_instant_feedback'] = Variable<bool>(
        defaultInstantFeedback.value,
      );
    }
    if (defaultCaseSensitive.present) {
      map['default_case_sensitive'] = Variable<bool>(
        defaultCaseSensitive.value,
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (lastPracticedAt.present) {
      map['last_practiced_at'] = Variable<DateTime>(lastPracticedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TextsCompanion(')
          ..write('id: $id, ')
          ..write('languageCode: $languageCode, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('cefrLevel: $cefrLevel, ')
          ..write('wordCount: $wordCount, ')
          ..write('sourceType: $sourceType, ')
          ..write('sourceName: $sourceName, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('author: $author, ')
          ..write('license: $license, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('collectionId: $collectionId, ')
          ..write('chapterOrder: $chapterOrder, ')
          ..write('defaultExerciseType: $defaultExerciseType, ')
          ..write('defaultInputMode: $defaultInputMode, ')
          ..write('defaultDensity: $defaultDensity, ')
          ..write('defaultParagraphsPerPart: $defaultParagraphsPerPart, ')
          ..write('defaultInstantFeedback: $defaultInstantFeedback, ')
          ..write('defaultCaseSensitive: $defaultCaseSensitive, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastPracticedAt: $lastPracticedAt')
          ..write(')'))
        .toString();
  }
}

class $CollectionsTable extends Collections
    with TableInfo<$CollectionsTable, CollectionEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CollectionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _languageCodeMeta = const VerificationMeta(
    'languageCode',
  );
  @override
  late final GeneratedColumn<String> languageCode = GeneratedColumn<String>(
    'language_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceTypeMeta = const VerificationMeta(
    'sourceType',
  );
  @override
  late final GeneratedColumn<String> sourceType = GeneratedColumn<String>(
    'source_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceNameMeta = const VerificationMeta(
    'sourceName',
  );
  @override
  late final GeneratedColumn<String> sourceName = GeneratedColumn<String>(
    'source_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceUrlMeta = const VerificationMeta(
    'sourceUrl',
  );
  @override
  late final GeneratedColumn<String> sourceUrl = GeneratedColumn<String>(
    'source_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _authorMeta = const VerificationMeta('author');
  @override
  late final GeneratedColumn<String> author = GeneratedColumn<String>(
    'author',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _licenseMeta = const VerificationMeta(
    'license',
  );
  @override
  late final GeneratedColumn<String> license = GeneratedColumn<String>(
    'license',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isFavoriteMeta = const VerificationMeta(
    'isFavorite',
  );
  @override
  late final GeneratedColumn<bool> isFavorite = GeneratedColumn<bool>(
    'is_favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_favorite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _defaultExerciseTypeMeta =
      const VerificationMeta('defaultExerciseType');
  @override
  late final GeneratedColumn<String> defaultExerciseType =
      GeneratedColumn<String>(
        'default_exercise_type',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _defaultInputModeMeta = const VerificationMeta(
    'defaultInputMode',
  );
  @override
  late final GeneratedColumn<String> defaultInputMode = GeneratedColumn<String>(
    'default_input_mode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _defaultDensityMeta = const VerificationMeta(
    'defaultDensity',
  );
  @override
  late final GeneratedColumn<String> defaultDensity = GeneratedColumn<String>(
    'default_density',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _defaultParagraphsPerPartMeta =
      const VerificationMeta('defaultParagraphsPerPart');
  @override
  late final GeneratedColumn<int> defaultParagraphsPerPart =
      GeneratedColumn<int>(
        'default_paragraphs_per_part',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _defaultInstantFeedbackMeta =
      const VerificationMeta('defaultInstantFeedback');
  @override
  late final GeneratedColumn<bool> defaultInstantFeedback =
      GeneratedColumn<bool>(
        'default_instant_feedback',
        aliasedName,
        true,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("default_instant_feedback" IN (0, 1))',
        ),
      );
  static const VerificationMeta _defaultCaseSensitiveMeta =
      const VerificationMeta('defaultCaseSensitive');
  @override
  late final GeneratedColumn<bool> defaultCaseSensitive = GeneratedColumn<bool>(
    'default_case_sensitive',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("default_case_sensitive" IN (0, 1))',
    ),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _lastPracticedAtMeta = const VerificationMeta(
    'lastPracticedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastPracticedAt =
      GeneratedColumn<DateTime>(
        'last_practiced_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    languageCode,
    title,
    description,
    sourceType,
    sourceName,
    sourceUrl,
    author,
    license,
    isFavorite,
    defaultExerciseType,
    defaultInputMode,
    defaultDensity,
    defaultParagraphsPerPart,
    defaultInstantFeedback,
    defaultCaseSensitive,
    createdAt,
    lastPracticedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'collections';
  @override
  VerificationContext validateIntegrity(
    Insertable<CollectionEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('language_code')) {
      context.handle(
        _languageCodeMeta,
        languageCode.isAcceptableOrUnknown(
          data['language_code']!,
          _languageCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_languageCodeMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('source_type')) {
      context.handle(
        _sourceTypeMeta,
        sourceType.isAcceptableOrUnknown(data['source_type']!, _sourceTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceTypeMeta);
    }
    if (data.containsKey('source_name')) {
      context.handle(
        _sourceNameMeta,
        sourceName.isAcceptableOrUnknown(data['source_name']!, _sourceNameMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceNameMeta);
    }
    if (data.containsKey('source_url')) {
      context.handle(
        _sourceUrlMeta,
        sourceUrl.isAcceptableOrUnknown(data['source_url']!, _sourceUrlMeta),
      );
    }
    if (data.containsKey('author')) {
      context.handle(
        _authorMeta,
        author.isAcceptableOrUnknown(data['author']!, _authorMeta),
      );
    }
    if (data.containsKey('license')) {
      context.handle(
        _licenseMeta,
        license.isAcceptableOrUnknown(data['license']!, _licenseMeta),
      );
    } else if (isInserting) {
      context.missing(_licenseMeta);
    }
    if (data.containsKey('is_favorite')) {
      context.handle(
        _isFavoriteMeta,
        isFavorite.isAcceptableOrUnknown(data['is_favorite']!, _isFavoriteMeta),
      );
    }
    if (data.containsKey('default_exercise_type')) {
      context.handle(
        _defaultExerciseTypeMeta,
        defaultExerciseType.isAcceptableOrUnknown(
          data['default_exercise_type']!,
          _defaultExerciseTypeMeta,
        ),
      );
    }
    if (data.containsKey('default_input_mode')) {
      context.handle(
        _defaultInputModeMeta,
        defaultInputMode.isAcceptableOrUnknown(
          data['default_input_mode']!,
          _defaultInputModeMeta,
        ),
      );
    }
    if (data.containsKey('default_density')) {
      context.handle(
        _defaultDensityMeta,
        defaultDensity.isAcceptableOrUnknown(
          data['default_density']!,
          _defaultDensityMeta,
        ),
      );
    }
    if (data.containsKey('default_paragraphs_per_part')) {
      context.handle(
        _defaultParagraphsPerPartMeta,
        defaultParagraphsPerPart.isAcceptableOrUnknown(
          data['default_paragraphs_per_part']!,
          _defaultParagraphsPerPartMeta,
        ),
      );
    }
    if (data.containsKey('default_instant_feedback')) {
      context.handle(
        _defaultInstantFeedbackMeta,
        defaultInstantFeedback.isAcceptableOrUnknown(
          data['default_instant_feedback']!,
          _defaultInstantFeedbackMeta,
        ),
      );
    }
    if (data.containsKey('default_case_sensitive')) {
      context.handle(
        _defaultCaseSensitiveMeta,
        defaultCaseSensitive.isAcceptableOrUnknown(
          data['default_case_sensitive']!,
          _defaultCaseSensitiveMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('last_practiced_at')) {
      context.handle(
        _lastPracticedAtMeta,
        lastPracticedAt.isAcceptableOrUnknown(
          data['last_practiced_at']!,
          _lastPracticedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {languageCode, sourceUrl},
  ];
  @override
  CollectionEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CollectionEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      languageCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language_code'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      sourceType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_type'],
      )!,
      sourceName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_name'],
      )!,
      sourceUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_url'],
      ),
      author: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author'],
      ),
      license: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}license'],
      )!,
      isFavorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_favorite'],
      )!,
      defaultExerciseType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}default_exercise_type'],
      ),
      defaultInputMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}default_input_mode'],
      ),
      defaultDensity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}default_density'],
      ),
      defaultParagraphsPerPart: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}default_paragraphs_per_part'],
      ),
      defaultInstantFeedback: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}default_instant_feedback'],
      ),
      defaultCaseSensitive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}default_case_sensitive'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      lastPracticedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_practiced_at'],
      ),
    );
  }

  @override
  $CollectionsTable createAlias(String alias) {
    return $CollectionsTable(attachedDatabase, alias);
  }
}

class CollectionEntry extends DataClass implements Insertable<CollectionEntry> {
  final int id;
  final String languageCode;
  final String title;
  final String? description;
  final String sourceType;
  final String sourceName;
  final String? sourceUrl;
  final String? author;
  final String license;
  final bool isFavorite;
  final String? defaultExerciseType;
  final String? defaultInputMode;
  final String? defaultDensity;
  final int? defaultParagraphsPerPart;
  final bool? defaultInstantFeedback;
  final bool? defaultCaseSensitive;
  final DateTime createdAt;
  final DateTime? lastPracticedAt;
  const CollectionEntry({
    required this.id,
    required this.languageCode,
    required this.title,
    this.description,
    required this.sourceType,
    required this.sourceName,
    this.sourceUrl,
    this.author,
    required this.license,
    required this.isFavorite,
    this.defaultExerciseType,
    this.defaultInputMode,
    this.defaultDensity,
    this.defaultParagraphsPerPart,
    this.defaultInstantFeedback,
    this.defaultCaseSensitive,
    required this.createdAt,
    this.lastPracticedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['language_code'] = Variable<String>(languageCode);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['source_type'] = Variable<String>(sourceType);
    map['source_name'] = Variable<String>(sourceName);
    if (!nullToAbsent || sourceUrl != null) {
      map['source_url'] = Variable<String>(sourceUrl);
    }
    if (!nullToAbsent || author != null) {
      map['author'] = Variable<String>(author);
    }
    map['license'] = Variable<String>(license);
    map['is_favorite'] = Variable<bool>(isFavorite);
    if (!nullToAbsent || defaultExerciseType != null) {
      map['default_exercise_type'] = Variable<String>(defaultExerciseType);
    }
    if (!nullToAbsent || defaultInputMode != null) {
      map['default_input_mode'] = Variable<String>(defaultInputMode);
    }
    if (!nullToAbsent || defaultDensity != null) {
      map['default_density'] = Variable<String>(defaultDensity);
    }
    if (!nullToAbsent || defaultParagraphsPerPart != null) {
      map['default_paragraphs_per_part'] = Variable<int>(
        defaultParagraphsPerPart,
      );
    }
    if (!nullToAbsent || defaultInstantFeedback != null) {
      map['default_instant_feedback'] = Variable<bool>(defaultInstantFeedback);
    }
    if (!nullToAbsent || defaultCaseSensitive != null) {
      map['default_case_sensitive'] = Variable<bool>(defaultCaseSensitive);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || lastPracticedAt != null) {
      map['last_practiced_at'] = Variable<DateTime>(lastPracticedAt);
    }
    return map;
  }

  CollectionsCompanion toCompanion(bool nullToAbsent) {
    return CollectionsCompanion(
      id: Value(id),
      languageCode: Value(languageCode),
      title: Value(title),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      sourceType: Value(sourceType),
      sourceName: Value(sourceName),
      sourceUrl: sourceUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceUrl),
      author: author == null && nullToAbsent
          ? const Value.absent()
          : Value(author),
      license: Value(license),
      isFavorite: Value(isFavorite),
      defaultExerciseType: defaultExerciseType == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultExerciseType),
      defaultInputMode: defaultInputMode == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultInputMode),
      defaultDensity: defaultDensity == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultDensity),
      defaultParagraphsPerPart: defaultParagraphsPerPart == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultParagraphsPerPart),
      defaultInstantFeedback: defaultInstantFeedback == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultInstantFeedback),
      defaultCaseSensitive: defaultCaseSensitive == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultCaseSensitive),
      createdAt: Value(createdAt),
      lastPracticedAt: lastPracticedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastPracticedAt),
    );
  }

  factory CollectionEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CollectionEntry(
      id: serializer.fromJson<int>(json['id']),
      languageCode: serializer.fromJson<String>(json['languageCode']),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String?>(json['description']),
      sourceType: serializer.fromJson<String>(json['sourceType']),
      sourceName: serializer.fromJson<String>(json['sourceName']),
      sourceUrl: serializer.fromJson<String?>(json['sourceUrl']),
      author: serializer.fromJson<String?>(json['author']),
      license: serializer.fromJson<String>(json['license']),
      isFavorite: serializer.fromJson<bool>(json['isFavorite']),
      defaultExerciseType: serializer.fromJson<String?>(
        json['defaultExerciseType'],
      ),
      defaultInputMode: serializer.fromJson<String?>(json['defaultInputMode']),
      defaultDensity: serializer.fromJson<String?>(json['defaultDensity']),
      defaultParagraphsPerPart: serializer.fromJson<int?>(
        json['defaultParagraphsPerPart'],
      ),
      defaultInstantFeedback: serializer.fromJson<bool?>(
        json['defaultInstantFeedback'],
      ),
      defaultCaseSensitive: serializer.fromJson<bool?>(
        json['defaultCaseSensitive'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      lastPracticedAt: serializer.fromJson<DateTime?>(json['lastPracticedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'languageCode': serializer.toJson<String>(languageCode),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String?>(description),
      'sourceType': serializer.toJson<String>(sourceType),
      'sourceName': serializer.toJson<String>(sourceName),
      'sourceUrl': serializer.toJson<String?>(sourceUrl),
      'author': serializer.toJson<String?>(author),
      'license': serializer.toJson<String>(license),
      'isFavorite': serializer.toJson<bool>(isFavorite),
      'defaultExerciseType': serializer.toJson<String?>(defaultExerciseType),
      'defaultInputMode': serializer.toJson<String?>(defaultInputMode),
      'defaultDensity': serializer.toJson<String?>(defaultDensity),
      'defaultParagraphsPerPart': serializer.toJson<int?>(
        defaultParagraphsPerPart,
      ),
      'defaultInstantFeedback': serializer.toJson<bool?>(
        defaultInstantFeedback,
      ),
      'defaultCaseSensitive': serializer.toJson<bool?>(defaultCaseSensitive),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'lastPracticedAt': serializer.toJson<DateTime?>(lastPracticedAt),
    };
  }

  CollectionEntry copyWith({
    int? id,
    String? languageCode,
    String? title,
    Value<String?> description = const Value.absent(),
    String? sourceType,
    String? sourceName,
    Value<String?> sourceUrl = const Value.absent(),
    Value<String?> author = const Value.absent(),
    String? license,
    bool? isFavorite,
    Value<String?> defaultExerciseType = const Value.absent(),
    Value<String?> defaultInputMode = const Value.absent(),
    Value<String?> defaultDensity = const Value.absent(),
    Value<int?> defaultParagraphsPerPart = const Value.absent(),
    Value<bool?> defaultInstantFeedback = const Value.absent(),
    Value<bool?> defaultCaseSensitive = const Value.absent(),
    DateTime? createdAt,
    Value<DateTime?> lastPracticedAt = const Value.absent(),
  }) => CollectionEntry(
    id: id ?? this.id,
    languageCode: languageCode ?? this.languageCode,
    title: title ?? this.title,
    description: description.present ? description.value : this.description,
    sourceType: sourceType ?? this.sourceType,
    sourceName: sourceName ?? this.sourceName,
    sourceUrl: sourceUrl.present ? sourceUrl.value : this.sourceUrl,
    author: author.present ? author.value : this.author,
    license: license ?? this.license,
    isFavorite: isFavorite ?? this.isFavorite,
    defaultExerciseType: defaultExerciseType.present
        ? defaultExerciseType.value
        : this.defaultExerciseType,
    defaultInputMode: defaultInputMode.present
        ? defaultInputMode.value
        : this.defaultInputMode,
    defaultDensity: defaultDensity.present
        ? defaultDensity.value
        : this.defaultDensity,
    defaultParagraphsPerPart: defaultParagraphsPerPart.present
        ? defaultParagraphsPerPart.value
        : this.defaultParagraphsPerPart,
    defaultInstantFeedback: defaultInstantFeedback.present
        ? defaultInstantFeedback.value
        : this.defaultInstantFeedback,
    defaultCaseSensitive: defaultCaseSensitive.present
        ? defaultCaseSensitive.value
        : this.defaultCaseSensitive,
    createdAt: createdAt ?? this.createdAt,
    lastPracticedAt: lastPracticedAt.present
        ? lastPracticedAt.value
        : this.lastPracticedAt,
  );
  CollectionEntry copyWithCompanion(CollectionsCompanion data) {
    return CollectionEntry(
      id: data.id.present ? data.id.value : this.id,
      languageCode: data.languageCode.present
          ? data.languageCode.value
          : this.languageCode,
      title: data.title.present ? data.title.value : this.title,
      description: data.description.present
          ? data.description.value
          : this.description,
      sourceType: data.sourceType.present
          ? data.sourceType.value
          : this.sourceType,
      sourceName: data.sourceName.present
          ? data.sourceName.value
          : this.sourceName,
      sourceUrl: data.sourceUrl.present ? data.sourceUrl.value : this.sourceUrl,
      author: data.author.present ? data.author.value : this.author,
      license: data.license.present ? data.license.value : this.license,
      isFavorite: data.isFavorite.present
          ? data.isFavorite.value
          : this.isFavorite,
      defaultExerciseType: data.defaultExerciseType.present
          ? data.defaultExerciseType.value
          : this.defaultExerciseType,
      defaultInputMode: data.defaultInputMode.present
          ? data.defaultInputMode.value
          : this.defaultInputMode,
      defaultDensity: data.defaultDensity.present
          ? data.defaultDensity.value
          : this.defaultDensity,
      defaultParagraphsPerPart: data.defaultParagraphsPerPart.present
          ? data.defaultParagraphsPerPart.value
          : this.defaultParagraphsPerPart,
      defaultInstantFeedback: data.defaultInstantFeedback.present
          ? data.defaultInstantFeedback.value
          : this.defaultInstantFeedback,
      defaultCaseSensitive: data.defaultCaseSensitive.present
          ? data.defaultCaseSensitive.value
          : this.defaultCaseSensitive,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      lastPracticedAt: data.lastPracticedAt.present
          ? data.lastPracticedAt.value
          : this.lastPracticedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CollectionEntry(')
          ..write('id: $id, ')
          ..write('languageCode: $languageCode, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('sourceType: $sourceType, ')
          ..write('sourceName: $sourceName, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('author: $author, ')
          ..write('license: $license, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('defaultExerciseType: $defaultExerciseType, ')
          ..write('defaultInputMode: $defaultInputMode, ')
          ..write('defaultDensity: $defaultDensity, ')
          ..write('defaultParagraphsPerPart: $defaultParagraphsPerPart, ')
          ..write('defaultInstantFeedback: $defaultInstantFeedback, ')
          ..write('defaultCaseSensitive: $defaultCaseSensitive, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastPracticedAt: $lastPracticedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    languageCode,
    title,
    description,
    sourceType,
    sourceName,
    sourceUrl,
    author,
    license,
    isFavorite,
    defaultExerciseType,
    defaultInputMode,
    defaultDensity,
    defaultParagraphsPerPart,
    defaultInstantFeedback,
    defaultCaseSensitive,
    createdAt,
    lastPracticedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CollectionEntry &&
          other.id == this.id &&
          other.languageCode == this.languageCode &&
          other.title == this.title &&
          other.description == this.description &&
          other.sourceType == this.sourceType &&
          other.sourceName == this.sourceName &&
          other.sourceUrl == this.sourceUrl &&
          other.author == this.author &&
          other.license == this.license &&
          other.isFavorite == this.isFavorite &&
          other.defaultExerciseType == this.defaultExerciseType &&
          other.defaultInputMode == this.defaultInputMode &&
          other.defaultDensity == this.defaultDensity &&
          other.defaultParagraphsPerPart == this.defaultParagraphsPerPart &&
          other.defaultInstantFeedback == this.defaultInstantFeedback &&
          other.defaultCaseSensitive == this.defaultCaseSensitive &&
          other.createdAt == this.createdAt &&
          other.lastPracticedAt == this.lastPracticedAt);
}

class CollectionsCompanion extends UpdateCompanion<CollectionEntry> {
  final Value<int> id;
  final Value<String> languageCode;
  final Value<String> title;
  final Value<String?> description;
  final Value<String> sourceType;
  final Value<String> sourceName;
  final Value<String?> sourceUrl;
  final Value<String?> author;
  final Value<String> license;
  final Value<bool> isFavorite;
  final Value<String?> defaultExerciseType;
  final Value<String?> defaultInputMode;
  final Value<String?> defaultDensity;
  final Value<int?> defaultParagraphsPerPart;
  final Value<bool?> defaultInstantFeedback;
  final Value<bool?> defaultCaseSensitive;
  final Value<DateTime> createdAt;
  final Value<DateTime?> lastPracticedAt;
  const CollectionsCompanion({
    this.id = const Value.absent(),
    this.languageCode = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.sourceType = const Value.absent(),
    this.sourceName = const Value.absent(),
    this.sourceUrl = const Value.absent(),
    this.author = const Value.absent(),
    this.license = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.defaultExerciseType = const Value.absent(),
    this.defaultInputMode = const Value.absent(),
    this.defaultDensity = const Value.absent(),
    this.defaultParagraphsPerPart = const Value.absent(),
    this.defaultInstantFeedback = const Value.absent(),
    this.defaultCaseSensitive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.lastPracticedAt = const Value.absent(),
  });
  CollectionsCompanion.insert({
    this.id = const Value.absent(),
    required String languageCode,
    required String title,
    this.description = const Value.absent(),
    required String sourceType,
    required String sourceName,
    this.sourceUrl = const Value.absent(),
    this.author = const Value.absent(),
    required String license,
    this.isFavorite = const Value.absent(),
    this.defaultExerciseType = const Value.absent(),
    this.defaultInputMode = const Value.absent(),
    this.defaultDensity = const Value.absent(),
    this.defaultParagraphsPerPart = const Value.absent(),
    this.defaultInstantFeedback = const Value.absent(),
    this.defaultCaseSensitive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.lastPracticedAt = const Value.absent(),
  }) : languageCode = Value(languageCode),
       title = Value(title),
       sourceType = Value(sourceType),
       sourceName = Value(sourceName),
       license = Value(license);
  static Insertable<CollectionEntry> custom({
    Expression<int>? id,
    Expression<String>? languageCode,
    Expression<String>? title,
    Expression<String>? description,
    Expression<String>? sourceType,
    Expression<String>? sourceName,
    Expression<String>? sourceUrl,
    Expression<String>? author,
    Expression<String>? license,
    Expression<bool>? isFavorite,
    Expression<String>? defaultExerciseType,
    Expression<String>? defaultInputMode,
    Expression<String>? defaultDensity,
    Expression<int>? defaultParagraphsPerPart,
    Expression<bool>? defaultInstantFeedback,
    Expression<bool>? defaultCaseSensitive,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? lastPracticedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (languageCode != null) 'language_code': languageCode,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (sourceType != null) 'source_type': sourceType,
      if (sourceName != null) 'source_name': sourceName,
      if (sourceUrl != null) 'source_url': sourceUrl,
      if (author != null) 'author': author,
      if (license != null) 'license': license,
      if (isFavorite != null) 'is_favorite': isFavorite,
      if (defaultExerciseType != null)
        'default_exercise_type': defaultExerciseType,
      if (defaultInputMode != null) 'default_input_mode': defaultInputMode,
      if (defaultDensity != null) 'default_density': defaultDensity,
      if (defaultParagraphsPerPart != null)
        'default_paragraphs_per_part': defaultParagraphsPerPart,
      if (defaultInstantFeedback != null)
        'default_instant_feedback': defaultInstantFeedback,
      if (defaultCaseSensitive != null)
        'default_case_sensitive': defaultCaseSensitive,
      if (createdAt != null) 'created_at': createdAt,
      if (lastPracticedAt != null) 'last_practiced_at': lastPracticedAt,
    });
  }

  CollectionsCompanion copyWith({
    Value<int>? id,
    Value<String>? languageCode,
    Value<String>? title,
    Value<String?>? description,
    Value<String>? sourceType,
    Value<String>? sourceName,
    Value<String?>? sourceUrl,
    Value<String?>? author,
    Value<String>? license,
    Value<bool>? isFavorite,
    Value<String?>? defaultExerciseType,
    Value<String?>? defaultInputMode,
    Value<String?>? defaultDensity,
    Value<int?>? defaultParagraphsPerPart,
    Value<bool?>? defaultInstantFeedback,
    Value<bool?>? defaultCaseSensitive,
    Value<DateTime>? createdAt,
    Value<DateTime?>? lastPracticedAt,
  }) {
    return CollectionsCompanion(
      id: id ?? this.id,
      languageCode: languageCode ?? this.languageCode,
      title: title ?? this.title,
      description: description ?? this.description,
      sourceType: sourceType ?? this.sourceType,
      sourceName: sourceName ?? this.sourceName,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      author: author ?? this.author,
      license: license ?? this.license,
      isFavorite: isFavorite ?? this.isFavorite,
      defaultExerciseType: defaultExerciseType ?? this.defaultExerciseType,
      defaultInputMode: defaultInputMode ?? this.defaultInputMode,
      defaultDensity: defaultDensity ?? this.defaultDensity,
      defaultParagraphsPerPart:
          defaultParagraphsPerPart ?? this.defaultParagraphsPerPart,
      defaultInstantFeedback:
          defaultInstantFeedback ?? this.defaultInstantFeedback,
      defaultCaseSensitive: defaultCaseSensitive ?? this.defaultCaseSensitive,
      createdAt: createdAt ?? this.createdAt,
      lastPracticedAt: lastPracticedAt ?? this.lastPracticedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (languageCode.present) {
      map['language_code'] = Variable<String>(languageCode.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (sourceType.present) {
      map['source_type'] = Variable<String>(sourceType.value);
    }
    if (sourceName.present) {
      map['source_name'] = Variable<String>(sourceName.value);
    }
    if (sourceUrl.present) {
      map['source_url'] = Variable<String>(sourceUrl.value);
    }
    if (author.present) {
      map['author'] = Variable<String>(author.value);
    }
    if (license.present) {
      map['license'] = Variable<String>(license.value);
    }
    if (isFavorite.present) {
      map['is_favorite'] = Variable<bool>(isFavorite.value);
    }
    if (defaultExerciseType.present) {
      map['default_exercise_type'] = Variable<String>(
        defaultExerciseType.value,
      );
    }
    if (defaultInputMode.present) {
      map['default_input_mode'] = Variable<String>(defaultInputMode.value);
    }
    if (defaultDensity.present) {
      map['default_density'] = Variable<String>(defaultDensity.value);
    }
    if (defaultParagraphsPerPart.present) {
      map['default_paragraphs_per_part'] = Variable<int>(
        defaultParagraphsPerPart.value,
      );
    }
    if (defaultInstantFeedback.present) {
      map['default_instant_feedback'] = Variable<bool>(
        defaultInstantFeedback.value,
      );
    }
    if (defaultCaseSensitive.present) {
      map['default_case_sensitive'] = Variable<bool>(
        defaultCaseSensitive.value,
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (lastPracticedAt.present) {
      map['last_practiced_at'] = Variable<DateTime>(lastPracticedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CollectionsCompanion(')
          ..write('id: $id, ')
          ..write('languageCode: $languageCode, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('sourceType: $sourceType, ')
          ..write('sourceName: $sourceName, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('author: $author, ')
          ..write('license: $license, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('defaultExerciseType: $defaultExerciseType, ')
          ..write('defaultInputMode: $defaultInputMode, ')
          ..write('defaultDensity: $defaultDensity, ')
          ..write('defaultParagraphsPerPart: $defaultParagraphsPerPart, ')
          ..write('defaultInstantFeedback: $defaultInstantFeedback, ')
          ..write('defaultCaseSensitive: $defaultCaseSensitive, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastPracticedAt: $lastPracticedAt')
          ..write(')'))
        .toString();
  }
}

class $CollectionChaptersTable extends CollectionChapters
    with TableInfo<$CollectionChaptersTable, CollectionChapter> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CollectionChaptersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _collectionIdMeta = const VerificationMeta(
    'collectionId',
  );
  @override
  late final GeneratedColumn<int> collectionId = GeneratedColumn<int>(
    'collection_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chapterOrderMeta = const VerificationMeta(
    'chapterOrder',
  );
  @override
  late final GeneratedColumn<int> chapterOrder = GeneratedColumn<int>(
    'chapter_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceUrlMeta = const VerificationMeta(
    'sourceUrl',
  );
  @override
  late final GeneratedColumn<String> sourceUrl = GeneratedColumn<String>(
    'source_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _textIdMeta = const VerificationMeta('textId');
  @override
  late final GeneratedColumn<int> textId = GeneratedColumn<int>(
    'text_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    collectionId,
    chapterOrder,
    title,
    sourceUrl,
    textId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'collection_chapters';
  @override
  VerificationContext validateIntegrity(
    Insertable<CollectionChapter> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('collection_id')) {
      context.handle(
        _collectionIdMeta,
        collectionId.isAcceptableOrUnknown(
          data['collection_id']!,
          _collectionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_collectionIdMeta);
    }
    if (data.containsKey('chapter_order')) {
      context.handle(
        _chapterOrderMeta,
        chapterOrder.isAcceptableOrUnknown(
          data['chapter_order']!,
          _chapterOrderMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_chapterOrderMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('source_url')) {
      context.handle(
        _sourceUrlMeta,
        sourceUrl.isAcceptableOrUnknown(data['source_url']!, _sourceUrlMeta),
      );
    }
    if (data.containsKey('text_id')) {
      context.handle(
        _textIdMeta,
        textId.isAcceptableOrUnknown(data['text_id']!, _textIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CollectionChapter map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CollectionChapter(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      collectionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}collection_id'],
      )!,
      chapterOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chapter_order'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      sourceUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_url'],
      ),
      textId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}text_id'],
      ),
    );
  }

  @override
  $CollectionChaptersTable createAlias(String alias) {
    return $CollectionChaptersTable(attachedDatabase, alias);
  }
}

class CollectionChapter extends DataClass
    implements Insertable<CollectionChapter> {
  final int id;
  final int collectionId;
  final int chapterOrder;
  final String title;
  final String? sourceUrl;
  final int? textId;
  const CollectionChapter({
    required this.id,
    required this.collectionId,
    required this.chapterOrder,
    required this.title,
    this.sourceUrl,
    this.textId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['collection_id'] = Variable<int>(collectionId);
    map['chapter_order'] = Variable<int>(chapterOrder);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || sourceUrl != null) {
      map['source_url'] = Variable<String>(sourceUrl);
    }
    if (!nullToAbsent || textId != null) {
      map['text_id'] = Variable<int>(textId);
    }
    return map;
  }

  CollectionChaptersCompanion toCompanion(bool nullToAbsent) {
    return CollectionChaptersCompanion(
      id: Value(id),
      collectionId: Value(collectionId),
      chapterOrder: Value(chapterOrder),
      title: Value(title),
      sourceUrl: sourceUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceUrl),
      textId: textId == null && nullToAbsent
          ? const Value.absent()
          : Value(textId),
    );
  }

  factory CollectionChapter.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CollectionChapter(
      id: serializer.fromJson<int>(json['id']),
      collectionId: serializer.fromJson<int>(json['collectionId']),
      chapterOrder: serializer.fromJson<int>(json['chapterOrder']),
      title: serializer.fromJson<String>(json['title']),
      sourceUrl: serializer.fromJson<String?>(json['sourceUrl']),
      textId: serializer.fromJson<int?>(json['textId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'collectionId': serializer.toJson<int>(collectionId),
      'chapterOrder': serializer.toJson<int>(chapterOrder),
      'title': serializer.toJson<String>(title),
      'sourceUrl': serializer.toJson<String?>(sourceUrl),
      'textId': serializer.toJson<int?>(textId),
    };
  }

  CollectionChapter copyWith({
    int? id,
    int? collectionId,
    int? chapterOrder,
    String? title,
    Value<String?> sourceUrl = const Value.absent(),
    Value<int?> textId = const Value.absent(),
  }) => CollectionChapter(
    id: id ?? this.id,
    collectionId: collectionId ?? this.collectionId,
    chapterOrder: chapterOrder ?? this.chapterOrder,
    title: title ?? this.title,
    sourceUrl: sourceUrl.present ? sourceUrl.value : this.sourceUrl,
    textId: textId.present ? textId.value : this.textId,
  );
  CollectionChapter copyWithCompanion(CollectionChaptersCompanion data) {
    return CollectionChapter(
      id: data.id.present ? data.id.value : this.id,
      collectionId: data.collectionId.present
          ? data.collectionId.value
          : this.collectionId,
      chapterOrder: data.chapterOrder.present
          ? data.chapterOrder.value
          : this.chapterOrder,
      title: data.title.present ? data.title.value : this.title,
      sourceUrl: data.sourceUrl.present ? data.sourceUrl.value : this.sourceUrl,
      textId: data.textId.present ? data.textId.value : this.textId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CollectionChapter(')
          ..write('id: $id, ')
          ..write('collectionId: $collectionId, ')
          ..write('chapterOrder: $chapterOrder, ')
          ..write('title: $title, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('textId: $textId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, collectionId, chapterOrder, title, sourceUrl, textId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CollectionChapter &&
          other.id == this.id &&
          other.collectionId == this.collectionId &&
          other.chapterOrder == this.chapterOrder &&
          other.title == this.title &&
          other.sourceUrl == this.sourceUrl &&
          other.textId == this.textId);
}

class CollectionChaptersCompanion extends UpdateCompanion<CollectionChapter> {
  final Value<int> id;
  final Value<int> collectionId;
  final Value<int> chapterOrder;
  final Value<String> title;
  final Value<String?> sourceUrl;
  final Value<int?> textId;
  const CollectionChaptersCompanion({
    this.id = const Value.absent(),
    this.collectionId = const Value.absent(),
    this.chapterOrder = const Value.absent(),
    this.title = const Value.absent(),
    this.sourceUrl = const Value.absent(),
    this.textId = const Value.absent(),
  });
  CollectionChaptersCompanion.insert({
    this.id = const Value.absent(),
    required int collectionId,
    required int chapterOrder,
    required String title,
    this.sourceUrl = const Value.absent(),
    this.textId = const Value.absent(),
  }) : collectionId = Value(collectionId),
       chapterOrder = Value(chapterOrder),
       title = Value(title);
  static Insertable<CollectionChapter> custom({
    Expression<int>? id,
    Expression<int>? collectionId,
    Expression<int>? chapterOrder,
    Expression<String>? title,
    Expression<String>? sourceUrl,
    Expression<int>? textId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (collectionId != null) 'collection_id': collectionId,
      if (chapterOrder != null) 'chapter_order': chapterOrder,
      if (title != null) 'title': title,
      if (sourceUrl != null) 'source_url': sourceUrl,
      if (textId != null) 'text_id': textId,
    });
  }

  CollectionChaptersCompanion copyWith({
    Value<int>? id,
    Value<int>? collectionId,
    Value<int>? chapterOrder,
    Value<String>? title,
    Value<String?>? sourceUrl,
    Value<int?>? textId,
  }) {
    return CollectionChaptersCompanion(
      id: id ?? this.id,
      collectionId: collectionId ?? this.collectionId,
      chapterOrder: chapterOrder ?? this.chapterOrder,
      title: title ?? this.title,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      textId: textId ?? this.textId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (collectionId.present) {
      map['collection_id'] = Variable<int>(collectionId.value);
    }
    if (chapterOrder.present) {
      map['chapter_order'] = Variable<int>(chapterOrder.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (sourceUrl.present) {
      map['source_url'] = Variable<String>(sourceUrl.value);
    }
    if (textId.present) {
      map['text_id'] = Variable<int>(textId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CollectionChaptersCompanion(')
          ..write('id: $id, ')
          ..write('collectionId: $collectionId, ')
          ..write('chapterOrder: $chapterOrder, ')
          ..write('title: $title, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('textId: $textId')
          ..write(')'))
        .toString();
  }
}

class $TestSessionsTable extends TestSessions
    with TableInfo<$TestSessionsTable, TestSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TestSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _textIdMeta = const VerificationMeta('textId');
  @override
  late final GeneratedColumn<int> textId = GeneratedColumn<int>(
    'text_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _languageCodeMeta = const VerificationMeta(
    'languageCode',
  );
  @override
  late final GeneratedColumn<String> languageCode = GeneratedColumn<String>(
    'language_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _exerciseTypeMeta = const VerificationMeta(
    'exerciseType',
  );
  @override
  late final GeneratedColumn<String> exerciseType = GeneratedColumn<String>(
    'exercise_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _inputModeMeta = const VerificationMeta(
    'inputMode',
  );
  @override
  late final GeneratedColumn<String> inputMode = GeneratedColumn<String>(
    'input_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _densityMeta = const VerificationMeta(
    'density',
  );
  @override
  late final GeneratedColumn<String> density = GeneratedColumn<String>(
    'density',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cefrLevelMeta = const VerificationMeta(
    'cefrLevel',
  );
  @override
  late final GeneratedColumn<String> cefrLevel = GeneratedColumn<String>(
    'cefr_level',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 2,
      maxTextLength: 2,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalItemsMeta = const VerificationMeta(
    'totalItems',
  );
  @override
  late final GeneratedColumn<int> totalItems = GeneratedColumn<int>(
    'total_items',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _correctFirstTryMeta = const VerificationMeta(
    'correctFirstTry',
  );
  @override
  late final GeneratedColumn<int> correctFirstTry = GeneratedColumn<int>(
    'correct_first_try',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _correctFinalMeta = const VerificationMeta(
    'correctFinal',
  );
  @override
  late final GeneratedColumn<int> correctFinal = GeneratedColumn<int>(
    'correct_final',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hintsUsedMeta = const VerificationMeta(
    'hintsUsed',
  );
  @override
  late final GeneratedColumn<int> hintsUsed = GeneratedColumn<int>(
    'hints_used',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _durationSecondsMeta = const VerificationMeta(
    'durationSeconds',
  );
  @override
  late final GeneratedColumn<int> durationSeconds = GeneratedColumn<int>(
    'duration_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _snapshotJsonMeta = const VerificationMeta(
    'snapshotJson',
  );
  @override
  late final GeneratedColumn<String> snapshotJson = GeneratedColumn<String>(
    'snapshot_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    textId,
    languageCode,
    exerciseType,
    inputMode,
    density,
    cefrLevel,
    status,
    totalItems,
    correctFirstTry,
    correctFinal,
    hintsUsed,
    durationSeconds,
    snapshotJson,
    startedAt,
    completedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'test_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<TestSession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('text_id')) {
      context.handle(
        _textIdMeta,
        textId.isAcceptableOrUnknown(data['text_id']!, _textIdMeta),
      );
    } else if (isInserting) {
      context.missing(_textIdMeta);
    }
    if (data.containsKey('language_code')) {
      context.handle(
        _languageCodeMeta,
        languageCode.isAcceptableOrUnknown(
          data['language_code']!,
          _languageCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_languageCodeMeta);
    }
    if (data.containsKey('exercise_type')) {
      context.handle(
        _exerciseTypeMeta,
        exerciseType.isAcceptableOrUnknown(
          data['exercise_type']!,
          _exerciseTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_exerciseTypeMeta);
    }
    if (data.containsKey('input_mode')) {
      context.handle(
        _inputModeMeta,
        inputMode.isAcceptableOrUnknown(data['input_mode']!, _inputModeMeta),
      );
    } else if (isInserting) {
      context.missing(_inputModeMeta);
    }
    if (data.containsKey('density')) {
      context.handle(
        _densityMeta,
        density.isAcceptableOrUnknown(data['density']!, _densityMeta),
      );
    } else if (isInserting) {
      context.missing(_densityMeta);
    }
    if (data.containsKey('cefr_level')) {
      context.handle(
        _cefrLevelMeta,
        cefrLevel.isAcceptableOrUnknown(data['cefr_level']!, _cefrLevelMeta),
      );
    } else if (isInserting) {
      context.missing(_cefrLevelMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('total_items')) {
      context.handle(
        _totalItemsMeta,
        totalItems.isAcceptableOrUnknown(data['total_items']!, _totalItemsMeta),
      );
    } else if (isInserting) {
      context.missing(_totalItemsMeta);
    }
    if (data.containsKey('correct_first_try')) {
      context.handle(
        _correctFirstTryMeta,
        correctFirstTry.isAcceptableOrUnknown(
          data['correct_first_try']!,
          _correctFirstTryMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_correctFirstTryMeta);
    }
    if (data.containsKey('correct_final')) {
      context.handle(
        _correctFinalMeta,
        correctFinal.isAcceptableOrUnknown(
          data['correct_final']!,
          _correctFinalMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_correctFinalMeta);
    }
    if (data.containsKey('hints_used')) {
      context.handle(
        _hintsUsedMeta,
        hintsUsed.isAcceptableOrUnknown(data['hints_used']!, _hintsUsedMeta),
      );
    }
    if (data.containsKey('duration_seconds')) {
      context.handle(
        _durationSecondsMeta,
        durationSeconds.isAcceptableOrUnknown(
          data['duration_seconds']!,
          _durationSecondsMeta,
        ),
      );
    }
    if (data.containsKey('snapshot_json')) {
      context.handle(
        _snapshotJsonMeta,
        snapshotJson.isAcceptableOrUnknown(
          data['snapshot_json']!,
          _snapshotJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_snapshotJsonMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TestSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TestSession(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      textId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}text_id'],
      )!,
      languageCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language_code'],
      )!,
      exerciseType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_type'],
      )!,
      inputMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}input_mode'],
      )!,
      density: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}density'],
      )!,
      cefrLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cefr_level'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      totalItems: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_items'],
      )!,
      correctFirstTry: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}correct_first_try'],
      )!,
      correctFinal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}correct_final'],
      )!,
      hintsUsed: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hints_used'],
      )!,
      durationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_seconds'],
      )!,
      snapshotJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}snapshot_json'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
    );
  }

  @override
  $TestSessionsTable createAlias(String alias) {
    return $TestSessionsTable(attachedDatabase, alias);
  }
}

class TestSession extends DataClass implements Insertable<TestSession> {
  final int id;
  final int textId;
  final String languageCode;
  final String exerciseType;
  final String inputMode;
  final String density;
  final String cefrLevel;
  final String status;
  final int totalItems;
  final int correctFirstTry;
  final int correctFinal;
  final int hintsUsed;
  final int durationSeconds;
  final String snapshotJson;
  final DateTime startedAt;
  final DateTime? completedAt;
  const TestSession({
    required this.id,
    required this.textId,
    required this.languageCode,
    required this.exerciseType,
    required this.inputMode,
    required this.density,
    required this.cefrLevel,
    required this.status,
    required this.totalItems,
    required this.correctFirstTry,
    required this.correctFinal,
    required this.hintsUsed,
    required this.durationSeconds,
    required this.snapshotJson,
    required this.startedAt,
    this.completedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['text_id'] = Variable<int>(textId);
    map['language_code'] = Variable<String>(languageCode);
    map['exercise_type'] = Variable<String>(exerciseType);
    map['input_mode'] = Variable<String>(inputMode);
    map['density'] = Variable<String>(density);
    map['cefr_level'] = Variable<String>(cefrLevel);
    map['status'] = Variable<String>(status);
    map['total_items'] = Variable<int>(totalItems);
    map['correct_first_try'] = Variable<int>(correctFirstTry);
    map['correct_final'] = Variable<int>(correctFinal);
    map['hints_used'] = Variable<int>(hintsUsed);
    map['duration_seconds'] = Variable<int>(durationSeconds);
    map['snapshot_json'] = Variable<String>(snapshotJson);
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    return map;
  }

  TestSessionsCompanion toCompanion(bool nullToAbsent) {
    return TestSessionsCompanion(
      id: Value(id),
      textId: Value(textId),
      languageCode: Value(languageCode),
      exerciseType: Value(exerciseType),
      inputMode: Value(inputMode),
      density: Value(density),
      cefrLevel: Value(cefrLevel),
      status: Value(status),
      totalItems: Value(totalItems),
      correctFirstTry: Value(correctFirstTry),
      correctFinal: Value(correctFinal),
      hintsUsed: Value(hintsUsed),
      durationSeconds: Value(durationSeconds),
      snapshotJson: Value(snapshotJson),
      startedAt: Value(startedAt),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
    );
  }

  factory TestSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TestSession(
      id: serializer.fromJson<int>(json['id']),
      textId: serializer.fromJson<int>(json['textId']),
      languageCode: serializer.fromJson<String>(json['languageCode']),
      exerciseType: serializer.fromJson<String>(json['exerciseType']),
      inputMode: serializer.fromJson<String>(json['inputMode']),
      density: serializer.fromJson<String>(json['density']),
      cefrLevel: serializer.fromJson<String>(json['cefrLevel']),
      status: serializer.fromJson<String>(json['status']),
      totalItems: serializer.fromJson<int>(json['totalItems']),
      correctFirstTry: serializer.fromJson<int>(json['correctFirstTry']),
      correctFinal: serializer.fromJson<int>(json['correctFinal']),
      hintsUsed: serializer.fromJson<int>(json['hintsUsed']),
      durationSeconds: serializer.fromJson<int>(json['durationSeconds']),
      snapshotJson: serializer.fromJson<String>(json['snapshotJson']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'textId': serializer.toJson<int>(textId),
      'languageCode': serializer.toJson<String>(languageCode),
      'exerciseType': serializer.toJson<String>(exerciseType),
      'inputMode': serializer.toJson<String>(inputMode),
      'density': serializer.toJson<String>(density),
      'cefrLevel': serializer.toJson<String>(cefrLevel),
      'status': serializer.toJson<String>(status),
      'totalItems': serializer.toJson<int>(totalItems),
      'correctFirstTry': serializer.toJson<int>(correctFirstTry),
      'correctFinal': serializer.toJson<int>(correctFinal),
      'hintsUsed': serializer.toJson<int>(hintsUsed),
      'durationSeconds': serializer.toJson<int>(durationSeconds),
      'snapshotJson': serializer.toJson<String>(snapshotJson),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
    };
  }

  TestSession copyWith({
    int? id,
    int? textId,
    String? languageCode,
    String? exerciseType,
    String? inputMode,
    String? density,
    String? cefrLevel,
    String? status,
    int? totalItems,
    int? correctFirstTry,
    int? correctFinal,
    int? hintsUsed,
    int? durationSeconds,
    String? snapshotJson,
    DateTime? startedAt,
    Value<DateTime?> completedAt = const Value.absent(),
  }) => TestSession(
    id: id ?? this.id,
    textId: textId ?? this.textId,
    languageCode: languageCode ?? this.languageCode,
    exerciseType: exerciseType ?? this.exerciseType,
    inputMode: inputMode ?? this.inputMode,
    density: density ?? this.density,
    cefrLevel: cefrLevel ?? this.cefrLevel,
    status: status ?? this.status,
    totalItems: totalItems ?? this.totalItems,
    correctFirstTry: correctFirstTry ?? this.correctFirstTry,
    correctFinal: correctFinal ?? this.correctFinal,
    hintsUsed: hintsUsed ?? this.hintsUsed,
    durationSeconds: durationSeconds ?? this.durationSeconds,
    snapshotJson: snapshotJson ?? this.snapshotJson,
    startedAt: startedAt ?? this.startedAt,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
  );
  TestSession copyWithCompanion(TestSessionsCompanion data) {
    return TestSession(
      id: data.id.present ? data.id.value : this.id,
      textId: data.textId.present ? data.textId.value : this.textId,
      languageCode: data.languageCode.present
          ? data.languageCode.value
          : this.languageCode,
      exerciseType: data.exerciseType.present
          ? data.exerciseType.value
          : this.exerciseType,
      inputMode: data.inputMode.present ? data.inputMode.value : this.inputMode,
      density: data.density.present ? data.density.value : this.density,
      cefrLevel: data.cefrLevel.present ? data.cefrLevel.value : this.cefrLevel,
      status: data.status.present ? data.status.value : this.status,
      totalItems: data.totalItems.present
          ? data.totalItems.value
          : this.totalItems,
      correctFirstTry: data.correctFirstTry.present
          ? data.correctFirstTry.value
          : this.correctFirstTry,
      correctFinal: data.correctFinal.present
          ? data.correctFinal.value
          : this.correctFinal,
      hintsUsed: data.hintsUsed.present ? data.hintsUsed.value : this.hintsUsed,
      durationSeconds: data.durationSeconds.present
          ? data.durationSeconds.value
          : this.durationSeconds,
      snapshotJson: data.snapshotJson.present
          ? data.snapshotJson.value
          : this.snapshotJson,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TestSession(')
          ..write('id: $id, ')
          ..write('textId: $textId, ')
          ..write('languageCode: $languageCode, ')
          ..write('exerciseType: $exerciseType, ')
          ..write('inputMode: $inputMode, ')
          ..write('density: $density, ')
          ..write('cefrLevel: $cefrLevel, ')
          ..write('status: $status, ')
          ..write('totalItems: $totalItems, ')
          ..write('correctFirstTry: $correctFirstTry, ')
          ..write('correctFinal: $correctFinal, ')
          ..write('hintsUsed: $hintsUsed, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('snapshotJson: $snapshotJson, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    textId,
    languageCode,
    exerciseType,
    inputMode,
    density,
    cefrLevel,
    status,
    totalItems,
    correctFirstTry,
    correctFinal,
    hintsUsed,
    durationSeconds,
    snapshotJson,
    startedAt,
    completedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TestSession &&
          other.id == this.id &&
          other.textId == this.textId &&
          other.languageCode == this.languageCode &&
          other.exerciseType == this.exerciseType &&
          other.inputMode == this.inputMode &&
          other.density == this.density &&
          other.cefrLevel == this.cefrLevel &&
          other.status == this.status &&
          other.totalItems == this.totalItems &&
          other.correctFirstTry == this.correctFirstTry &&
          other.correctFinal == this.correctFinal &&
          other.hintsUsed == this.hintsUsed &&
          other.durationSeconds == this.durationSeconds &&
          other.snapshotJson == this.snapshotJson &&
          other.startedAt == this.startedAt &&
          other.completedAt == this.completedAt);
}

class TestSessionsCompanion extends UpdateCompanion<TestSession> {
  final Value<int> id;
  final Value<int> textId;
  final Value<String> languageCode;
  final Value<String> exerciseType;
  final Value<String> inputMode;
  final Value<String> density;
  final Value<String> cefrLevel;
  final Value<String> status;
  final Value<int> totalItems;
  final Value<int> correctFirstTry;
  final Value<int> correctFinal;
  final Value<int> hintsUsed;
  final Value<int> durationSeconds;
  final Value<String> snapshotJson;
  final Value<DateTime> startedAt;
  final Value<DateTime?> completedAt;
  const TestSessionsCompanion({
    this.id = const Value.absent(),
    this.textId = const Value.absent(),
    this.languageCode = const Value.absent(),
    this.exerciseType = const Value.absent(),
    this.inputMode = const Value.absent(),
    this.density = const Value.absent(),
    this.cefrLevel = const Value.absent(),
    this.status = const Value.absent(),
    this.totalItems = const Value.absent(),
    this.correctFirstTry = const Value.absent(),
    this.correctFinal = const Value.absent(),
    this.hintsUsed = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.snapshotJson = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
  });
  TestSessionsCompanion.insert({
    this.id = const Value.absent(),
    required int textId,
    required String languageCode,
    required String exerciseType,
    required String inputMode,
    required String density,
    required String cefrLevel,
    required String status,
    required int totalItems,
    required int correctFirstTry,
    required int correctFinal,
    this.hintsUsed = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    required String snapshotJson,
    this.startedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
  }) : textId = Value(textId),
       languageCode = Value(languageCode),
       exerciseType = Value(exerciseType),
       inputMode = Value(inputMode),
       density = Value(density),
       cefrLevel = Value(cefrLevel),
       status = Value(status),
       totalItems = Value(totalItems),
       correctFirstTry = Value(correctFirstTry),
       correctFinal = Value(correctFinal),
       snapshotJson = Value(snapshotJson);
  static Insertable<TestSession> custom({
    Expression<int>? id,
    Expression<int>? textId,
    Expression<String>? languageCode,
    Expression<String>? exerciseType,
    Expression<String>? inputMode,
    Expression<String>? density,
    Expression<String>? cefrLevel,
    Expression<String>? status,
    Expression<int>? totalItems,
    Expression<int>? correctFirstTry,
    Expression<int>? correctFinal,
    Expression<int>? hintsUsed,
    Expression<int>? durationSeconds,
    Expression<String>? snapshotJson,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? completedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (textId != null) 'text_id': textId,
      if (languageCode != null) 'language_code': languageCode,
      if (exerciseType != null) 'exercise_type': exerciseType,
      if (inputMode != null) 'input_mode': inputMode,
      if (density != null) 'density': density,
      if (cefrLevel != null) 'cefr_level': cefrLevel,
      if (status != null) 'status': status,
      if (totalItems != null) 'total_items': totalItems,
      if (correctFirstTry != null) 'correct_first_try': correctFirstTry,
      if (correctFinal != null) 'correct_final': correctFinal,
      if (hintsUsed != null) 'hints_used': hintsUsed,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
      if (snapshotJson != null) 'snapshot_json': snapshotJson,
      if (startedAt != null) 'started_at': startedAt,
      if (completedAt != null) 'completed_at': completedAt,
    });
  }

  TestSessionsCompanion copyWith({
    Value<int>? id,
    Value<int>? textId,
    Value<String>? languageCode,
    Value<String>? exerciseType,
    Value<String>? inputMode,
    Value<String>? density,
    Value<String>? cefrLevel,
    Value<String>? status,
    Value<int>? totalItems,
    Value<int>? correctFirstTry,
    Value<int>? correctFinal,
    Value<int>? hintsUsed,
    Value<int>? durationSeconds,
    Value<String>? snapshotJson,
    Value<DateTime>? startedAt,
    Value<DateTime?>? completedAt,
  }) {
    return TestSessionsCompanion(
      id: id ?? this.id,
      textId: textId ?? this.textId,
      languageCode: languageCode ?? this.languageCode,
      exerciseType: exerciseType ?? this.exerciseType,
      inputMode: inputMode ?? this.inputMode,
      density: density ?? this.density,
      cefrLevel: cefrLevel ?? this.cefrLevel,
      status: status ?? this.status,
      totalItems: totalItems ?? this.totalItems,
      correctFirstTry: correctFirstTry ?? this.correctFirstTry,
      correctFinal: correctFinal ?? this.correctFinal,
      hintsUsed: hintsUsed ?? this.hintsUsed,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      snapshotJson: snapshotJson ?? this.snapshotJson,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (textId.present) {
      map['text_id'] = Variable<int>(textId.value);
    }
    if (languageCode.present) {
      map['language_code'] = Variable<String>(languageCode.value);
    }
    if (exerciseType.present) {
      map['exercise_type'] = Variable<String>(exerciseType.value);
    }
    if (inputMode.present) {
      map['input_mode'] = Variable<String>(inputMode.value);
    }
    if (density.present) {
      map['density'] = Variable<String>(density.value);
    }
    if (cefrLevel.present) {
      map['cefr_level'] = Variable<String>(cefrLevel.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (totalItems.present) {
      map['total_items'] = Variable<int>(totalItems.value);
    }
    if (correctFirstTry.present) {
      map['correct_first_try'] = Variable<int>(correctFirstTry.value);
    }
    if (correctFinal.present) {
      map['correct_final'] = Variable<int>(correctFinal.value);
    }
    if (hintsUsed.present) {
      map['hints_used'] = Variable<int>(hintsUsed.value);
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<int>(durationSeconds.value);
    }
    if (snapshotJson.present) {
      map['snapshot_json'] = Variable<String>(snapshotJson.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TestSessionsCompanion(')
          ..write('id: $id, ')
          ..write('textId: $textId, ')
          ..write('languageCode: $languageCode, ')
          ..write('exerciseType: $exerciseType, ')
          ..write('inputMode: $inputMode, ')
          ..write('density: $density, ')
          ..write('cefrLevel: $cefrLevel, ')
          ..write('status: $status, ')
          ..write('totalItems: $totalItems, ')
          ..write('correctFirstTry: $correctFirstTry, ')
          ..write('correctFinal: $correctFinal, ')
          ..write('hintsUsed: $hintsUsed, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('snapshotJson: $snapshotJson, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }
}

class $AttemptItemsTable extends AttemptItems
    with TableInfo<$AttemptItemsTable, AttemptItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AttemptItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<int> sessionId = GeneratedColumn<int>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemIndexMeta = const VerificationMeta(
    'itemIndex',
  );
  @override
  late final GeneratedColumn<int> itemIndex = GeneratedColumn<int>(
    'item_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expectedAnswerMeta = const VerificationMeta(
    'expectedAnswer',
  );
  @override
  late final GeneratedColumn<String> expectedAnswer = GeneratedColumn<String>(
    'expected_answer',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userAnswerMeta = const VerificationMeta(
    'userAnswer',
  );
  @override
  late final GeneratedColumn<String> userAnswer = GeneratedColumn<String>(
    'user_answer',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isCorrectMeta = const VerificationMeta(
    'isCorrect',
  );
  @override
  late final GeneratedColumn<bool> isCorrect = GeneratedColumn<bool>(
    'is_correct',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_correct" IN (0, 1))',
    ),
  );
  static const VerificationMeta _usedHintMeta = const VerificationMeta(
    'usedHint',
  );
  @override
  late final GeneratedColumn<bool> usedHint = GeneratedColumn<bool>(
    'used_hint',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("used_hint" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _attemptsCountMeta = const VerificationMeta(
    'attemptsCount',
  );
  @override
  late final GeneratedColumn<int> attemptsCount = GeneratedColumn<int>(
    'attempts_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionId,
    itemIndex,
    expectedAnswer,
    userAnswer,
    isCorrect,
    usedHint,
    attemptsCount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attempt_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<AttemptItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('item_index')) {
      context.handle(
        _itemIndexMeta,
        itemIndex.isAcceptableOrUnknown(data['item_index']!, _itemIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIndexMeta);
    }
    if (data.containsKey('expected_answer')) {
      context.handle(
        _expectedAnswerMeta,
        expectedAnswer.isAcceptableOrUnknown(
          data['expected_answer']!,
          _expectedAnswerMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_expectedAnswerMeta);
    }
    if (data.containsKey('user_answer')) {
      context.handle(
        _userAnswerMeta,
        userAnswer.isAcceptableOrUnknown(data['user_answer']!, _userAnswerMeta),
      );
    } else if (isInserting) {
      context.missing(_userAnswerMeta);
    }
    if (data.containsKey('is_correct')) {
      context.handle(
        _isCorrectMeta,
        isCorrect.isAcceptableOrUnknown(data['is_correct']!, _isCorrectMeta),
      );
    } else if (isInserting) {
      context.missing(_isCorrectMeta);
    }
    if (data.containsKey('used_hint')) {
      context.handle(
        _usedHintMeta,
        usedHint.isAcceptableOrUnknown(data['used_hint']!, _usedHintMeta),
      );
    }
    if (data.containsKey('attempts_count')) {
      context.handle(
        _attemptsCountMeta,
        attemptsCount.isAcceptableOrUnknown(
          data['attempts_count']!,
          _attemptsCountMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AttemptItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AttemptItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}session_id'],
      )!,
      itemIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}item_index'],
      )!,
      expectedAnswer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expected_answer'],
      )!,
      userAnswer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_answer'],
      )!,
      isCorrect: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_correct'],
      )!,
      usedHint: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}used_hint'],
      )!,
      attemptsCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts_count'],
      )!,
    );
  }

  @override
  $AttemptItemsTable createAlias(String alias) {
    return $AttemptItemsTable(attachedDatabase, alias);
  }
}

class AttemptItem extends DataClass implements Insertable<AttemptItem> {
  final int id;
  final int sessionId;
  final int itemIndex;
  final String expectedAnswer;
  final String userAnswer;
  final bool isCorrect;
  final bool usedHint;
  final int attemptsCount;
  const AttemptItem({
    required this.id,
    required this.sessionId,
    required this.itemIndex,
    required this.expectedAnswer,
    required this.userAnswer,
    required this.isCorrect,
    required this.usedHint,
    required this.attemptsCount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['session_id'] = Variable<int>(sessionId);
    map['item_index'] = Variable<int>(itemIndex);
    map['expected_answer'] = Variable<String>(expectedAnswer);
    map['user_answer'] = Variable<String>(userAnswer);
    map['is_correct'] = Variable<bool>(isCorrect);
    map['used_hint'] = Variable<bool>(usedHint);
    map['attempts_count'] = Variable<int>(attemptsCount);
    return map;
  }

  AttemptItemsCompanion toCompanion(bool nullToAbsent) {
    return AttemptItemsCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      itemIndex: Value(itemIndex),
      expectedAnswer: Value(expectedAnswer),
      userAnswer: Value(userAnswer),
      isCorrect: Value(isCorrect),
      usedHint: Value(usedHint),
      attemptsCount: Value(attemptsCount),
    );
  }

  factory AttemptItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AttemptItem(
      id: serializer.fromJson<int>(json['id']),
      sessionId: serializer.fromJson<int>(json['sessionId']),
      itemIndex: serializer.fromJson<int>(json['itemIndex']),
      expectedAnswer: serializer.fromJson<String>(json['expectedAnswer']),
      userAnswer: serializer.fromJson<String>(json['userAnswer']),
      isCorrect: serializer.fromJson<bool>(json['isCorrect']),
      usedHint: serializer.fromJson<bool>(json['usedHint']),
      attemptsCount: serializer.fromJson<int>(json['attemptsCount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sessionId': serializer.toJson<int>(sessionId),
      'itemIndex': serializer.toJson<int>(itemIndex),
      'expectedAnswer': serializer.toJson<String>(expectedAnswer),
      'userAnswer': serializer.toJson<String>(userAnswer),
      'isCorrect': serializer.toJson<bool>(isCorrect),
      'usedHint': serializer.toJson<bool>(usedHint),
      'attemptsCount': serializer.toJson<int>(attemptsCount),
    };
  }

  AttemptItem copyWith({
    int? id,
    int? sessionId,
    int? itemIndex,
    String? expectedAnswer,
    String? userAnswer,
    bool? isCorrect,
    bool? usedHint,
    int? attemptsCount,
  }) => AttemptItem(
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    itemIndex: itemIndex ?? this.itemIndex,
    expectedAnswer: expectedAnswer ?? this.expectedAnswer,
    userAnswer: userAnswer ?? this.userAnswer,
    isCorrect: isCorrect ?? this.isCorrect,
    usedHint: usedHint ?? this.usedHint,
    attemptsCount: attemptsCount ?? this.attemptsCount,
  );
  AttemptItem copyWithCompanion(AttemptItemsCompanion data) {
    return AttemptItem(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      itemIndex: data.itemIndex.present ? data.itemIndex.value : this.itemIndex,
      expectedAnswer: data.expectedAnswer.present
          ? data.expectedAnswer.value
          : this.expectedAnswer,
      userAnswer: data.userAnswer.present
          ? data.userAnswer.value
          : this.userAnswer,
      isCorrect: data.isCorrect.present ? data.isCorrect.value : this.isCorrect,
      usedHint: data.usedHint.present ? data.usedHint.value : this.usedHint,
      attemptsCount: data.attemptsCount.present
          ? data.attemptsCount.value
          : this.attemptsCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AttemptItem(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('itemIndex: $itemIndex, ')
          ..write('expectedAnswer: $expectedAnswer, ')
          ..write('userAnswer: $userAnswer, ')
          ..write('isCorrect: $isCorrect, ')
          ..write('usedHint: $usedHint, ')
          ..write('attemptsCount: $attemptsCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sessionId,
    itemIndex,
    expectedAnswer,
    userAnswer,
    isCorrect,
    usedHint,
    attemptsCount,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AttemptItem &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.itemIndex == this.itemIndex &&
          other.expectedAnswer == this.expectedAnswer &&
          other.userAnswer == this.userAnswer &&
          other.isCorrect == this.isCorrect &&
          other.usedHint == this.usedHint &&
          other.attemptsCount == this.attemptsCount);
}

class AttemptItemsCompanion extends UpdateCompanion<AttemptItem> {
  final Value<int> id;
  final Value<int> sessionId;
  final Value<int> itemIndex;
  final Value<String> expectedAnswer;
  final Value<String> userAnswer;
  final Value<bool> isCorrect;
  final Value<bool> usedHint;
  final Value<int> attemptsCount;
  const AttemptItemsCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.itemIndex = const Value.absent(),
    this.expectedAnswer = const Value.absent(),
    this.userAnswer = const Value.absent(),
    this.isCorrect = const Value.absent(),
    this.usedHint = const Value.absent(),
    this.attemptsCount = const Value.absent(),
  });
  AttemptItemsCompanion.insert({
    this.id = const Value.absent(),
    required int sessionId,
    required int itemIndex,
    required String expectedAnswer,
    required String userAnswer,
    required bool isCorrect,
    this.usedHint = const Value.absent(),
    this.attemptsCount = const Value.absent(),
  }) : sessionId = Value(sessionId),
       itemIndex = Value(itemIndex),
       expectedAnswer = Value(expectedAnswer),
       userAnswer = Value(userAnswer),
       isCorrect = Value(isCorrect);
  static Insertable<AttemptItem> custom({
    Expression<int>? id,
    Expression<int>? sessionId,
    Expression<int>? itemIndex,
    Expression<String>? expectedAnswer,
    Expression<String>? userAnswer,
    Expression<bool>? isCorrect,
    Expression<bool>? usedHint,
    Expression<int>? attemptsCount,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (itemIndex != null) 'item_index': itemIndex,
      if (expectedAnswer != null) 'expected_answer': expectedAnswer,
      if (userAnswer != null) 'user_answer': userAnswer,
      if (isCorrect != null) 'is_correct': isCorrect,
      if (usedHint != null) 'used_hint': usedHint,
      if (attemptsCount != null) 'attempts_count': attemptsCount,
    });
  }

  AttemptItemsCompanion copyWith({
    Value<int>? id,
    Value<int>? sessionId,
    Value<int>? itemIndex,
    Value<String>? expectedAnswer,
    Value<String>? userAnswer,
    Value<bool>? isCorrect,
    Value<bool>? usedHint,
    Value<int>? attemptsCount,
  }) {
    return AttemptItemsCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      itemIndex: itemIndex ?? this.itemIndex,
      expectedAnswer: expectedAnswer ?? this.expectedAnswer,
      userAnswer: userAnswer ?? this.userAnswer,
      isCorrect: isCorrect ?? this.isCorrect,
      usedHint: usedHint ?? this.usedHint,
      attemptsCount: attemptsCount ?? this.attemptsCount,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<int>(sessionId.value);
    }
    if (itemIndex.present) {
      map['item_index'] = Variable<int>(itemIndex.value);
    }
    if (expectedAnswer.present) {
      map['expected_answer'] = Variable<String>(expectedAnswer.value);
    }
    if (userAnswer.present) {
      map['user_answer'] = Variable<String>(userAnswer.value);
    }
    if (isCorrect.present) {
      map['is_correct'] = Variable<bool>(isCorrect.value);
    }
    if (usedHint.present) {
      map['used_hint'] = Variable<bool>(usedHint.value);
    }
    if (attemptsCount.present) {
      map['attempts_count'] = Variable<int>(attemptsCount.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AttemptItemsCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('itemIndex: $itemIndex, ')
          ..write('expectedAnswer: $expectedAnswer, ')
          ..write('userAnswer: $userAnswer, ')
          ..write('isCorrect: $isCorrect, ')
          ..write('usedHint: $usedHint, ')
          ..write('attemptsCount: $attemptsCount')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $LanguagesTable languages = $LanguagesTable(this);
  late final $TextsTable texts = $TextsTable(this);
  late final $CollectionsTable collections = $CollectionsTable(this);
  late final $CollectionChaptersTable collectionChapters =
      $CollectionChaptersTable(this);
  late final $TestSessionsTable testSessions = $TestSessionsTable(this);
  late final $AttemptItemsTable attemptItems = $AttemptItemsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    languages,
    texts,
    collections,
    collectionChapters,
    testSessions,
    attemptItems,
  ];
}

typedef $$LanguagesTableCreateCompanionBuilder =
    LanguagesCompanion Function({
      required String code,
      required String nativeName,
      required String englishName,
      Value<bool> isEnabled,
      Value<int> rowid,
    });
typedef $$LanguagesTableUpdateCompanionBuilder =
    LanguagesCompanion Function({
      Value<String> code,
      Value<String> nativeName,
      Value<String> englishName,
      Value<bool> isEnabled,
      Value<int> rowid,
    });

class $$LanguagesTableFilterComposer
    extends Composer<_$AppDatabase, $LanguagesTable> {
  $$LanguagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nativeName => $composableBuilder(
    column: $table.nativeName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get englishName => $composableBuilder(
    column: $table.englishName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LanguagesTableOrderingComposer
    extends Composer<_$AppDatabase, $LanguagesTable> {
  $$LanguagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nativeName => $composableBuilder(
    column: $table.nativeName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get englishName => $composableBuilder(
    column: $table.englishName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LanguagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LanguagesTable> {
  $$LanguagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get nativeName => $composableBuilder(
    column: $table.nativeName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get englishName => $composableBuilder(
    column: $table.englishName,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isEnabled =>
      $composableBuilder(column: $table.isEnabled, builder: (column) => column);
}

class $$LanguagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LanguagesTable,
          Language,
          $$LanguagesTableFilterComposer,
          $$LanguagesTableOrderingComposer,
          $$LanguagesTableAnnotationComposer,
          $$LanguagesTableCreateCompanionBuilder,
          $$LanguagesTableUpdateCompanionBuilder,
          (Language, BaseReferences<_$AppDatabase, $LanguagesTable, Language>),
          Language,
          PrefetchHooks Function()
        > {
  $$LanguagesTableTableManager(_$AppDatabase db, $LanguagesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LanguagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LanguagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LanguagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> code = const Value.absent(),
                Value<String> nativeName = const Value.absent(),
                Value<String> englishName = const Value.absent(),
                Value<bool> isEnabled = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LanguagesCompanion(
                code: code,
                nativeName: nativeName,
                englishName: englishName,
                isEnabled: isEnabled,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String code,
                required String nativeName,
                required String englishName,
                Value<bool> isEnabled = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LanguagesCompanion.insert(
                code: code,
                nativeName: nativeName,
                englishName: englishName,
                isEnabled: isEnabled,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LanguagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LanguagesTable,
      Language,
      $$LanguagesTableFilterComposer,
      $$LanguagesTableOrderingComposer,
      $$LanguagesTableAnnotationComposer,
      $$LanguagesTableCreateCompanionBuilder,
      $$LanguagesTableUpdateCompanionBuilder,
      (Language, BaseReferences<_$AppDatabase, $LanguagesTable, Language>),
      Language,
      PrefetchHooks Function()
    >;
typedef $$TextsTableCreateCompanionBuilder =
    TextsCompanion Function({
      Value<int> id,
      required String languageCode,
      required String title,
      required String body,
      required String cefrLevel,
      required int wordCount,
      required String sourceType,
      required String sourceName,
      Value<String?> sourceUrl,
      Value<String?> author,
      required String license,
      Value<bool> isFavorite,
      Value<int?> collectionId,
      Value<int?> chapterOrder,
      Value<String?> defaultExerciseType,
      Value<String?> defaultInputMode,
      Value<String?> defaultDensity,
      Value<int?> defaultParagraphsPerPart,
      Value<bool?> defaultInstantFeedback,
      Value<bool?> defaultCaseSensitive,
      Value<DateTime> createdAt,
      Value<DateTime?> lastPracticedAt,
    });
typedef $$TextsTableUpdateCompanionBuilder =
    TextsCompanion Function({
      Value<int> id,
      Value<String> languageCode,
      Value<String> title,
      Value<String> body,
      Value<String> cefrLevel,
      Value<int> wordCount,
      Value<String> sourceType,
      Value<String> sourceName,
      Value<String?> sourceUrl,
      Value<String?> author,
      Value<String> license,
      Value<bool> isFavorite,
      Value<int?> collectionId,
      Value<int?> chapterOrder,
      Value<String?> defaultExerciseType,
      Value<String?> defaultInputMode,
      Value<String?> defaultDensity,
      Value<int?> defaultParagraphsPerPart,
      Value<bool?> defaultInstantFeedback,
      Value<bool?> defaultCaseSensitive,
      Value<DateTime> createdAt,
      Value<DateTime?> lastPracticedAt,
    });

class $$TextsTableFilterComposer extends Composer<_$AppDatabase, $TextsTable> {
  $$TextsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get languageCode => $composableBuilder(
    column: $table.languageCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cefrLevel => $composableBuilder(
    column: $table.cefrLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wordCount => $composableBuilder(
    column: $table.wordCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceName => $composableBuilder(
    column: $table.sourceName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get license => $composableBuilder(
    column: $table.license,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get collectionId => $composableBuilder(
    column: $table.collectionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get chapterOrder => $composableBuilder(
    column: $table.chapterOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defaultExerciseType => $composableBuilder(
    column: $table.defaultExerciseType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defaultInputMode => $composableBuilder(
    column: $table.defaultInputMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defaultDensity => $composableBuilder(
    column: $table.defaultDensity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get defaultParagraphsPerPart => $composableBuilder(
    column: $table.defaultParagraphsPerPart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get defaultInstantFeedback => $composableBuilder(
    column: $table.defaultInstantFeedback,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get defaultCaseSensitive => $composableBuilder(
    column: $table.defaultCaseSensitive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastPracticedAt => $composableBuilder(
    column: $table.lastPracticedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TextsTableOrderingComposer
    extends Composer<_$AppDatabase, $TextsTable> {
  $$TextsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get languageCode => $composableBuilder(
    column: $table.languageCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cefrLevel => $composableBuilder(
    column: $table.cefrLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wordCount => $composableBuilder(
    column: $table.wordCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceName => $composableBuilder(
    column: $table.sourceName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get license => $composableBuilder(
    column: $table.license,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get collectionId => $composableBuilder(
    column: $table.collectionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get chapterOrder => $composableBuilder(
    column: $table.chapterOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultExerciseType => $composableBuilder(
    column: $table.defaultExerciseType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultInputMode => $composableBuilder(
    column: $table.defaultInputMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultDensity => $composableBuilder(
    column: $table.defaultDensity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get defaultParagraphsPerPart => $composableBuilder(
    column: $table.defaultParagraphsPerPart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get defaultInstantFeedback => $composableBuilder(
    column: $table.defaultInstantFeedback,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get defaultCaseSensitive => $composableBuilder(
    column: $table.defaultCaseSensitive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastPracticedAt => $composableBuilder(
    column: $table.lastPracticedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TextsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TextsTable> {
  $$TextsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get languageCode => $composableBuilder(
    column: $table.languageCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get cefrLevel =>
      $composableBuilder(column: $table.cefrLevel, builder: (column) => column);

  GeneratedColumn<int> get wordCount =>
      $composableBuilder(column: $table.wordCount, builder: (column) => column);

  GeneratedColumn<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceName => $composableBuilder(
    column: $table.sourceName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceUrl =>
      $composableBuilder(column: $table.sourceUrl, builder: (column) => column);

  GeneratedColumn<String> get author =>
      $composableBuilder(column: $table.author, builder: (column) => column);

  GeneratedColumn<String> get license =>
      $composableBuilder(column: $table.license, builder: (column) => column);

  GeneratedColumn<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => column,
  );

  GeneratedColumn<int> get collectionId => $composableBuilder(
    column: $table.collectionId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get chapterOrder => $composableBuilder(
    column: $table.chapterOrder,
    builder: (column) => column,
  );

  GeneratedColumn<String> get defaultExerciseType => $composableBuilder(
    column: $table.defaultExerciseType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get defaultInputMode => $composableBuilder(
    column: $table.defaultInputMode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get defaultDensity => $composableBuilder(
    column: $table.defaultDensity,
    builder: (column) => column,
  );

  GeneratedColumn<int> get defaultParagraphsPerPart => $composableBuilder(
    column: $table.defaultParagraphsPerPart,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get defaultInstantFeedback => $composableBuilder(
    column: $table.defaultInstantFeedback,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get defaultCaseSensitive => $composableBuilder(
    column: $table.defaultCaseSensitive,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastPracticedAt => $composableBuilder(
    column: $table.lastPracticedAt,
    builder: (column) => column,
  );
}

class $$TextsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TextsTable,
          TextEntry,
          $$TextsTableFilterComposer,
          $$TextsTableOrderingComposer,
          $$TextsTableAnnotationComposer,
          $$TextsTableCreateCompanionBuilder,
          $$TextsTableUpdateCompanionBuilder,
          (TextEntry, BaseReferences<_$AppDatabase, $TextsTable, TextEntry>),
          TextEntry,
          PrefetchHooks Function()
        > {
  $$TextsTableTableManager(_$AppDatabase db, $TextsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TextsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TextsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TextsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> languageCode = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String> cefrLevel = const Value.absent(),
                Value<int> wordCount = const Value.absent(),
                Value<String> sourceType = const Value.absent(),
                Value<String> sourceName = const Value.absent(),
                Value<String?> sourceUrl = const Value.absent(),
                Value<String?> author = const Value.absent(),
                Value<String> license = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<int?> collectionId = const Value.absent(),
                Value<int?> chapterOrder = const Value.absent(),
                Value<String?> defaultExerciseType = const Value.absent(),
                Value<String?> defaultInputMode = const Value.absent(),
                Value<String?> defaultDensity = const Value.absent(),
                Value<int?> defaultParagraphsPerPart = const Value.absent(),
                Value<bool?> defaultInstantFeedback = const Value.absent(),
                Value<bool?> defaultCaseSensitive = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> lastPracticedAt = const Value.absent(),
              }) => TextsCompanion(
                id: id,
                languageCode: languageCode,
                title: title,
                body: body,
                cefrLevel: cefrLevel,
                wordCount: wordCount,
                sourceType: sourceType,
                sourceName: sourceName,
                sourceUrl: sourceUrl,
                author: author,
                license: license,
                isFavorite: isFavorite,
                collectionId: collectionId,
                chapterOrder: chapterOrder,
                defaultExerciseType: defaultExerciseType,
                defaultInputMode: defaultInputMode,
                defaultDensity: defaultDensity,
                defaultParagraphsPerPart: defaultParagraphsPerPart,
                defaultInstantFeedback: defaultInstantFeedback,
                defaultCaseSensitive: defaultCaseSensitive,
                createdAt: createdAt,
                lastPracticedAt: lastPracticedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String languageCode,
                required String title,
                required String body,
                required String cefrLevel,
                required int wordCount,
                required String sourceType,
                required String sourceName,
                Value<String?> sourceUrl = const Value.absent(),
                Value<String?> author = const Value.absent(),
                required String license,
                Value<bool> isFavorite = const Value.absent(),
                Value<int?> collectionId = const Value.absent(),
                Value<int?> chapterOrder = const Value.absent(),
                Value<String?> defaultExerciseType = const Value.absent(),
                Value<String?> defaultInputMode = const Value.absent(),
                Value<String?> defaultDensity = const Value.absent(),
                Value<int?> defaultParagraphsPerPart = const Value.absent(),
                Value<bool?> defaultInstantFeedback = const Value.absent(),
                Value<bool?> defaultCaseSensitive = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> lastPracticedAt = const Value.absent(),
              }) => TextsCompanion.insert(
                id: id,
                languageCode: languageCode,
                title: title,
                body: body,
                cefrLevel: cefrLevel,
                wordCount: wordCount,
                sourceType: sourceType,
                sourceName: sourceName,
                sourceUrl: sourceUrl,
                author: author,
                license: license,
                isFavorite: isFavorite,
                collectionId: collectionId,
                chapterOrder: chapterOrder,
                defaultExerciseType: defaultExerciseType,
                defaultInputMode: defaultInputMode,
                defaultDensity: defaultDensity,
                defaultParagraphsPerPart: defaultParagraphsPerPart,
                defaultInstantFeedback: defaultInstantFeedback,
                defaultCaseSensitive: defaultCaseSensitive,
                createdAt: createdAt,
                lastPracticedAt: lastPracticedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TextsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TextsTable,
      TextEntry,
      $$TextsTableFilterComposer,
      $$TextsTableOrderingComposer,
      $$TextsTableAnnotationComposer,
      $$TextsTableCreateCompanionBuilder,
      $$TextsTableUpdateCompanionBuilder,
      (TextEntry, BaseReferences<_$AppDatabase, $TextsTable, TextEntry>),
      TextEntry,
      PrefetchHooks Function()
    >;
typedef $$CollectionsTableCreateCompanionBuilder =
    CollectionsCompanion Function({
      Value<int> id,
      required String languageCode,
      required String title,
      Value<String?> description,
      required String sourceType,
      required String sourceName,
      Value<String?> sourceUrl,
      Value<String?> author,
      required String license,
      Value<bool> isFavorite,
      Value<String?> defaultExerciseType,
      Value<String?> defaultInputMode,
      Value<String?> defaultDensity,
      Value<int?> defaultParagraphsPerPart,
      Value<bool?> defaultInstantFeedback,
      Value<bool?> defaultCaseSensitive,
      Value<DateTime> createdAt,
      Value<DateTime?> lastPracticedAt,
    });
typedef $$CollectionsTableUpdateCompanionBuilder =
    CollectionsCompanion Function({
      Value<int> id,
      Value<String> languageCode,
      Value<String> title,
      Value<String?> description,
      Value<String> sourceType,
      Value<String> sourceName,
      Value<String?> sourceUrl,
      Value<String?> author,
      Value<String> license,
      Value<bool> isFavorite,
      Value<String?> defaultExerciseType,
      Value<String?> defaultInputMode,
      Value<String?> defaultDensity,
      Value<int?> defaultParagraphsPerPart,
      Value<bool?> defaultInstantFeedback,
      Value<bool?> defaultCaseSensitive,
      Value<DateTime> createdAt,
      Value<DateTime?> lastPracticedAt,
    });

class $$CollectionsTableFilterComposer
    extends Composer<_$AppDatabase, $CollectionsTable> {
  $$CollectionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get languageCode => $composableBuilder(
    column: $table.languageCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceName => $composableBuilder(
    column: $table.sourceName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get license => $composableBuilder(
    column: $table.license,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defaultExerciseType => $composableBuilder(
    column: $table.defaultExerciseType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defaultInputMode => $composableBuilder(
    column: $table.defaultInputMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defaultDensity => $composableBuilder(
    column: $table.defaultDensity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get defaultParagraphsPerPart => $composableBuilder(
    column: $table.defaultParagraphsPerPart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get defaultInstantFeedback => $composableBuilder(
    column: $table.defaultInstantFeedback,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get defaultCaseSensitive => $composableBuilder(
    column: $table.defaultCaseSensitive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastPracticedAt => $composableBuilder(
    column: $table.lastPracticedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CollectionsTableOrderingComposer
    extends Composer<_$AppDatabase, $CollectionsTable> {
  $$CollectionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get languageCode => $composableBuilder(
    column: $table.languageCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceName => $composableBuilder(
    column: $table.sourceName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get license => $composableBuilder(
    column: $table.license,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultExerciseType => $composableBuilder(
    column: $table.defaultExerciseType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultInputMode => $composableBuilder(
    column: $table.defaultInputMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultDensity => $composableBuilder(
    column: $table.defaultDensity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get defaultParagraphsPerPart => $composableBuilder(
    column: $table.defaultParagraphsPerPart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get defaultInstantFeedback => $composableBuilder(
    column: $table.defaultInstantFeedback,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get defaultCaseSensitive => $composableBuilder(
    column: $table.defaultCaseSensitive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastPracticedAt => $composableBuilder(
    column: $table.lastPracticedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CollectionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CollectionsTable> {
  $$CollectionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get languageCode => $composableBuilder(
    column: $table.languageCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceName => $composableBuilder(
    column: $table.sourceName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceUrl =>
      $composableBuilder(column: $table.sourceUrl, builder: (column) => column);

  GeneratedColumn<String> get author =>
      $composableBuilder(column: $table.author, builder: (column) => column);

  GeneratedColumn<String> get license =>
      $composableBuilder(column: $table.license, builder: (column) => column);

  GeneratedColumn<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => column,
  );

  GeneratedColumn<String> get defaultExerciseType => $composableBuilder(
    column: $table.defaultExerciseType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get defaultInputMode => $composableBuilder(
    column: $table.defaultInputMode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get defaultDensity => $composableBuilder(
    column: $table.defaultDensity,
    builder: (column) => column,
  );

  GeneratedColumn<int> get defaultParagraphsPerPart => $composableBuilder(
    column: $table.defaultParagraphsPerPart,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get defaultInstantFeedback => $composableBuilder(
    column: $table.defaultInstantFeedback,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get defaultCaseSensitive => $composableBuilder(
    column: $table.defaultCaseSensitive,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastPracticedAt => $composableBuilder(
    column: $table.lastPracticedAt,
    builder: (column) => column,
  );
}

class $$CollectionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CollectionsTable,
          CollectionEntry,
          $$CollectionsTableFilterComposer,
          $$CollectionsTableOrderingComposer,
          $$CollectionsTableAnnotationComposer,
          $$CollectionsTableCreateCompanionBuilder,
          $$CollectionsTableUpdateCompanionBuilder,
          (
            CollectionEntry,
            BaseReferences<_$AppDatabase, $CollectionsTable, CollectionEntry>,
          ),
          CollectionEntry,
          PrefetchHooks Function()
        > {
  $$CollectionsTableTableManager(_$AppDatabase db, $CollectionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CollectionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CollectionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CollectionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> languageCode = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String> sourceType = const Value.absent(),
                Value<String> sourceName = const Value.absent(),
                Value<String?> sourceUrl = const Value.absent(),
                Value<String?> author = const Value.absent(),
                Value<String> license = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<String?> defaultExerciseType = const Value.absent(),
                Value<String?> defaultInputMode = const Value.absent(),
                Value<String?> defaultDensity = const Value.absent(),
                Value<int?> defaultParagraphsPerPart = const Value.absent(),
                Value<bool?> defaultInstantFeedback = const Value.absent(),
                Value<bool?> defaultCaseSensitive = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> lastPracticedAt = const Value.absent(),
              }) => CollectionsCompanion(
                id: id,
                languageCode: languageCode,
                title: title,
                description: description,
                sourceType: sourceType,
                sourceName: sourceName,
                sourceUrl: sourceUrl,
                author: author,
                license: license,
                isFavorite: isFavorite,
                defaultExerciseType: defaultExerciseType,
                defaultInputMode: defaultInputMode,
                defaultDensity: defaultDensity,
                defaultParagraphsPerPart: defaultParagraphsPerPart,
                defaultInstantFeedback: defaultInstantFeedback,
                defaultCaseSensitive: defaultCaseSensitive,
                createdAt: createdAt,
                lastPracticedAt: lastPracticedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String languageCode,
                required String title,
                Value<String?> description = const Value.absent(),
                required String sourceType,
                required String sourceName,
                Value<String?> sourceUrl = const Value.absent(),
                Value<String?> author = const Value.absent(),
                required String license,
                Value<bool> isFavorite = const Value.absent(),
                Value<String?> defaultExerciseType = const Value.absent(),
                Value<String?> defaultInputMode = const Value.absent(),
                Value<String?> defaultDensity = const Value.absent(),
                Value<int?> defaultParagraphsPerPart = const Value.absent(),
                Value<bool?> defaultInstantFeedback = const Value.absent(),
                Value<bool?> defaultCaseSensitive = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> lastPracticedAt = const Value.absent(),
              }) => CollectionsCompanion.insert(
                id: id,
                languageCode: languageCode,
                title: title,
                description: description,
                sourceType: sourceType,
                sourceName: sourceName,
                sourceUrl: sourceUrl,
                author: author,
                license: license,
                isFavorite: isFavorite,
                defaultExerciseType: defaultExerciseType,
                defaultInputMode: defaultInputMode,
                defaultDensity: defaultDensity,
                defaultParagraphsPerPart: defaultParagraphsPerPart,
                defaultInstantFeedback: defaultInstantFeedback,
                defaultCaseSensitive: defaultCaseSensitive,
                createdAt: createdAt,
                lastPracticedAt: lastPracticedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CollectionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CollectionsTable,
      CollectionEntry,
      $$CollectionsTableFilterComposer,
      $$CollectionsTableOrderingComposer,
      $$CollectionsTableAnnotationComposer,
      $$CollectionsTableCreateCompanionBuilder,
      $$CollectionsTableUpdateCompanionBuilder,
      (
        CollectionEntry,
        BaseReferences<_$AppDatabase, $CollectionsTable, CollectionEntry>,
      ),
      CollectionEntry,
      PrefetchHooks Function()
    >;
typedef $$CollectionChaptersTableCreateCompanionBuilder =
    CollectionChaptersCompanion Function({
      Value<int> id,
      required int collectionId,
      required int chapterOrder,
      required String title,
      Value<String?> sourceUrl,
      Value<int?> textId,
    });
typedef $$CollectionChaptersTableUpdateCompanionBuilder =
    CollectionChaptersCompanion Function({
      Value<int> id,
      Value<int> collectionId,
      Value<int> chapterOrder,
      Value<String> title,
      Value<String?> sourceUrl,
      Value<int?> textId,
    });

class $$CollectionChaptersTableFilterComposer
    extends Composer<_$AppDatabase, $CollectionChaptersTable> {
  $$CollectionChaptersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get collectionId => $composableBuilder(
    column: $table.collectionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get chapterOrder => $composableBuilder(
    column: $table.chapterOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get textId => $composableBuilder(
    column: $table.textId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CollectionChaptersTableOrderingComposer
    extends Composer<_$AppDatabase, $CollectionChaptersTable> {
  $$CollectionChaptersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get collectionId => $composableBuilder(
    column: $table.collectionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get chapterOrder => $composableBuilder(
    column: $table.chapterOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get textId => $composableBuilder(
    column: $table.textId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CollectionChaptersTableAnnotationComposer
    extends Composer<_$AppDatabase, $CollectionChaptersTable> {
  $$CollectionChaptersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get collectionId => $composableBuilder(
    column: $table.collectionId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get chapterOrder => $composableBuilder(
    column: $table.chapterOrder,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get sourceUrl =>
      $composableBuilder(column: $table.sourceUrl, builder: (column) => column);

  GeneratedColumn<int> get textId =>
      $composableBuilder(column: $table.textId, builder: (column) => column);
}

class $$CollectionChaptersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CollectionChaptersTable,
          CollectionChapter,
          $$CollectionChaptersTableFilterComposer,
          $$CollectionChaptersTableOrderingComposer,
          $$CollectionChaptersTableAnnotationComposer,
          $$CollectionChaptersTableCreateCompanionBuilder,
          $$CollectionChaptersTableUpdateCompanionBuilder,
          (
            CollectionChapter,
            BaseReferences<
              _$AppDatabase,
              $CollectionChaptersTable,
              CollectionChapter
            >,
          ),
          CollectionChapter,
          PrefetchHooks Function()
        > {
  $$CollectionChaptersTableTableManager(
    _$AppDatabase db,
    $CollectionChaptersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CollectionChaptersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CollectionChaptersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CollectionChaptersTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> collectionId = const Value.absent(),
                Value<int> chapterOrder = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> sourceUrl = const Value.absent(),
                Value<int?> textId = const Value.absent(),
              }) => CollectionChaptersCompanion(
                id: id,
                collectionId: collectionId,
                chapterOrder: chapterOrder,
                title: title,
                sourceUrl: sourceUrl,
                textId: textId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int collectionId,
                required int chapterOrder,
                required String title,
                Value<String?> sourceUrl = const Value.absent(),
                Value<int?> textId = const Value.absent(),
              }) => CollectionChaptersCompanion.insert(
                id: id,
                collectionId: collectionId,
                chapterOrder: chapterOrder,
                title: title,
                sourceUrl: sourceUrl,
                textId: textId,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CollectionChaptersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CollectionChaptersTable,
      CollectionChapter,
      $$CollectionChaptersTableFilterComposer,
      $$CollectionChaptersTableOrderingComposer,
      $$CollectionChaptersTableAnnotationComposer,
      $$CollectionChaptersTableCreateCompanionBuilder,
      $$CollectionChaptersTableUpdateCompanionBuilder,
      (
        CollectionChapter,
        BaseReferences<
          _$AppDatabase,
          $CollectionChaptersTable,
          CollectionChapter
        >,
      ),
      CollectionChapter,
      PrefetchHooks Function()
    >;
typedef $$TestSessionsTableCreateCompanionBuilder =
    TestSessionsCompanion Function({
      Value<int> id,
      required int textId,
      required String languageCode,
      required String exerciseType,
      required String inputMode,
      required String density,
      required String cefrLevel,
      required String status,
      required int totalItems,
      required int correctFirstTry,
      required int correctFinal,
      Value<int> hintsUsed,
      Value<int> durationSeconds,
      required String snapshotJson,
      Value<DateTime> startedAt,
      Value<DateTime?> completedAt,
    });
typedef $$TestSessionsTableUpdateCompanionBuilder =
    TestSessionsCompanion Function({
      Value<int> id,
      Value<int> textId,
      Value<String> languageCode,
      Value<String> exerciseType,
      Value<String> inputMode,
      Value<String> density,
      Value<String> cefrLevel,
      Value<String> status,
      Value<int> totalItems,
      Value<int> correctFirstTry,
      Value<int> correctFinal,
      Value<int> hintsUsed,
      Value<int> durationSeconds,
      Value<String> snapshotJson,
      Value<DateTime> startedAt,
      Value<DateTime?> completedAt,
    });

class $$TestSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $TestSessionsTable> {
  $$TestSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get textId => $composableBuilder(
    column: $table.textId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get languageCode => $composableBuilder(
    column: $table.languageCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exerciseType => $composableBuilder(
    column: $table.exerciseType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get inputMode => $composableBuilder(
    column: $table.inputMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get density => $composableBuilder(
    column: $table.density,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cefrLevel => $composableBuilder(
    column: $table.cefrLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalItems => $composableBuilder(
    column: $table.totalItems,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get correctFirstTry => $composableBuilder(
    column: $table.correctFirstTry,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get correctFinal => $composableBuilder(
    column: $table.correctFinal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hintsUsed => $composableBuilder(
    column: $table.hintsUsed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get snapshotJson => $composableBuilder(
    column: $table.snapshotJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TestSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $TestSessionsTable> {
  $$TestSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get textId => $composableBuilder(
    column: $table.textId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get languageCode => $composableBuilder(
    column: $table.languageCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exerciseType => $composableBuilder(
    column: $table.exerciseType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get inputMode => $composableBuilder(
    column: $table.inputMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get density => $composableBuilder(
    column: $table.density,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cefrLevel => $composableBuilder(
    column: $table.cefrLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalItems => $composableBuilder(
    column: $table.totalItems,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get correctFirstTry => $composableBuilder(
    column: $table.correctFirstTry,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get correctFinal => $composableBuilder(
    column: $table.correctFinal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hintsUsed => $composableBuilder(
    column: $table.hintsUsed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get snapshotJson => $composableBuilder(
    column: $table.snapshotJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TestSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TestSessionsTable> {
  $$TestSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get textId =>
      $composableBuilder(column: $table.textId, builder: (column) => column);

  GeneratedColumn<String> get languageCode => $composableBuilder(
    column: $table.languageCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get exerciseType => $composableBuilder(
    column: $table.exerciseType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get inputMode =>
      $composableBuilder(column: $table.inputMode, builder: (column) => column);

  GeneratedColumn<String> get density =>
      $composableBuilder(column: $table.density, builder: (column) => column);

  GeneratedColumn<String> get cefrLevel =>
      $composableBuilder(column: $table.cefrLevel, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get totalItems => $composableBuilder(
    column: $table.totalItems,
    builder: (column) => column,
  );

  GeneratedColumn<int> get correctFirstTry => $composableBuilder(
    column: $table.correctFirstTry,
    builder: (column) => column,
  );

  GeneratedColumn<int> get correctFinal => $composableBuilder(
    column: $table.correctFinal,
    builder: (column) => column,
  );

  GeneratedColumn<int> get hintsUsed =>
      $composableBuilder(column: $table.hintsUsed, builder: (column) => column);

  GeneratedColumn<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<String> get snapshotJson => $composableBuilder(
    column: $table.snapshotJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );
}

class $$TestSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TestSessionsTable,
          TestSession,
          $$TestSessionsTableFilterComposer,
          $$TestSessionsTableOrderingComposer,
          $$TestSessionsTableAnnotationComposer,
          $$TestSessionsTableCreateCompanionBuilder,
          $$TestSessionsTableUpdateCompanionBuilder,
          (
            TestSession,
            BaseReferences<_$AppDatabase, $TestSessionsTable, TestSession>,
          ),
          TestSession,
          PrefetchHooks Function()
        > {
  $$TestSessionsTableTableManager(_$AppDatabase db, $TestSessionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TestSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TestSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TestSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> textId = const Value.absent(),
                Value<String> languageCode = const Value.absent(),
                Value<String> exerciseType = const Value.absent(),
                Value<String> inputMode = const Value.absent(),
                Value<String> density = const Value.absent(),
                Value<String> cefrLevel = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> totalItems = const Value.absent(),
                Value<int> correctFirstTry = const Value.absent(),
                Value<int> correctFinal = const Value.absent(),
                Value<int> hintsUsed = const Value.absent(),
                Value<int> durationSeconds = const Value.absent(),
                Value<String> snapshotJson = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
              }) => TestSessionsCompanion(
                id: id,
                textId: textId,
                languageCode: languageCode,
                exerciseType: exerciseType,
                inputMode: inputMode,
                density: density,
                cefrLevel: cefrLevel,
                status: status,
                totalItems: totalItems,
                correctFirstTry: correctFirstTry,
                correctFinal: correctFinal,
                hintsUsed: hintsUsed,
                durationSeconds: durationSeconds,
                snapshotJson: snapshotJson,
                startedAt: startedAt,
                completedAt: completedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int textId,
                required String languageCode,
                required String exerciseType,
                required String inputMode,
                required String density,
                required String cefrLevel,
                required String status,
                required int totalItems,
                required int correctFirstTry,
                required int correctFinal,
                Value<int> hintsUsed = const Value.absent(),
                Value<int> durationSeconds = const Value.absent(),
                required String snapshotJson,
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
              }) => TestSessionsCompanion.insert(
                id: id,
                textId: textId,
                languageCode: languageCode,
                exerciseType: exerciseType,
                inputMode: inputMode,
                density: density,
                cefrLevel: cefrLevel,
                status: status,
                totalItems: totalItems,
                correctFirstTry: correctFirstTry,
                correctFinal: correctFinal,
                hintsUsed: hintsUsed,
                durationSeconds: durationSeconds,
                snapshotJson: snapshotJson,
                startedAt: startedAt,
                completedAt: completedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TestSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TestSessionsTable,
      TestSession,
      $$TestSessionsTableFilterComposer,
      $$TestSessionsTableOrderingComposer,
      $$TestSessionsTableAnnotationComposer,
      $$TestSessionsTableCreateCompanionBuilder,
      $$TestSessionsTableUpdateCompanionBuilder,
      (
        TestSession,
        BaseReferences<_$AppDatabase, $TestSessionsTable, TestSession>,
      ),
      TestSession,
      PrefetchHooks Function()
    >;
typedef $$AttemptItemsTableCreateCompanionBuilder =
    AttemptItemsCompanion Function({
      Value<int> id,
      required int sessionId,
      required int itemIndex,
      required String expectedAnswer,
      required String userAnswer,
      required bool isCorrect,
      Value<bool> usedHint,
      Value<int> attemptsCount,
    });
typedef $$AttemptItemsTableUpdateCompanionBuilder =
    AttemptItemsCompanion Function({
      Value<int> id,
      Value<int> sessionId,
      Value<int> itemIndex,
      Value<String> expectedAnswer,
      Value<String> userAnswer,
      Value<bool> isCorrect,
      Value<bool> usedHint,
      Value<int> attemptsCount,
    });

class $$AttemptItemsTableFilterComposer
    extends Composer<_$AppDatabase, $AttemptItemsTable> {
  $$AttemptItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get itemIndex => $composableBuilder(
    column: $table.itemIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get expectedAnswer => $composableBuilder(
    column: $table.expectedAnswer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userAnswer => $composableBuilder(
    column: $table.userAnswer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCorrect => $composableBuilder(
    column: $table.isCorrect,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get usedHint => $composableBuilder(
    column: $table.usedHint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attemptsCount => $composableBuilder(
    column: $table.attemptsCount,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AttemptItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $AttemptItemsTable> {
  $$AttemptItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get itemIndex => $composableBuilder(
    column: $table.itemIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get expectedAnswer => $composableBuilder(
    column: $table.expectedAnswer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userAnswer => $composableBuilder(
    column: $table.userAnswer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCorrect => $composableBuilder(
    column: $table.isCorrect,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get usedHint => $composableBuilder(
    column: $table.usedHint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attemptsCount => $composableBuilder(
    column: $table.attemptsCount,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AttemptItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AttemptItemsTable> {
  $$AttemptItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get sessionId =>
      $composableBuilder(column: $table.sessionId, builder: (column) => column);

  GeneratedColumn<int> get itemIndex =>
      $composableBuilder(column: $table.itemIndex, builder: (column) => column);

  GeneratedColumn<String> get expectedAnswer => $composableBuilder(
    column: $table.expectedAnswer,
    builder: (column) => column,
  );

  GeneratedColumn<String> get userAnswer => $composableBuilder(
    column: $table.userAnswer,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isCorrect =>
      $composableBuilder(column: $table.isCorrect, builder: (column) => column);

  GeneratedColumn<bool> get usedHint =>
      $composableBuilder(column: $table.usedHint, builder: (column) => column);

  GeneratedColumn<int> get attemptsCount => $composableBuilder(
    column: $table.attemptsCount,
    builder: (column) => column,
  );
}

class $$AttemptItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AttemptItemsTable,
          AttemptItem,
          $$AttemptItemsTableFilterComposer,
          $$AttemptItemsTableOrderingComposer,
          $$AttemptItemsTableAnnotationComposer,
          $$AttemptItemsTableCreateCompanionBuilder,
          $$AttemptItemsTableUpdateCompanionBuilder,
          (
            AttemptItem,
            BaseReferences<_$AppDatabase, $AttemptItemsTable, AttemptItem>,
          ),
          AttemptItem,
          PrefetchHooks Function()
        > {
  $$AttemptItemsTableTableManager(_$AppDatabase db, $AttemptItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AttemptItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AttemptItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AttemptItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> sessionId = const Value.absent(),
                Value<int> itemIndex = const Value.absent(),
                Value<String> expectedAnswer = const Value.absent(),
                Value<String> userAnswer = const Value.absent(),
                Value<bool> isCorrect = const Value.absent(),
                Value<bool> usedHint = const Value.absent(),
                Value<int> attemptsCount = const Value.absent(),
              }) => AttemptItemsCompanion(
                id: id,
                sessionId: sessionId,
                itemIndex: itemIndex,
                expectedAnswer: expectedAnswer,
                userAnswer: userAnswer,
                isCorrect: isCorrect,
                usedHint: usedHint,
                attemptsCount: attemptsCount,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int sessionId,
                required int itemIndex,
                required String expectedAnswer,
                required String userAnswer,
                required bool isCorrect,
                Value<bool> usedHint = const Value.absent(),
                Value<int> attemptsCount = const Value.absent(),
              }) => AttemptItemsCompanion.insert(
                id: id,
                sessionId: sessionId,
                itemIndex: itemIndex,
                expectedAnswer: expectedAnswer,
                userAnswer: userAnswer,
                isCorrect: isCorrect,
                usedHint: usedHint,
                attemptsCount: attemptsCount,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AttemptItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AttemptItemsTable,
      AttemptItem,
      $$AttemptItemsTableFilterComposer,
      $$AttemptItemsTableOrderingComposer,
      $$AttemptItemsTableAnnotationComposer,
      $$AttemptItemsTableCreateCompanionBuilder,
      $$AttemptItemsTableUpdateCompanionBuilder,
      (
        AttemptItem,
        BaseReferences<_$AppDatabase, $AttemptItemsTable, AttemptItem>,
      ),
      AttemptItem,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$LanguagesTableTableManager get languages =>
      $$LanguagesTableTableManager(_db, _db.languages);
  $$TextsTableTableManager get texts =>
      $$TextsTableTableManager(_db, _db.texts);
  $$CollectionsTableTableManager get collections =>
      $$CollectionsTableTableManager(_db, _db.collections);
  $$CollectionChaptersTableTableManager get collectionChapters =>
      $$CollectionChaptersTableTableManager(_db, _db.collectionChapters);
  $$TestSessionsTableTableManager get testSessions =>
      $$TestSessionsTableTableManager(_db, _db.testSessions);
  $$AttemptItemsTableTableManager get attemptItems =>
      $$AttemptItemsTableTableManager(_db, _db.attemptItems);
}
