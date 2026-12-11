// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $TransactionsTable extends Transactions
    with TableInfo<$TransactionsTable, TransactionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransactionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _shopNameMeta = const VerificationMeta(
    'shopName',
  );
  @override
  late final GeneratedColumn<String> shopName = GeneratedColumn<String>(
    'shop_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemNameMeta = const VerificationMeta(
    'itemName',
  );
  @override
  late final GeneratedColumn<String> itemName = GeneratedColumn<String>(
    'item_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Unlabeled Item'),
  );
  static const VerificationMeta _rawMerchantMeta = const VerificationMeta(
    'rawMerchant',
  );
  @override
  late final GeneratedColumn<String> rawMerchant = GeneratedColumn<String>(
    'raw_merchant',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceDetailMeta = const VerificationMeta(
    'sourceDetail',
  );
  @override
  late final GeneratedColumn<String> sourceDetail = GeneratedColumn<String>(
    'source_detail',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _occurredAtMeta = const VerificationMeta(
    'occurredAt',
  );
  @override
  late final GeneratedColumn<DateTime> occurredAt = GeneratedColumn<DateTime>(
    'occurred_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _needsReviewMeta = const VerificationMeta(
    'needsReview',
  );
  @override
  late final GeneratedColumn<bool> needsReview = GeneratedColumn<bool>(
    'needs_review',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("needs_review" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _confidenceScoreMeta = const VerificationMeta(
    'confidenceScore',
  );
  @override
  late final GeneratedColumn<double> confidenceScore = GeneratedColumn<double>(
    'confidence_score',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1.0),
  );
  static const VerificationMeta _rawMessageHashMeta = const VerificationMeta(
    'rawMessageHash',
  );
  @override
  late final GeneratedColumn<String> rawMessageHash = GeneratedColumn<String>(
    'raw_message_hash',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    shopName,
    itemName,
    rawMerchant,
    amount,
    source,
    sourceDetail,
    category,
    occurredAt,
    needsReview,
    confidenceScore,
    rawMessageHash,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transactions';
  @override
  VerificationContext validateIntegrity(
    Insertable<TransactionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('shop_name')) {
      context.handle(
        _shopNameMeta,
        shopName.isAcceptableOrUnknown(data['shop_name']!, _shopNameMeta),
      );
    } else if (isInserting) {
      context.missing(_shopNameMeta);
    }
    if (data.containsKey('item_name')) {
      context.handle(
        _itemNameMeta,
        itemName.isAcceptableOrUnknown(data['item_name']!, _itemNameMeta),
      );
    }
    if (data.containsKey('raw_merchant')) {
      context.handle(
        _rawMerchantMeta,
        rawMerchant.isAcceptableOrUnknown(
          data['raw_merchant']!,
          _rawMerchantMeta,
        ),
      );
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('source_detail')) {
      context.handle(
        _sourceDetailMeta,
        sourceDetail.isAcceptableOrUnknown(
          data['source_detail']!,
          _sourceDetailMeta,
        ),
      );
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
        _occurredAtMeta,
        occurredAt.isAcceptableOrUnknown(data['occurred_at']!, _occurredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
    }
    if (data.containsKey('needs_review')) {
      context.handle(
        _needsReviewMeta,
        needsReview.isAcceptableOrUnknown(
          data['needs_review']!,
          _needsReviewMeta,
        ),
      );
    }
    if (data.containsKey('confidence_score')) {
      context.handle(
        _confidenceScoreMeta,
        confidenceScore.isAcceptableOrUnknown(
          data['confidence_score']!,
          _confidenceScoreMeta,
        ),
      );
    }
    if (data.containsKey('raw_message_hash')) {
      context.handle(
        _rawMessageHashMeta,
        rawMessageHash.isAcceptableOrUnknown(
          data['raw_message_hash']!,
          _rawMessageHashMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TransactionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TransactionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      shopName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shop_name'],
      )!,
      itemName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_name'],
      )!,
      rawMerchant: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raw_merchant'],
      ),
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      sourceDetail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_detail'],
      ),
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}occurred_at'],
      )!,
      needsReview: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}needs_review'],
      )!,
      confidenceScore: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}confidence_score'],
      )!,
      rawMessageHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raw_message_hash'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $TransactionsTable createAlias(String alias) {
    return $TransactionsTable(attachedDatabase, alias);
  }
}

class TransactionRow extends DataClass implements Insertable<TransactionRow> {
  final String id;
  final String shopName;
  final String itemName;
  final String? rawMerchant;

  /// Signed PKR value (negative = expense, positive = income).
  final double amount;

  /// 'sms' | 'notification' | 'manual'
  final String source;

  /// Bank/wallet label such as 'SadaPay', 'Meezan', 'HBL', '8558'.
  final String? sourceDetail;

  /// ExpenseCategory storage key.
  final String category;
  final DateTime occurredAt;
  final bool needsReview;
  final double confidenceScore;
  final String? rawMessageHash;
  final DateTime createdAt;
  final DateTime updatedAt;
  const TransactionRow({
    required this.id,
    required this.shopName,
    required this.itemName,
    this.rawMerchant,
    required this.amount,
    required this.source,
    this.sourceDetail,
    required this.category,
    required this.occurredAt,
    required this.needsReview,
    required this.confidenceScore,
    this.rawMessageHash,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['shop_name'] = Variable<String>(shopName);
    map['item_name'] = Variable<String>(itemName);
    if (!nullToAbsent || rawMerchant != null) {
      map['raw_merchant'] = Variable<String>(rawMerchant);
    }
    map['amount'] = Variable<double>(amount);
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || sourceDetail != null) {
      map['source_detail'] = Variable<String>(sourceDetail);
    }
    map['category'] = Variable<String>(category);
    map['occurred_at'] = Variable<DateTime>(occurredAt);
    map['needs_review'] = Variable<bool>(needsReview);
    map['confidence_score'] = Variable<double>(confidenceScore);
    if (!nullToAbsent || rawMessageHash != null) {
      map['raw_message_hash'] = Variable<String>(rawMessageHash);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  TransactionsCompanion toCompanion(bool nullToAbsent) {
    return TransactionsCompanion(
      id: Value(id),
      shopName: Value(shopName),
      itemName: Value(itemName),
      rawMerchant: rawMerchant == null && nullToAbsent
          ? const Value.absent()
          : Value(rawMerchant),
      amount: Value(amount),
      source: Value(source),
      sourceDetail: sourceDetail == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceDetail),
      category: Value(category),
      occurredAt: Value(occurredAt),
      needsReview: Value(needsReview),
      confidenceScore: Value(confidenceScore),
      rawMessageHash: rawMessageHash == null && nullToAbsent
          ? const Value.absent()
          : Value(rawMessageHash),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory TransactionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TransactionRow(
      id: serializer.fromJson<String>(json['id']),
      shopName: serializer.fromJson<String>(json['shopName']),
      itemName: serializer.fromJson<String>(json['itemName']),
      rawMerchant: serializer.fromJson<String?>(json['rawMerchant']),
      amount: serializer.fromJson<double>(json['amount']),
      source: serializer.fromJson<String>(json['source']),
      sourceDetail: serializer.fromJson<String?>(json['sourceDetail']),
      category: serializer.fromJson<String>(json['category']),
      occurredAt: serializer.fromJson<DateTime>(json['occurredAt']),
      needsReview: serializer.fromJson<bool>(json['needsReview']),
      confidenceScore: serializer.fromJson<double>(json['confidenceScore']),
      rawMessageHash: serializer.fromJson<String?>(json['rawMessageHash']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'shopName': serializer.toJson<String>(shopName),
      'itemName': serializer.toJson<String>(itemName),
      'rawMerchant': serializer.toJson<String?>(rawMerchant),
      'amount': serializer.toJson<double>(amount),
      'source': serializer.toJson<String>(source),
      'sourceDetail': serializer.toJson<String?>(sourceDetail),
      'category': serializer.toJson<String>(category),
      'occurredAt': serializer.toJson<DateTime>(occurredAt),
      'needsReview': serializer.toJson<bool>(needsReview),
      'confidenceScore': serializer.toJson<double>(confidenceScore),
      'rawMessageHash': serializer.toJson<String?>(rawMessageHash),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  TransactionRow copyWith({
    String? id,
    String? shopName,
    String? itemName,
    Value<String?> rawMerchant = const Value.absent(),
    double? amount,
    String? source,
    Value<String?> sourceDetail = const Value.absent(),
    String? category,
    DateTime? occurredAt,
    bool? needsReview,
    double? confidenceScore,
    Value<String?> rawMessageHash = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => TransactionRow(
    id: id ?? this.id,
    shopName: shopName ?? this.shopName,
    itemName: itemName ?? this.itemName,
    rawMerchant: rawMerchant.present ? rawMerchant.value : this.rawMerchant,
    amount: amount ?? this.amount,
    source: source ?? this.source,
    sourceDetail: sourceDetail.present ? sourceDetail.value : this.sourceDetail,
    category: category ?? this.category,
    occurredAt: occurredAt ?? this.occurredAt,
    needsReview: needsReview ?? this.needsReview,
    confidenceScore: confidenceScore ?? this.confidenceScore,
    rawMessageHash: rawMessageHash.present
        ? rawMessageHash.value
        : this.rawMessageHash,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  TransactionRow copyWithCompanion(TransactionsCompanion data) {
    return TransactionRow(
      id: data.id.present ? data.id.value : this.id,
      shopName: data.shopName.present ? data.shopName.value : this.shopName,
      itemName: data.itemName.present ? data.itemName.value : this.itemName,
      rawMerchant: data.rawMerchant.present
          ? data.rawMerchant.value
          : this.rawMerchant,
      amount: data.amount.present ? data.amount.value : this.amount,
      source: data.source.present ? data.source.value : this.source,
      sourceDetail: data.sourceDetail.present
          ? data.sourceDetail.value
          : this.sourceDetail,
      category: data.category.present ? data.category.value : this.category,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
      needsReview: data.needsReview.present
          ? data.needsReview.value
          : this.needsReview,
      confidenceScore: data.confidenceScore.present
          ? data.confidenceScore.value
          : this.confidenceScore,
      rawMessageHash: data.rawMessageHash.present
          ? data.rawMessageHash.value
          : this.rawMessageHash,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TransactionRow(')
          ..write('id: $id, ')
          ..write('shopName: $shopName, ')
          ..write('itemName: $itemName, ')
          ..write('rawMerchant: $rawMerchant, ')
          ..write('amount: $amount, ')
          ..write('source: $source, ')
          ..write('sourceDetail: $sourceDetail, ')
          ..write('category: $category, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('needsReview: $needsReview, ')
          ..write('confidenceScore: $confidenceScore, ')
          ..write('rawMessageHash: $rawMessageHash, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    shopName,
    itemName,
    rawMerchant,
    amount,
    source,
    sourceDetail,
    category,
    occurredAt,
    needsReview,
    confidenceScore,
    rawMessageHash,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TransactionRow &&
          other.id == this.id &&
          other.shopName == this.shopName &&
          other.itemName == this.itemName &&
          other.rawMerchant == this.rawMerchant &&
          other.amount == this.amount &&
          other.source == this.source &&
          other.sourceDetail == this.sourceDetail &&
          other.category == this.category &&
          other.occurredAt == this.occurredAt &&
          other.needsReview == this.needsReview &&
          other.confidenceScore == this.confidenceScore &&
          other.rawMessageHash == this.rawMessageHash &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class TransactionsCompanion extends UpdateCompanion<TransactionRow> {
  final Value<String> id;
  final Value<String> shopName;
  final Value<String> itemName;
  final Value<String?> rawMerchant;
  final Value<double> amount;
  final Value<String> source;
  final Value<String?> sourceDetail;
  final Value<String> category;
  final Value<DateTime> occurredAt;
  final Value<bool> needsReview;
  final Value<double> confidenceScore;
  final Value<String?> rawMessageHash;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const TransactionsCompanion({
    this.id = const Value.absent(),
    this.shopName = const Value.absent(),
    this.itemName = const Value.absent(),
    this.rawMerchant = const Value.absent(),
    this.amount = const Value.absent(),
    this.source = const Value.absent(),
    this.sourceDetail = const Value.absent(),
    this.category = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.needsReview = const Value.absent(),
    this.confidenceScore = const Value.absent(),
    this.rawMessageHash = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TransactionsCompanion.insert({
    required String id,
    required String shopName,
    this.itemName = const Value.absent(),
    this.rawMerchant = const Value.absent(),
    required double amount,
    required String source,
    this.sourceDetail = const Value.absent(),
    required String category,
    required DateTime occurredAt,
    this.needsReview = const Value.absent(),
    this.confidenceScore = const Value.absent(),
    this.rawMessageHash = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       shopName = Value(shopName),
       amount = Value(amount),
       source = Value(source),
       category = Value(category),
       occurredAt = Value(occurredAt);
  static Insertable<TransactionRow> custom({
    Expression<String>? id,
    Expression<String>? shopName,
    Expression<String>? itemName,
    Expression<String>? rawMerchant,
    Expression<double>? amount,
    Expression<String>? source,
    Expression<String>? sourceDetail,
    Expression<String>? category,
    Expression<DateTime>? occurredAt,
    Expression<bool>? needsReview,
    Expression<double>? confidenceScore,
    Expression<String>? rawMessageHash,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (shopName != null) 'shop_name': shopName,
      if (itemName != null) 'item_name': itemName,
      if (rawMerchant != null) 'raw_merchant': rawMerchant,
      if (amount != null) 'amount': amount,
      if (source != null) 'source': source,
      if (sourceDetail != null) 'source_detail': sourceDetail,
      if (category != null) 'category': category,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (needsReview != null) 'needs_review': needsReview,
      if (confidenceScore != null) 'confidence_score': confidenceScore,
      if (rawMessageHash != null) 'raw_message_hash': rawMessageHash,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TransactionsCompanion copyWith({
    Value<String>? id,
    Value<String>? shopName,
    Value<String>? itemName,
    Value<String?>? rawMerchant,
    Value<double>? amount,
    Value<String>? source,
    Value<String?>? sourceDetail,
    Value<String>? category,
    Value<DateTime>? occurredAt,
    Value<bool>? needsReview,
    Value<double>? confidenceScore,
    Value<String?>? rawMessageHash,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return TransactionsCompanion(
      id: id ?? this.id,
      shopName: shopName ?? this.shopName,
      itemName: itemName ?? this.itemName,
      rawMerchant: rawMerchant ?? this.rawMerchant,
      amount: amount ?? this.amount,
      source: source ?? this.source,
      sourceDetail: sourceDetail ?? this.sourceDetail,
      category: category ?? this.category,
      occurredAt: occurredAt ?? this.occurredAt,
      needsReview: needsReview ?? this.needsReview,
      confidenceScore: confidenceScore ?? this.confidenceScore,
      rawMessageHash: rawMessageHash ?? this.rawMessageHash,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (shopName.present) {
      map['shop_name'] = Variable<String>(shopName.value);
    }
    if (itemName.present) {
      map['item_name'] = Variable<String>(itemName.value);
    }
    if (rawMerchant.present) {
      map['raw_merchant'] = Variable<String>(rawMerchant.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (sourceDetail.present) {
      map['source_detail'] = Variable<String>(sourceDetail.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<DateTime>(occurredAt.value);
    }
    if (needsReview.present) {
      map['needs_review'] = Variable<bool>(needsReview.value);
    }
    if (confidenceScore.present) {
      map['confidence_score'] = Variable<double>(confidenceScore.value);
    }
    if (rawMessageHash.present) {
      map['raw_message_hash'] = Variable<String>(rawMessageHash.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionsCompanion(')
          ..write('id: $id, ')
          ..write('shopName: $shopName, ')
          ..write('itemName: $itemName, ')
          ..write('rawMerchant: $rawMerchant, ')
          ..write('amount: $amount, ')
          ..write('source: $source, ')
          ..write('sourceDetail: $sourceDetail, ')
          ..write('category: $category, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('needsReview: $needsReview, ')
          ..write('confidenceScore: $confidenceScore, ')
          ..write('rawMessageHash: $rawMessageHash, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MerchantAliasesTable extends MerchantAliases
    with TableInfo<$MerchantAliasesTable, MerchantAliasRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MerchantAliasesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _rawMerchantMeta = const VerificationMeta(
    'rawMerchant',
  );
  @override
  late final GeneratedColumn<String> rawMerchant = GeneratedColumn<String>(
    'raw_merchant',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _aliasNameMeta = const VerificationMeta(
    'aliasName',
  );
  @override
  late final GeneratedColumn<String> aliasName = GeneratedColumn<String>(
    'alias_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _defaultItemNameMeta = const VerificationMeta(
    'defaultItemName',
  );
  @override
  late final GeneratedColumn<String> defaultItemName = GeneratedColumn<String>(
    'default_item_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    rawMerchant,
    aliasName,
    defaultItemName,
    category,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'merchant_aliases';
  @override
  VerificationContext validateIntegrity(
    Insertable<MerchantAliasRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('raw_merchant')) {
      context.handle(
        _rawMerchantMeta,
        rawMerchant.isAcceptableOrUnknown(
          data['raw_merchant']!,
          _rawMerchantMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_rawMerchantMeta);
    }
    if (data.containsKey('alias_name')) {
      context.handle(
        _aliasNameMeta,
        aliasName.isAcceptableOrUnknown(data['alias_name']!, _aliasNameMeta),
      );
    } else if (isInserting) {
      context.missing(_aliasNameMeta);
    }
    if (data.containsKey('default_item_name')) {
      context.handle(
        _defaultItemNameMeta,
        defaultItemName.isAcceptableOrUnknown(
          data['default_item_name']!,
          _defaultItemNameMeta,
        ),
      );
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {rawMerchant};
  @override
  MerchantAliasRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MerchantAliasRow(
      rawMerchant: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raw_merchant'],
      )!,
      aliasName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alias_name'],
      )!,
      defaultItemName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}default_item_name'],
      ),
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $MerchantAliasesTable createAlias(String alias) {
    return $MerchantAliasesTable(attachedDatabase, alias);
  }
}

class MerchantAliasRow extends DataClass
    implements Insertable<MerchantAliasRow> {
  /// Normalized uppercase raw bank string (e.g., 'POS 88321 LHR').
  final String rawMerchant;
  final String aliasName;
  final String? defaultItemName;
  final String category;
  final DateTime updatedAt;
  const MerchantAliasRow({
    required this.rawMerchant,
    required this.aliasName,
    this.defaultItemName,
    required this.category,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['raw_merchant'] = Variable<String>(rawMerchant);
    map['alias_name'] = Variable<String>(aliasName);
    if (!nullToAbsent || defaultItemName != null) {
      map['default_item_name'] = Variable<String>(defaultItemName);
    }
    map['category'] = Variable<String>(category);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  MerchantAliasesCompanion toCompanion(bool nullToAbsent) {
    return MerchantAliasesCompanion(
      rawMerchant: Value(rawMerchant),
      aliasName: Value(aliasName),
      defaultItemName: defaultItemName == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultItemName),
      category: Value(category),
      updatedAt: Value(updatedAt),
    );
  }

  factory MerchantAliasRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MerchantAliasRow(
      rawMerchant: serializer.fromJson<String>(json['rawMerchant']),
      aliasName: serializer.fromJson<String>(json['aliasName']),
      defaultItemName: serializer.fromJson<String?>(json['defaultItemName']),
      category: serializer.fromJson<String>(json['category']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'rawMerchant': serializer.toJson<String>(rawMerchant),
      'aliasName': serializer.toJson<String>(aliasName),
      'defaultItemName': serializer.toJson<String?>(defaultItemName),
      'category': serializer.toJson<String>(category),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  MerchantAliasRow copyWith({
    String? rawMerchant,
    String? aliasName,
    Value<String?> defaultItemName = const Value.absent(),
    String? category,
    DateTime? updatedAt,
  }) => MerchantAliasRow(
    rawMerchant: rawMerchant ?? this.rawMerchant,
    aliasName: aliasName ?? this.aliasName,
    defaultItemName: defaultItemName.present
        ? defaultItemName.value
        : this.defaultItemName,
    category: category ?? this.category,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  MerchantAliasRow copyWithCompanion(MerchantAliasesCompanion data) {
    return MerchantAliasRow(
      rawMerchant: data.rawMerchant.present
          ? data.rawMerchant.value
          : this.rawMerchant,
      aliasName: data.aliasName.present ? data.aliasName.value : this.aliasName,
      defaultItemName: data.defaultItemName.present
          ? data.defaultItemName.value
          : this.defaultItemName,
      category: data.category.present ? data.category.value : this.category,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MerchantAliasRow(')
          ..write('rawMerchant: $rawMerchant, ')
          ..write('aliasName: $aliasName, ')
          ..write('defaultItemName: $defaultItemName, ')
          ..write('category: $category, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(rawMerchant, aliasName, defaultItemName, category, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MerchantAliasRow &&
          other.rawMerchant == this.rawMerchant &&
          other.aliasName == this.aliasName &&
          other.defaultItemName == this.defaultItemName &&
          other.category == this.category &&
          other.updatedAt == this.updatedAt);
}

class MerchantAliasesCompanion extends UpdateCompanion<MerchantAliasRow> {
  final Value<String> rawMerchant;
  final Value<String> aliasName;
  final Value<String?> defaultItemName;
  final Value<String> category;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const MerchantAliasesCompanion({
    this.rawMerchant = const Value.absent(),
    this.aliasName = const Value.absent(),
    this.defaultItemName = const Value.absent(),
    this.category = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MerchantAliasesCompanion.insert({
    required String rawMerchant,
    required String aliasName,
    this.defaultItemName = const Value.absent(),
    required String category,
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : rawMerchant = Value(rawMerchant),
       aliasName = Value(aliasName),
       category = Value(category);
  static Insertable<MerchantAliasRow> custom({
    Expression<String>? rawMerchant,
    Expression<String>? aliasName,
    Expression<String>? defaultItemName,
    Expression<String>? category,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (rawMerchant != null) 'raw_merchant': rawMerchant,
      if (aliasName != null) 'alias_name': aliasName,
      if (defaultItemName != null) 'default_item_name': defaultItemName,
      if (category != null) 'category': category,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MerchantAliasesCompanion copyWith({
    Value<String>? rawMerchant,
    Value<String>? aliasName,
    Value<String?>? defaultItemName,
    Value<String>? category,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return MerchantAliasesCompanion(
      rawMerchant: rawMerchant ?? this.rawMerchant,
      aliasName: aliasName ?? this.aliasName,
      defaultItemName: defaultItemName ?? this.defaultItemName,
      category: category ?? this.category,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (rawMerchant.present) {
      map['raw_merchant'] = Variable<String>(rawMerchant.value);
    }
    if (aliasName.present) {
      map['alias_name'] = Variable<String>(aliasName.value);
    }
    if (defaultItemName.present) {
      map['default_item_name'] = Variable<String>(defaultItemName.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MerchantAliasesCompanion(')
          ..write('rawMerchant: $rawMerchant, ')
          ..write('aliasName: $aliasName, ')
          ..write('defaultItemName: $defaultItemName, ')
          ..write('category: $category, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CategoryBudgetsTable extends CategoryBudgets
    with TableInfo<$CategoryBudgetsTable, CategoryBudgetRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoryBudgetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _monthlyLimitMeta = const VerificationMeta(
    'monthlyLimit',
  );
  @override
  late final GeneratedColumn<int> monthlyLimit = GeneratedColumn<int>(
    'monthly_limit',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isFixedBillMeta = const VerificationMeta(
    'isFixedBill',
  );
  @override
  late final GeneratedColumn<bool> isFixedBill = GeneratedColumn<bool>(
    'is_fixed_bill',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_fixed_bill" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    category,
    monthlyLimit,
    isFixedBill,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'category_budgets';
  @override
  VerificationContext validateIntegrity(
    Insertable<CategoryBudgetRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('monthly_limit')) {
      context.handle(
        _monthlyLimitMeta,
        monthlyLimit.isAcceptableOrUnknown(
          data['monthly_limit']!,
          _monthlyLimitMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_monthlyLimitMeta);
    }
    if (data.containsKey('is_fixed_bill')) {
      context.handle(
        _isFixedBillMeta,
        isFixedBill.isAcceptableOrUnknown(
          data['is_fixed_bill']!,
          _isFixedBillMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {category};
  @override
  CategoryBudgetRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CategoryBudgetRow(
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      monthlyLimit: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}monthly_limit'],
      )!,
      isFixedBill: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_fixed_bill'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $CategoryBudgetsTable createAlias(String alias) {
    return $CategoryBudgetsTable(attachedDatabase, alias);
  }
}

class CategoryBudgetRow extends DataClass
    implements Insertable<CategoryBudgetRow> {
  final String category;
  final int monthlyLimit;
  final bool isFixedBill;
  final DateTime updatedAt;
  const CategoryBudgetRow({
    required this.category,
    required this.monthlyLimit,
    required this.isFixedBill,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['category'] = Variable<String>(category);
    map['monthly_limit'] = Variable<int>(monthlyLimit);
    map['is_fixed_bill'] = Variable<bool>(isFixedBill);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  CategoryBudgetsCompanion toCompanion(bool nullToAbsent) {
    return CategoryBudgetsCompanion(
      category: Value(category),
      monthlyLimit: Value(monthlyLimit),
      isFixedBill: Value(isFixedBill),
      updatedAt: Value(updatedAt),
    );
  }

  factory CategoryBudgetRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CategoryBudgetRow(
      category: serializer.fromJson<String>(json['category']),
      monthlyLimit: serializer.fromJson<int>(json['monthlyLimit']),
      isFixedBill: serializer.fromJson<bool>(json['isFixedBill']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'category': serializer.toJson<String>(category),
      'monthlyLimit': serializer.toJson<int>(monthlyLimit),
      'isFixedBill': serializer.toJson<bool>(isFixedBill),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  CategoryBudgetRow copyWith({
    String? category,
    int? monthlyLimit,
    bool? isFixedBill,
    DateTime? updatedAt,
  }) => CategoryBudgetRow(
    category: category ?? this.category,
    monthlyLimit: monthlyLimit ?? this.monthlyLimit,
    isFixedBill: isFixedBill ?? this.isFixedBill,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  CategoryBudgetRow copyWithCompanion(CategoryBudgetsCompanion data) {
    return CategoryBudgetRow(
      category: data.category.present ? data.category.value : this.category,
      monthlyLimit: data.monthlyLimit.present
          ? data.monthlyLimit.value
          : this.monthlyLimit,
      isFixedBill: data.isFixedBill.present
          ? data.isFixedBill.value
          : this.isFixedBill,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CategoryBudgetRow(')
          ..write('category: $category, ')
          ..write('monthlyLimit: $monthlyLimit, ')
          ..write('isFixedBill: $isFixedBill, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(category, monthlyLimit, isFixedBill, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CategoryBudgetRow &&
          other.category == this.category &&
          other.monthlyLimit == this.monthlyLimit &&
          other.isFixedBill == this.isFixedBill &&
          other.updatedAt == this.updatedAt);
}

class CategoryBudgetsCompanion extends UpdateCompanion<CategoryBudgetRow> {
  final Value<String> category;
  final Value<int> monthlyLimit;
  final Value<bool> isFixedBill;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const CategoryBudgetsCompanion({
    this.category = const Value.absent(),
    this.monthlyLimit = const Value.absent(),
    this.isFixedBill = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoryBudgetsCompanion.insert({
    required String category,
    required int monthlyLimit,
    this.isFixedBill = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : category = Value(category),
       monthlyLimit = Value(monthlyLimit);
  static Insertable<CategoryBudgetRow> custom({
    Expression<String>? category,
    Expression<int>? monthlyLimit,
    Expression<bool>? isFixedBill,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (category != null) 'category': category,
      if (monthlyLimit != null) 'monthly_limit': monthlyLimit,
      if (isFixedBill != null) 'is_fixed_bill': isFixedBill,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoryBudgetsCompanion copyWith({
    Value<String>? category,
    Value<int>? monthlyLimit,
    Value<bool>? isFixedBill,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return CategoryBudgetsCompanion(
      category: category ?? this.category,
      monthlyLimit: monthlyLimit ?? this.monthlyLimit,
      isFixedBill: isFixedBill ?? this.isFixedBill,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (monthlyLimit.present) {
      map['monthly_limit'] = Variable<int>(monthlyLimit.value);
    }
    if (isFixedBill.present) {
      map['is_fixed_bill'] = Variable<bool>(isFixedBill.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoryBudgetsCompanion(')
          ..write('category: $category, ')
          ..write('monthlyLimit: $monthlyLimit, ')
          ..write('isFixedBill: $isFixedBill, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppPreferencesTable extends AppPreferences
    with TableInfo<$AppPreferencesTable, AppPreferenceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppPreferencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _monthlyBudgetMeta = const VerificationMeta(
    'monthlyBudget',
  );
  @override
  late final GeneratedColumn<int> monthlyBudget = GeneratedColumn<int>(
    'monthly_budget',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(80000),
  );
  static const VerificationMeta _fixedBillsMeta = const VerificationMeta(
    'fixedBills',
  );
  @override
  late final GeneratedColumn<int> fixedBills = GeneratedColumn<int>(
    'fixed_bills',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(12000),
  );
  static const VerificationMeta _biometricLockEnabledMeta =
      const VerificationMeta('biometricLockEnabled');
  @override
  late final GeneratedColumn<bool> biometricLockEnabled = GeneratedColumn<bool>(
    'biometric_lock_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("biometric_lock_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _smsCaptureEnabledMeta = const VerificationMeta(
    'smsCaptureEnabled',
  );
  @override
  late final GeneratedColumn<bool> smsCaptureEnabled = GeneratedColumn<bool>(
    'sms_capture_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("sms_capture_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _notificationCaptureEnabledMeta =
      const VerificationMeta('notificationCaptureEnabled');
  @override
  late final GeneratedColumn<bool> notificationCaptureEnabled =
      GeneratedColumn<bool>(
        'notification_capture_enabled',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("notification_capture_enabled" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _onboardingCompletedMeta =
      const VerificationMeta('onboardingCompleted');
  @override
  late final GeneratedColumn<bool> onboardingCompleted = GeneratedColumn<bool>(
    'onboarding_completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("onboarding_completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _allowlistedSendersJsonMeta =
      const VerificationMeta('allowlistedSendersJson');
  @override
  late final GeneratedColumn<String> allowlistedSendersJson =
      GeneratedColumn<String>(
        'allowlisted_senders_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _allowlistedPackagesJsonMeta =
      const VerificationMeta('allowlistedPackagesJson');
  @override
  late final GeneratedColumn<String> allowlistedPackagesJson =
      GeneratedColumn<String>(
        'allowlisted_packages_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _photoUrlMeta = const VerificationMeta(
    'photoUrl',
  );
  @override
  late final GeneratedColumn<String> photoUrl = GeneratedColumn<String>(
    'photo_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _authProviderMeta = const VerificationMeta(
    'authProvider',
  );
  @override
  late final GeneratedColumn<String> authProvider = GeneratedColumn<String>(
    'auth_provider',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('none'),
  );
  static const VerificationMeta _isAuthenticatedMeta = const VerificationMeta(
    'isAuthenticated',
  );
  @override
  late final GeneratedColumn<bool> isAuthenticated = GeneratedColumn<bool>(
    'is_authenticated',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_authenticated" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _storeRawTextMeta = const VerificationMeta(
    'storeRawText',
  );
  @override
  late final GeneratedColumn<bool> storeRawText = GeneratedColumn<bool>(
    'store_raw_text',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("store_raw_text" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _passwordHashMeta = const VerificationMeta(
    'passwordHash',
  );
  @override
  late final GeneratedColumn<String> passwordHash = GeneratedColumn<String>(
    'password_hash',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pendingOtpMeta = const VerificationMeta(
    'pendingOtp',
  );
  @override
  late final GeneratedColumn<String> pendingOtp = GeneratedColumn<String>(
    'pending_otp',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _emailVerifiedMeta = const VerificationMeta(
    'emailVerified',
  );
  @override
  late final GeneratedColumn<bool> emailVerified = GeneratedColumn<bool>(
    'email_verified',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("email_verified" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _budgetAlertPrefsJsonMeta =
      const VerificationMeta('budgetAlertPrefsJson');
  @override
  late final GeneratedColumn<String> budgetAlertPrefsJson =
      GeneratedColumn<String>(
        'budget_alert_prefs_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('{}'),
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    monthlyBudget,
    fixedBills,
    biometricLockEnabled,
    smsCaptureEnabled,
    notificationCaptureEnabled,
    onboardingCompleted,
    allowlistedSendersJson,
    allowlistedPackagesJson,
    displayName,
    email,
    photoUrl,
    authProvider,
    isAuthenticated,
    storeRawText,
    passwordHash,
    pendingOtp,
    emailVerified,
    budgetAlertPrefsJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_preferences';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppPreferenceRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('monthly_budget')) {
      context.handle(
        _monthlyBudgetMeta,
        monthlyBudget.isAcceptableOrUnknown(
          data['monthly_budget']!,
          _monthlyBudgetMeta,
        ),
      );
    }
    if (data.containsKey('fixed_bills')) {
      context.handle(
        _fixedBillsMeta,
        fixedBills.isAcceptableOrUnknown(data['fixed_bills']!, _fixedBillsMeta),
      );
    }
    if (data.containsKey('biometric_lock_enabled')) {
      context.handle(
        _biometricLockEnabledMeta,
        biometricLockEnabled.isAcceptableOrUnknown(
          data['biometric_lock_enabled']!,
          _biometricLockEnabledMeta,
        ),
      );
    }
    if (data.containsKey('sms_capture_enabled')) {
      context.handle(
        _smsCaptureEnabledMeta,
        smsCaptureEnabled.isAcceptableOrUnknown(
          data['sms_capture_enabled']!,
          _smsCaptureEnabledMeta,
        ),
      );
    }
    if (data.containsKey('notification_capture_enabled')) {
      context.handle(
        _notificationCaptureEnabledMeta,
        notificationCaptureEnabled.isAcceptableOrUnknown(
          data['notification_capture_enabled']!,
          _notificationCaptureEnabledMeta,
        ),
      );
    }
    if (data.containsKey('onboarding_completed')) {
      context.handle(
        _onboardingCompletedMeta,
        onboardingCompleted.isAcceptableOrUnknown(
          data['onboarding_completed']!,
          _onboardingCompletedMeta,
        ),
      );
    }
    if (data.containsKey('allowlisted_senders_json')) {
      context.handle(
        _allowlistedSendersJsonMeta,
        allowlistedSendersJson.isAcceptableOrUnknown(
          data['allowlisted_senders_json']!,
          _allowlistedSendersJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_allowlistedSendersJsonMeta);
    }
    if (data.containsKey('allowlisted_packages_json')) {
      context.handle(
        _allowlistedPackagesJsonMeta,
        allowlistedPackagesJson.isAcceptableOrUnknown(
          data['allowlisted_packages_json']!,
          _allowlistedPackagesJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_allowlistedPackagesJsonMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    }
    if (data.containsKey('photo_url')) {
      context.handle(
        _photoUrlMeta,
        photoUrl.isAcceptableOrUnknown(data['photo_url']!, _photoUrlMeta),
      );
    }
    if (data.containsKey('auth_provider')) {
      context.handle(
        _authProviderMeta,
        authProvider.isAcceptableOrUnknown(
          data['auth_provider']!,
          _authProviderMeta,
        ),
      );
    }
    if (data.containsKey('is_authenticated')) {
      context.handle(
        _isAuthenticatedMeta,
        isAuthenticated.isAcceptableOrUnknown(
          data['is_authenticated']!,
          _isAuthenticatedMeta,
        ),
      );
    }
    if (data.containsKey('store_raw_text')) {
      context.handle(
        _storeRawTextMeta,
        storeRawText.isAcceptableOrUnknown(
          data['store_raw_text']!,
          _storeRawTextMeta,
        ),
      );
    }
    if (data.containsKey('password_hash')) {
      context.handle(
        _passwordHashMeta,
        passwordHash.isAcceptableOrUnknown(
          data['password_hash']!,
          _passwordHashMeta,
        ),
      );
    }
    if (data.containsKey('pending_otp')) {
      context.handle(
        _pendingOtpMeta,
        pendingOtp.isAcceptableOrUnknown(data['pending_otp']!, _pendingOtpMeta),
      );
    }
    if (data.containsKey('email_verified')) {
      context.handle(
        _emailVerifiedMeta,
        emailVerified.isAcceptableOrUnknown(
          data['email_verified']!,
          _emailVerifiedMeta,
        ),
      );
    }
    if (data.containsKey('budget_alert_prefs_json')) {
      context.handle(
        _budgetAlertPrefsJsonMeta,
        budgetAlertPrefsJson.isAcceptableOrUnknown(
          data['budget_alert_prefs_json']!,
          _budgetAlertPrefsJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppPreferenceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppPreferenceRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      monthlyBudget: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}monthly_budget'],
      )!,
      fixedBills: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fixed_bills'],
      )!,
      biometricLockEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}biometric_lock_enabled'],
      )!,
      smsCaptureEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sms_capture_enabled'],
      )!,
      notificationCaptureEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}notification_capture_enabled'],
      )!,
      onboardingCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}onboarding_completed'],
      )!,
      allowlistedSendersJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}allowlisted_senders_json'],
      )!,
      allowlistedPackagesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}allowlisted_packages_json'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      )!,
      photoUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_url'],
      ),
      authProvider: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}auth_provider'],
      )!,
      isAuthenticated: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_authenticated'],
      )!,
      storeRawText: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}store_raw_text'],
      )!,
      passwordHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}password_hash'],
      ),
      pendingOtp: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pending_otp'],
      ),
      emailVerified: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}email_verified'],
      )!,
      budgetAlertPrefsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}budget_alert_prefs_json'],
      )!,
    );
  }

  @override
  $AppPreferencesTable createAlias(String alias) {
    return $AppPreferencesTable(attachedDatabase, alias);
  }
}

class AppPreferenceRow extends DataClass
    implements Insertable<AppPreferenceRow> {
  final int id;
  final int monthlyBudget;
  final int fixedBills;
  final bool biometricLockEnabled;
  final bool smsCaptureEnabled;
  final bool notificationCaptureEnabled;
  final bool onboardingCompleted;
  final String allowlistedSendersJson;
  final String allowlistedPackagesJson;
  final String displayName;
  final String email;
  final String? photoUrl;

  /// 'none' | 'google' | 'email' | 'guest'
  final String authProvider;
  final bool isAuthenticated;
  final bool storeRawText;
  final String? passwordHash;
  final String? pendingOtp;
  final bool emailVerified;
  final String budgetAlertPrefsJson;
  const AppPreferenceRow({
    required this.id,
    required this.monthlyBudget,
    required this.fixedBills,
    required this.biometricLockEnabled,
    required this.smsCaptureEnabled,
    required this.notificationCaptureEnabled,
    required this.onboardingCompleted,
    required this.allowlistedSendersJson,
    required this.allowlistedPackagesJson,
    required this.displayName,
    required this.email,
    this.photoUrl,
    required this.authProvider,
    required this.isAuthenticated,
    required this.storeRawText,
    this.passwordHash,
    this.pendingOtp,
    required this.emailVerified,
    required this.budgetAlertPrefsJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['monthly_budget'] = Variable<int>(monthlyBudget);
    map['fixed_bills'] = Variable<int>(fixedBills);
    map['biometric_lock_enabled'] = Variable<bool>(biometricLockEnabled);
    map['sms_capture_enabled'] = Variable<bool>(smsCaptureEnabled);
    map['notification_capture_enabled'] = Variable<bool>(
      notificationCaptureEnabled,
    );
    map['onboarding_completed'] = Variable<bool>(onboardingCompleted);
    map['allowlisted_senders_json'] = Variable<String>(allowlistedSendersJson);
    map['allowlisted_packages_json'] = Variable<String>(
      allowlistedPackagesJson,
    );
    map['display_name'] = Variable<String>(displayName);
    map['email'] = Variable<String>(email);
    if (!nullToAbsent || photoUrl != null) {
      map['photo_url'] = Variable<String>(photoUrl);
    }
    map['auth_provider'] = Variable<String>(authProvider);
    map['is_authenticated'] = Variable<bool>(isAuthenticated);
    map['store_raw_text'] = Variable<bool>(storeRawText);
    if (!nullToAbsent || passwordHash != null) {
      map['password_hash'] = Variable<String>(passwordHash);
    }
    if (!nullToAbsent || pendingOtp != null) {
      map['pending_otp'] = Variable<String>(pendingOtp);
    }
    map['email_verified'] = Variable<bool>(emailVerified);
    map['budget_alert_prefs_json'] = Variable<String>(budgetAlertPrefsJson);
    return map;
  }

  AppPreferencesCompanion toCompanion(bool nullToAbsent) {
    return AppPreferencesCompanion(
      id: Value(id),
      monthlyBudget: Value(monthlyBudget),
      fixedBills: Value(fixedBills),
      biometricLockEnabled: Value(biometricLockEnabled),
      smsCaptureEnabled: Value(smsCaptureEnabled),
      notificationCaptureEnabled: Value(notificationCaptureEnabled),
      onboardingCompleted: Value(onboardingCompleted),
      allowlistedSendersJson: Value(allowlistedSendersJson),
      allowlistedPackagesJson: Value(allowlistedPackagesJson),
      displayName: Value(displayName),
      email: Value(email),
      photoUrl: photoUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(photoUrl),
      authProvider: Value(authProvider),
      isAuthenticated: Value(isAuthenticated),
      storeRawText: Value(storeRawText),
      passwordHash: passwordHash == null && nullToAbsent
          ? const Value.absent()
          : Value(passwordHash),
      pendingOtp: pendingOtp == null && nullToAbsent
          ? const Value.absent()
          : Value(pendingOtp),
      emailVerified: Value(emailVerified),
      budgetAlertPrefsJson: Value(budgetAlertPrefsJson),
    );
  }

  factory AppPreferenceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppPreferenceRow(
      id: serializer.fromJson<int>(json['id']),
      monthlyBudget: serializer.fromJson<int>(json['monthlyBudget']),
      fixedBills: serializer.fromJson<int>(json['fixedBills']),
      biometricLockEnabled: serializer.fromJson<bool>(
        json['biometricLockEnabled'],
      ),
      smsCaptureEnabled: serializer.fromJson<bool>(json['smsCaptureEnabled']),
      notificationCaptureEnabled: serializer.fromJson<bool>(
        json['notificationCaptureEnabled'],
      ),
      onboardingCompleted: serializer.fromJson<bool>(
        json['onboardingCompleted'],
      ),
      allowlistedSendersJson: serializer.fromJson<String>(
        json['allowlistedSendersJson'],
      ),
      allowlistedPackagesJson: serializer.fromJson<String>(
        json['allowlistedPackagesJson'],
      ),
      displayName: serializer.fromJson<String>(json['displayName']),
      email: serializer.fromJson<String>(json['email']),
      photoUrl: serializer.fromJson<String?>(json['photoUrl']),
      authProvider: serializer.fromJson<String>(json['authProvider']),
      isAuthenticated: serializer.fromJson<bool>(json['isAuthenticated']),
      storeRawText: serializer.fromJson<bool>(json['storeRawText']),
      passwordHash: serializer.fromJson<String?>(json['passwordHash']),
      pendingOtp: serializer.fromJson<String?>(json['pendingOtp']),
      emailVerified: serializer.fromJson<bool>(json['emailVerified']),
      budgetAlertPrefsJson: serializer.fromJson<String>(
        json['budgetAlertPrefsJson'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'monthlyBudget': serializer.toJson<int>(monthlyBudget),
      'fixedBills': serializer.toJson<int>(fixedBills),
      'biometricLockEnabled': serializer.toJson<bool>(biometricLockEnabled),
      'smsCaptureEnabled': serializer.toJson<bool>(smsCaptureEnabled),
      'notificationCaptureEnabled': serializer.toJson<bool>(
        notificationCaptureEnabled,
      ),
      'onboardingCompleted': serializer.toJson<bool>(onboardingCompleted),
      'allowlistedSendersJson': serializer.toJson<String>(
        allowlistedSendersJson,
      ),
      'allowlistedPackagesJson': serializer.toJson<String>(
        allowlistedPackagesJson,
      ),
      'displayName': serializer.toJson<String>(displayName),
      'email': serializer.toJson<String>(email),
      'photoUrl': serializer.toJson<String?>(photoUrl),
      'authProvider': serializer.toJson<String>(authProvider),
      'isAuthenticated': serializer.toJson<bool>(isAuthenticated),
      'storeRawText': serializer.toJson<bool>(storeRawText),
      'passwordHash': serializer.toJson<String?>(passwordHash),
      'pendingOtp': serializer.toJson<String?>(pendingOtp),
      'emailVerified': serializer.toJson<bool>(emailVerified),
      'budgetAlertPrefsJson': serializer.toJson<String>(budgetAlertPrefsJson),
    };
  }

  AppPreferenceRow copyWith({
    int? id,
    int? monthlyBudget,
    int? fixedBills,
    bool? biometricLockEnabled,
    bool? smsCaptureEnabled,
    bool? notificationCaptureEnabled,
    bool? onboardingCompleted,
    String? allowlistedSendersJson,
    String? allowlistedPackagesJson,
    String? displayName,
    String? email,
    Value<String?> photoUrl = const Value.absent(),
    String? authProvider,
    bool? isAuthenticated,
    bool? storeRawText,
    Value<String?> passwordHash = const Value.absent(),
    Value<String?> pendingOtp = const Value.absent(),
    bool? emailVerified,
    String? budgetAlertPrefsJson,
  }) => AppPreferenceRow(
    id: id ?? this.id,
    monthlyBudget: monthlyBudget ?? this.monthlyBudget,
    fixedBills: fixedBills ?? this.fixedBills,
    biometricLockEnabled: biometricLockEnabled ?? this.biometricLockEnabled,
    smsCaptureEnabled: smsCaptureEnabled ?? this.smsCaptureEnabled,
    notificationCaptureEnabled:
        notificationCaptureEnabled ?? this.notificationCaptureEnabled,
    onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
    allowlistedSendersJson:
        allowlistedSendersJson ?? this.allowlistedSendersJson,
    allowlistedPackagesJson:
        allowlistedPackagesJson ?? this.allowlistedPackagesJson,
    displayName: displayName ?? this.displayName,
    email: email ?? this.email,
    photoUrl: photoUrl.present ? photoUrl.value : this.photoUrl,
    authProvider: authProvider ?? this.authProvider,
    isAuthenticated: isAuthenticated ?? this.isAuthenticated,
    storeRawText: storeRawText ?? this.storeRawText,
    passwordHash: passwordHash.present ? passwordHash.value : this.passwordHash,
    pendingOtp: pendingOtp.present ? pendingOtp.value : this.pendingOtp,
    emailVerified: emailVerified ?? this.emailVerified,
    budgetAlertPrefsJson: budgetAlertPrefsJson ?? this.budgetAlertPrefsJson,
  );
  AppPreferenceRow copyWithCompanion(AppPreferencesCompanion data) {
    return AppPreferenceRow(
      id: data.id.present ? data.id.value : this.id,
      monthlyBudget: data.monthlyBudget.present
          ? data.monthlyBudget.value
          : this.monthlyBudget,
      fixedBills: data.fixedBills.present
          ? data.fixedBills.value
          : this.fixedBills,
      biometricLockEnabled: data.biometricLockEnabled.present
          ? data.biometricLockEnabled.value
          : this.biometricLockEnabled,
      smsCaptureEnabled: data.smsCaptureEnabled.present
          ? data.smsCaptureEnabled.value
          : this.smsCaptureEnabled,
      notificationCaptureEnabled: data.notificationCaptureEnabled.present
          ? data.notificationCaptureEnabled.value
          : this.notificationCaptureEnabled,
      onboardingCompleted: data.onboardingCompleted.present
          ? data.onboardingCompleted.value
          : this.onboardingCompleted,
      allowlistedSendersJson: data.allowlistedSendersJson.present
          ? data.allowlistedSendersJson.value
          : this.allowlistedSendersJson,
      allowlistedPackagesJson: data.allowlistedPackagesJson.present
          ? data.allowlistedPackagesJson.value
          : this.allowlistedPackagesJson,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      email: data.email.present ? data.email.value : this.email,
      photoUrl: data.photoUrl.present ? data.photoUrl.value : this.photoUrl,
      authProvider: data.authProvider.present
          ? data.authProvider.value
          : this.authProvider,
      isAuthenticated: data.isAuthenticated.present
          ? data.isAuthenticated.value
          : this.isAuthenticated,
      storeRawText: data.storeRawText.present
          ? data.storeRawText.value
          : this.storeRawText,
      passwordHash: data.passwordHash.present
          ? data.passwordHash.value
          : this.passwordHash,
      pendingOtp: data.pendingOtp.present
          ? data.pendingOtp.value
          : this.pendingOtp,
      emailVerified: data.emailVerified.present
          ? data.emailVerified.value
          : this.emailVerified,
      budgetAlertPrefsJson: data.budgetAlertPrefsJson.present
          ? data.budgetAlertPrefsJson.value
          : this.budgetAlertPrefsJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppPreferenceRow(')
          ..write('id: $id, ')
          ..write('monthlyBudget: $monthlyBudget, ')
          ..write('fixedBills: $fixedBills, ')
          ..write('biometricLockEnabled: $biometricLockEnabled, ')
          ..write('smsCaptureEnabled: $smsCaptureEnabled, ')
          ..write('notificationCaptureEnabled: $notificationCaptureEnabled, ')
          ..write('onboardingCompleted: $onboardingCompleted, ')
          ..write('allowlistedSendersJson: $allowlistedSendersJson, ')
          ..write('allowlistedPackagesJson: $allowlistedPackagesJson, ')
          ..write('displayName: $displayName, ')
          ..write('email: $email, ')
          ..write('photoUrl: $photoUrl, ')
          ..write('authProvider: $authProvider, ')
          ..write('isAuthenticated: $isAuthenticated, ')
          ..write('storeRawText: $storeRawText, ')
          ..write('passwordHash: $passwordHash, ')
          ..write('pendingOtp: $pendingOtp, ')
          ..write('emailVerified: $emailVerified, ')
          ..write('budgetAlertPrefsJson: $budgetAlertPrefsJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    monthlyBudget,
    fixedBills,
    biometricLockEnabled,
    smsCaptureEnabled,
    notificationCaptureEnabled,
    onboardingCompleted,
    allowlistedSendersJson,
    allowlistedPackagesJson,
    displayName,
    email,
    photoUrl,
    authProvider,
    isAuthenticated,
    storeRawText,
    passwordHash,
    pendingOtp,
    emailVerified,
    budgetAlertPrefsJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppPreferenceRow &&
          other.id == this.id &&
          other.monthlyBudget == this.monthlyBudget &&
          other.fixedBills == this.fixedBills &&
          other.biometricLockEnabled == this.biometricLockEnabled &&
          other.smsCaptureEnabled == this.smsCaptureEnabled &&
          other.notificationCaptureEnabled == this.notificationCaptureEnabled &&
          other.onboardingCompleted == this.onboardingCompleted &&
          other.allowlistedSendersJson == this.allowlistedSendersJson &&
          other.allowlistedPackagesJson == this.allowlistedPackagesJson &&
          other.displayName == this.displayName &&
          other.email == this.email &&
          other.photoUrl == this.photoUrl &&
          other.authProvider == this.authProvider &&
          other.isAuthenticated == this.isAuthenticated &&
          other.storeRawText == this.storeRawText &&
          other.passwordHash == this.passwordHash &&
          other.pendingOtp == this.pendingOtp &&
          other.emailVerified == this.emailVerified &&
          other.budgetAlertPrefsJson == this.budgetAlertPrefsJson);
}

class AppPreferencesCompanion extends UpdateCompanion<AppPreferenceRow> {
  final Value<int> id;
  final Value<int> monthlyBudget;
  final Value<int> fixedBills;
  final Value<bool> biometricLockEnabled;
  final Value<bool> smsCaptureEnabled;
  final Value<bool> notificationCaptureEnabled;
  final Value<bool> onboardingCompleted;
  final Value<String> allowlistedSendersJson;
  final Value<String> allowlistedPackagesJson;
  final Value<String> displayName;
  final Value<String> email;
  final Value<String?> photoUrl;
  final Value<String> authProvider;
  final Value<bool> isAuthenticated;
  final Value<bool> storeRawText;
  final Value<String?> passwordHash;
  final Value<String?> pendingOtp;
  final Value<bool> emailVerified;
  final Value<String> budgetAlertPrefsJson;
  const AppPreferencesCompanion({
    this.id = const Value.absent(),
    this.monthlyBudget = const Value.absent(),
    this.fixedBills = const Value.absent(),
    this.biometricLockEnabled = const Value.absent(),
    this.smsCaptureEnabled = const Value.absent(),
    this.notificationCaptureEnabled = const Value.absent(),
    this.onboardingCompleted = const Value.absent(),
    this.allowlistedSendersJson = const Value.absent(),
    this.allowlistedPackagesJson = const Value.absent(),
    this.displayName = const Value.absent(),
    this.email = const Value.absent(),
    this.photoUrl = const Value.absent(),
    this.authProvider = const Value.absent(),
    this.isAuthenticated = const Value.absent(),
    this.storeRawText = const Value.absent(),
    this.passwordHash = const Value.absent(),
    this.pendingOtp = const Value.absent(),
    this.emailVerified = const Value.absent(),
    this.budgetAlertPrefsJson = const Value.absent(),
  });
  AppPreferencesCompanion.insert({
    this.id = const Value.absent(),
    this.monthlyBudget = const Value.absent(),
    this.fixedBills = const Value.absent(),
    this.biometricLockEnabled = const Value.absent(),
    this.smsCaptureEnabled = const Value.absent(),
    this.notificationCaptureEnabled = const Value.absent(),
    this.onboardingCompleted = const Value.absent(),
    required String allowlistedSendersJson,
    required String allowlistedPackagesJson,
    this.displayName = const Value.absent(),
    this.email = const Value.absent(),
    this.photoUrl = const Value.absent(),
    this.authProvider = const Value.absent(),
    this.isAuthenticated = const Value.absent(),
    this.storeRawText = const Value.absent(),
    this.passwordHash = const Value.absent(),
    this.pendingOtp = const Value.absent(),
    this.emailVerified = const Value.absent(),
    this.budgetAlertPrefsJson = const Value.absent(),
  }) : allowlistedSendersJson = Value(allowlistedSendersJson),
       allowlistedPackagesJson = Value(allowlistedPackagesJson);
  static Insertable<AppPreferenceRow> custom({
    Expression<int>? id,
    Expression<int>? monthlyBudget,
    Expression<int>? fixedBills,
    Expression<bool>? biometricLockEnabled,
    Expression<bool>? smsCaptureEnabled,
    Expression<bool>? notificationCaptureEnabled,
    Expression<bool>? onboardingCompleted,
    Expression<String>? allowlistedSendersJson,
    Expression<String>? allowlistedPackagesJson,
    Expression<String>? displayName,
    Expression<String>? email,
    Expression<String>? photoUrl,
    Expression<String>? authProvider,
    Expression<bool>? isAuthenticated,
    Expression<bool>? storeRawText,
    Expression<String>? passwordHash,
    Expression<String>? pendingOtp,
    Expression<bool>? emailVerified,
    Expression<String>? budgetAlertPrefsJson,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (monthlyBudget != null) 'monthly_budget': monthlyBudget,
      if (fixedBills != null) 'fixed_bills': fixedBills,
      if (biometricLockEnabled != null)
        'biometric_lock_enabled': biometricLockEnabled,
      if (smsCaptureEnabled != null) 'sms_capture_enabled': smsCaptureEnabled,
      if (notificationCaptureEnabled != null)
        'notification_capture_enabled': notificationCaptureEnabled,
      if (onboardingCompleted != null)
        'onboarding_completed': onboardingCompleted,
      if (allowlistedSendersJson != null)
        'allowlisted_senders_json': allowlistedSendersJson,
      if (allowlistedPackagesJson != null)
        'allowlisted_packages_json': allowlistedPackagesJson,
      if (displayName != null) 'display_name': displayName,
      if (email != null) 'email': email,
      if (photoUrl != null) 'photo_url': photoUrl,
      if (authProvider != null) 'auth_provider': authProvider,
      if (isAuthenticated != null) 'is_authenticated': isAuthenticated,
      if (storeRawText != null) 'store_raw_text': storeRawText,
      if (passwordHash != null) 'password_hash': passwordHash,
      if (pendingOtp != null) 'pending_otp': pendingOtp,
      if (emailVerified != null) 'email_verified': emailVerified,
      if (budgetAlertPrefsJson != null)
        'budget_alert_prefs_json': budgetAlertPrefsJson,
    });
  }

  AppPreferencesCompanion copyWith({
    Value<int>? id,
    Value<int>? monthlyBudget,
    Value<int>? fixedBills,
    Value<bool>? biometricLockEnabled,
    Value<bool>? smsCaptureEnabled,
    Value<bool>? notificationCaptureEnabled,
    Value<bool>? onboardingCompleted,
    Value<String>? allowlistedSendersJson,
    Value<String>? allowlistedPackagesJson,
    Value<String>? displayName,
    Value<String>? email,
    Value<String?>? photoUrl,
    Value<String>? authProvider,
    Value<bool>? isAuthenticated,
    Value<bool>? storeRawText,
    Value<String?>? passwordHash,
    Value<String?>? pendingOtp,
    Value<bool>? emailVerified,
    Value<String>? budgetAlertPrefsJson,
  }) {
    return AppPreferencesCompanion(
      id: id ?? this.id,
      monthlyBudget: monthlyBudget ?? this.monthlyBudget,
      fixedBills: fixedBills ?? this.fixedBills,
      biometricLockEnabled: biometricLockEnabled ?? this.biometricLockEnabled,
      smsCaptureEnabled: smsCaptureEnabled ?? this.smsCaptureEnabled,
      notificationCaptureEnabled:
          notificationCaptureEnabled ?? this.notificationCaptureEnabled,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      allowlistedSendersJson:
          allowlistedSendersJson ?? this.allowlistedSendersJson,
      allowlistedPackagesJson:
          allowlistedPackagesJson ?? this.allowlistedPackagesJson,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      authProvider: authProvider ?? this.authProvider,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      storeRawText: storeRawText ?? this.storeRawText,
      passwordHash: passwordHash ?? this.passwordHash,
      pendingOtp: pendingOtp ?? this.pendingOtp,
      emailVerified: emailVerified ?? this.emailVerified,
      budgetAlertPrefsJson: budgetAlertPrefsJson ?? this.budgetAlertPrefsJson,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (monthlyBudget.present) {
      map['monthly_budget'] = Variable<int>(monthlyBudget.value);
    }
    if (fixedBills.present) {
      map['fixed_bills'] = Variable<int>(fixedBills.value);
    }
    if (biometricLockEnabled.present) {
      map['biometric_lock_enabled'] = Variable<bool>(
        biometricLockEnabled.value,
      );
    }
    if (smsCaptureEnabled.present) {
      map['sms_capture_enabled'] = Variable<bool>(smsCaptureEnabled.value);
    }
    if (notificationCaptureEnabled.present) {
      map['notification_capture_enabled'] = Variable<bool>(
        notificationCaptureEnabled.value,
      );
    }
    if (onboardingCompleted.present) {
      map['onboarding_completed'] = Variable<bool>(onboardingCompleted.value);
    }
    if (allowlistedSendersJson.present) {
      map['allowlisted_senders_json'] = Variable<String>(
        allowlistedSendersJson.value,
      );
    }
    if (allowlistedPackagesJson.present) {
      map['allowlisted_packages_json'] = Variable<String>(
        allowlistedPackagesJson.value,
      );
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (photoUrl.present) {
      map['photo_url'] = Variable<String>(photoUrl.value);
    }
    if (authProvider.present) {
      map['auth_provider'] = Variable<String>(authProvider.value);
    }
    if (isAuthenticated.present) {
      map['is_authenticated'] = Variable<bool>(isAuthenticated.value);
    }
    if (storeRawText.present) {
      map['store_raw_text'] = Variable<bool>(storeRawText.value);
    }
    if (passwordHash.present) {
      map['password_hash'] = Variable<String>(passwordHash.value);
    }
    if (pendingOtp.present) {
      map['pending_otp'] = Variable<String>(pendingOtp.value);
    }
    if (emailVerified.present) {
      map['email_verified'] = Variable<bool>(emailVerified.value);
    }
    if (budgetAlertPrefsJson.present) {
      map['budget_alert_prefs_json'] = Variable<String>(
        budgetAlertPrefsJson.value,
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppPreferencesCompanion(')
          ..write('id: $id, ')
          ..write('monthlyBudget: $monthlyBudget, ')
          ..write('fixedBills: $fixedBills, ')
          ..write('biometricLockEnabled: $biometricLockEnabled, ')
          ..write('smsCaptureEnabled: $smsCaptureEnabled, ')
          ..write('notificationCaptureEnabled: $notificationCaptureEnabled, ')
          ..write('onboardingCompleted: $onboardingCompleted, ')
          ..write('allowlistedSendersJson: $allowlistedSendersJson, ')
          ..write('allowlistedPackagesJson: $allowlistedPackagesJson, ')
          ..write('displayName: $displayName, ')
          ..write('email: $email, ')
          ..write('photoUrl: $photoUrl, ')
          ..write('authProvider: $authProvider, ')
          ..write('isAuthenticated: $isAuthenticated, ')
          ..write('storeRawText: $storeRawText, ')
          ..write('passwordHash: $passwordHash, ')
          ..write('pendingOtp: $pendingOtp, ')
          ..write('emailVerified: $emailVerified, ')
          ..write('budgetAlertPrefsJson: $budgetAlertPrefsJson')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $TransactionsTable transactions = $TransactionsTable(this);
  late final $MerchantAliasesTable merchantAliases = $MerchantAliasesTable(
    this,
  );
  late final $CategoryBudgetsTable categoryBudgets = $CategoryBudgetsTable(
    this,
  );
  late final $AppPreferencesTable appPreferences = $AppPreferencesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    transactions,
    merchantAliases,
    categoryBudgets,
    appPreferences,
  ];
}

typedef $$TransactionsTableCreateCompanionBuilder =
    TransactionsCompanion Function({
      required String id,
      required String shopName,
      Value<String> itemName,
      Value<String?> rawMerchant,
      required double amount,
      required String source,
      Value<String?> sourceDetail,
      required String category,
      required DateTime occurredAt,
      Value<bool> needsReview,
      Value<double> confidenceScore,
      Value<String?> rawMessageHash,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$TransactionsTableUpdateCompanionBuilder =
    TransactionsCompanion Function({
      Value<String> id,
      Value<String> shopName,
      Value<String> itemName,
      Value<String?> rawMerchant,
      Value<double> amount,
      Value<String> source,
      Value<String?> sourceDetail,
      Value<String> category,
      Value<DateTime> occurredAt,
      Value<bool> needsReview,
      Value<double> confidenceScore,
      Value<String?> rawMessageHash,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$TransactionsTableFilterComposer
    extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shopName => $composableBuilder(
    column: $table.shopName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemName => $composableBuilder(
    column: $table.itemName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rawMerchant => $composableBuilder(
    column: $table.rawMerchant,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceDetail => $composableBuilder(
    column: $table.sourceDetail,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get needsReview => $composableBuilder(
    column: $table.needsReview,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get confidenceScore => $composableBuilder(
    column: $table.confidenceScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rawMessageHash => $composableBuilder(
    column: $table.rawMessageHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TransactionsTableOrderingComposer
    extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shopName => $composableBuilder(
    column: $table.shopName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemName => $composableBuilder(
    column: $table.itemName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rawMerchant => $composableBuilder(
    column: $table.rawMerchant,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceDetail => $composableBuilder(
    column: $table.sourceDetail,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get needsReview => $composableBuilder(
    column: $table.needsReview,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get confidenceScore => $composableBuilder(
    column: $table.confidenceScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rawMessageHash => $composableBuilder(
    column: $table.rawMessageHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TransactionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get shopName =>
      $composableBuilder(column: $table.shopName, builder: (column) => column);

  GeneratedColumn<String> get itemName =>
      $composableBuilder(column: $table.itemName, builder: (column) => column);

  GeneratedColumn<String> get rawMerchant => $composableBuilder(
    column: $table.rawMerchant,
    builder: (column) => column,
  );

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get sourceDetail => $composableBuilder(
    column: $table.sourceDetail,
    builder: (column) => column,
  );

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get needsReview => $composableBuilder(
    column: $table.needsReview,
    builder: (column) => column,
  );

  GeneratedColumn<double> get confidenceScore => $composableBuilder(
    column: $table.confidenceScore,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rawMessageHash => $composableBuilder(
    column: $table.rawMessageHash,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$TransactionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TransactionsTable,
          TransactionRow,
          $$TransactionsTableFilterComposer,
          $$TransactionsTableOrderingComposer,
          $$TransactionsTableAnnotationComposer,
          $$TransactionsTableCreateCompanionBuilder,
          $$TransactionsTableUpdateCompanionBuilder,
          (
            TransactionRow,
            BaseReferences<_$AppDatabase, $TransactionsTable, TransactionRow>,
          ),
          TransactionRow,
          PrefetchHooks Function()
        > {
  $$TransactionsTableTableManager(_$AppDatabase db, $TransactionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TransactionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TransactionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TransactionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> shopName = const Value.absent(),
                Value<String> itemName = const Value.absent(),
                Value<String?> rawMerchant = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String?> sourceDetail = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<DateTime> occurredAt = const Value.absent(),
                Value<bool> needsReview = const Value.absent(),
                Value<double> confidenceScore = const Value.absent(),
                Value<String?> rawMessageHash = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TransactionsCompanion(
                id: id,
                shopName: shopName,
                itemName: itemName,
                rawMerchant: rawMerchant,
                amount: amount,
                source: source,
                sourceDetail: sourceDetail,
                category: category,
                occurredAt: occurredAt,
                needsReview: needsReview,
                confidenceScore: confidenceScore,
                rawMessageHash: rawMessageHash,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String shopName,
                Value<String> itemName = const Value.absent(),
                Value<String?> rawMerchant = const Value.absent(),
                required double amount,
                required String source,
                Value<String?> sourceDetail = const Value.absent(),
                required String category,
                required DateTime occurredAt,
                Value<bool> needsReview = const Value.absent(),
                Value<double> confidenceScore = const Value.absent(),
                Value<String?> rawMessageHash = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TransactionsCompanion.insert(
                id: id,
                shopName: shopName,
                itemName: itemName,
                rawMerchant: rawMerchant,
                amount: amount,
                source: source,
                sourceDetail: sourceDetail,
                category: category,
                occurredAt: occurredAt,
                needsReview: needsReview,
                confidenceScore: confidenceScore,
                rawMessageHash: rawMessageHash,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TransactionsTable, TransactionRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $TransactionsTable,
                    TransactionRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TransactionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TransactionsTable,
      TransactionRow,
      $$TransactionsTableFilterComposer,
      $$TransactionsTableOrderingComposer,
      $$TransactionsTableAnnotationComposer,
      $$TransactionsTableCreateCompanionBuilder,
      $$TransactionsTableUpdateCompanionBuilder,
      (
        TransactionRow,
        BaseReferences<_$AppDatabase, $TransactionsTable, TransactionRow>,
      ),
      TransactionRow,
      PrefetchHooks Function()
    >;
typedef $$MerchantAliasesTableCreateCompanionBuilder =
    MerchantAliasesCompanion Function({
      required String rawMerchant,
      required String aliasName,
      Value<String?> defaultItemName,
      required String category,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$MerchantAliasesTableUpdateCompanionBuilder =
    MerchantAliasesCompanion Function({
      Value<String> rawMerchant,
      Value<String> aliasName,
      Value<String?> defaultItemName,
      Value<String> category,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$MerchantAliasesTableFilterComposer
    extends Composer<_$AppDatabase, $MerchantAliasesTable> {
  $$MerchantAliasesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get rawMerchant => $composableBuilder(
    column: $table.rawMerchant,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aliasName => $composableBuilder(
    column: $table.aliasName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defaultItemName => $composableBuilder(
    column: $table.defaultItemName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MerchantAliasesTableOrderingComposer
    extends Composer<_$AppDatabase, $MerchantAliasesTable> {
  $$MerchantAliasesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get rawMerchant => $composableBuilder(
    column: $table.rawMerchant,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aliasName => $composableBuilder(
    column: $table.aliasName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultItemName => $composableBuilder(
    column: $table.defaultItemName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MerchantAliasesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MerchantAliasesTable> {
  $$MerchantAliasesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get rawMerchant => $composableBuilder(
    column: $table.rawMerchant,
    builder: (column) => column,
  );

  GeneratedColumn<String> get aliasName =>
      $composableBuilder(column: $table.aliasName, builder: (column) => column);

  GeneratedColumn<String> get defaultItemName => $composableBuilder(
    column: $table.defaultItemName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$MerchantAliasesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MerchantAliasesTable,
          MerchantAliasRow,
          $$MerchantAliasesTableFilterComposer,
          $$MerchantAliasesTableOrderingComposer,
          $$MerchantAliasesTableAnnotationComposer,
          $$MerchantAliasesTableCreateCompanionBuilder,
          $$MerchantAliasesTableUpdateCompanionBuilder,
          (
            MerchantAliasRow,
            BaseReferences<
              _$AppDatabase,
              $MerchantAliasesTable,
              MerchantAliasRow
            >,
          ),
          MerchantAliasRow,
          PrefetchHooks Function()
        > {
  $$MerchantAliasesTableTableManager(
    _$AppDatabase db,
    $MerchantAliasesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MerchantAliasesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MerchantAliasesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MerchantAliasesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> rawMerchant = const Value.absent(),
                Value<String> aliasName = const Value.absent(),
                Value<String?> defaultItemName = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MerchantAliasesCompanion(
                rawMerchant: rawMerchant,
                aliasName: aliasName,
                defaultItemName: defaultItemName,
                category: category,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String rawMerchant,
                required String aliasName,
                Value<String?> defaultItemName = const Value.absent(),
                required String category,
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MerchantAliasesCompanion.insert(
                rawMerchant: rawMerchant,
                aliasName: aliasName,
                defaultItemName: defaultItemName,
                category: category,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MerchantAliasesTable, MerchantAliasRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $MerchantAliasesTable,
                    MerchantAliasRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MerchantAliasesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MerchantAliasesTable,
      MerchantAliasRow,
      $$MerchantAliasesTableFilterComposer,
      $$MerchantAliasesTableOrderingComposer,
      $$MerchantAliasesTableAnnotationComposer,
      $$MerchantAliasesTableCreateCompanionBuilder,
      $$MerchantAliasesTableUpdateCompanionBuilder,
      (
        MerchantAliasRow,
        BaseReferences<_$AppDatabase, $MerchantAliasesTable, MerchantAliasRow>,
      ),
      MerchantAliasRow,
      PrefetchHooks Function()
    >;
typedef $$CategoryBudgetsTableCreateCompanionBuilder =
    CategoryBudgetsCompanion Function({
      required String category,
      required int monthlyLimit,
      Value<bool> isFixedBill,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$CategoryBudgetsTableUpdateCompanionBuilder =
    CategoryBudgetsCompanion Function({
      Value<String> category,
      Value<int> monthlyLimit,
      Value<bool> isFixedBill,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$CategoryBudgetsTableFilterComposer
    extends Composer<_$AppDatabase, $CategoryBudgetsTable> {
  $$CategoryBudgetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get monthlyLimit => $composableBuilder(
    column: $table.monthlyLimit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFixedBill => $composableBuilder(
    column: $table.isFixedBill,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CategoryBudgetsTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoryBudgetsTable> {
  $$CategoryBudgetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get monthlyLimit => $composableBuilder(
    column: $table.monthlyLimit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFixedBill => $composableBuilder(
    column: $table.isFixedBill,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CategoryBudgetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoryBudgetsTable> {
  $$CategoryBudgetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<int> get monthlyLimit => $composableBuilder(
    column: $table.monthlyLimit,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isFixedBill => $composableBuilder(
    column: $table.isFixedBill,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$CategoryBudgetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoryBudgetsTable,
          CategoryBudgetRow,
          $$CategoryBudgetsTableFilterComposer,
          $$CategoryBudgetsTableOrderingComposer,
          $$CategoryBudgetsTableAnnotationComposer,
          $$CategoryBudgetsTableCreateCompanionBuilder,
          $$CategoryBudgetsTableUpdateCompanionBuilder,
          (
            CategoryBudgetRow,
            BaseReferences<
              _$AppDatabase,
              $CategoryBudgetsTable,
              CategoryBudgetRow
            >,
          ),
          CategoryBudgetRow,
          PrefetchHooks Function()
        > {
  $$CategoryBudgetsTableTableManager(
    _$AppDatabase db,
    $CategoryBudgetsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoryBudgetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoryBudgetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoryBudgetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> category = const Value.absent(),
                Value<int> monthlyLimit = const Value.absent(),
                Value<bool> isFixedBill = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoryBudgetsCompanion(
                category: category,
                monthlyLimit: monthlyLimit,
                isFixedBill: isFixedBill,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String category,
                required int monthlyLimit,
                Value<bool> isFixedBill = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoryBudgetsCompanion.insert(
                category: category,
                monthlyLimit: monthlyLimit,
                isFixedBill: isFixedBill,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CategoryBudgetsTable, CategoryBudgetRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CategoryBudgetsTable,
                    CategoryBudgetRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CategoryBudgetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoryBudgetsTable,
      CategoryBudgetRow,
      $$CategoryBudgetsTableFilterComposer,
      $$CategoryBudgetsTableOrderingComposer,
      $$CategoryBudgetsTableAnnotationComposer,
      $$CategoryBudgetsTableCreateCompanionBuilder,
      $$CategoryBudgetsTableUpdateCompanionBuilder,
      (
        CategoryBudgetRow,
        BaseReferences<_$AppDatabase, $CategoryBudgetsTable, CategoryBudgetRow>,
      ),
      CategoryBudgetRow,
      PrefetchHooks Function()
    >;
typedef $$AppPreferencesTableCreateCompanionBuilder =
    AppPreferencesCompanion Function({
      Value<int> id,
      Value<int> monthlyBudget,
      Value<int> fixedBills,
      Value<bool> biometricLockEnabled,
      Value<bool> smsCaptureEnabled,
      Value<bool> notificationCaptureEnabled,
      Value<bool> onboardingCompleted,
      required String allowlistedSendersJson,
      required String allowlistedPackagesJson,
      Value<String> displayName,
      Value<String> email,
      Value<String?> photoUrl,
      Value<String> authProvider,
      Value<bool> isAuthenticated,
      Value<bool> storeRawText,
      Value<String?> passwordHash,
      Value<String?> pendingOtp,
      Value<bool> emailVerified,
      Value<String> budgetAlertPrefsJson,
    });
typedef $$AppPreferencesTableUpdateCompanionBuilder =
    AppPreferencesCompanion Function({
      Value<int> id,
      Value<int> monthlyBudget,
      Value<int> fixedBills,
      Value<bool> biometricLockEnabled,
      Value<bool> smsCaptureEnabled,
      Value<bool> notificationCaptureEnabled,
      Value<bool> onboardingCompleted,
      Value<String> allowlistedSendersJson,
      Value<String> allowlistedPackagesJson,
      Value<String> displayName,
      Value<String> email,
      Value<String?> photoUrl,
      Value<String> authProvider,
      Value<bool> isAuthenticated,
      Value<bool> storeRawText,
      Value<String?> passwordHash,
      Value<String?> pendingOtp,
      Value<bool> emailVerified,
      Value<String> budgetAlertPrefsJson,
    });

class $$AppPreferencesTableFilterComposer
    extends Composer<_$AppDatabase, $AppPreferencesTable> {
  $$AppPreferencesTableFilterComposer({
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

  ColumnFilters<int> get monthlyBudget => $composableBuilder(
    column: $table.monthlyBudget,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fixedBills => $composableBuilder(
    column: $table.fixedBills,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get biometricLockEnabled => $composableBuilder(
    column: $table.biometricLockEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get smsCaptureEnabled => $composableBuilder(
    column: $table.smsCaptureEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get notificationCaptureEnabled => $composableBuilder(
    column: $table.notificationCaptureEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get onboardingCompleted => $composableBuilder(
    column: $table.onboardingCompleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get allowlistedSendersJson => $composableBuilder(
    column: $table.allowlistedSendersJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get allowlistedPackagesJson => $composableBuilder(
    column: $table.allowlistedPackagesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoUrl => $composableBuilder(
    column: $table.photoUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authProvider => $composableBuilder(
    column: $table.authProvider,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isAuthenticated => $composableBuilder(
    column: $table.isAuthenticated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get storeRawText => $composableBuilder(
    column: $table.storeRawText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get passwordHash => $composableBuilder(
    column: $table.passwordHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pendingOtp => $composableBuilder(
    column: $table.pendingOtp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get emailVerified => $composableBuilder(
    column: $table.emailVerified,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get budgetAlertPrefsJson => $composableBuilder(
    column: $table.budgetAlertPrefsJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppPreferencesTableOrderingComposer
    extends Composer<_$AppDatabase, $AppPreferencesTable> {
  $$AppPreferencesTableOrderingComposer({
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

  ColumnOrderings<int> get monthlyBudget => $composableBuilder(
    column: $table.monthlyBudget,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fixedBills => $composableBuilder(
    column: $table.fixedBills,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get biometricLockEnabled => $composableBuilder(
    column: $table.biometricLockEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get smsCaptureEnabled => $composableBuilder(
    column: $table.smsCaptureEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get notificationCaptureEnabled => $composableBuilder(
    column: $table.notificationCaptureEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get onboardingCompleted => $composableBuilder(
    column: $table.onboardingCompleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get allowlistedSendersJson => $composableBuilder(
    column: $table.allowlistedSendersJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get allowlistedPackagesJson => $composableBuilder(
    column: $table.allowlistedPackagesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoUrl => $composableBuilder(
    column: $table.photoUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authProvider => $composableBuilder(
    column: $table.authProvider,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isAuthenticated => $composableBuilder(
    column: $table.isAuthenticated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get storeRawText => $composableBuilder(
    column: $table.storeRawText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get passwordHash => $composableBuilder(
    column: $table.passwordHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pendingOtp => $composableBuilder(
    column: $table.pendingOtp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get emailVerified => $composableBuilder(
    column: $table.emailVerified,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get budgetAlertPrefsJson => $composableBuilder(
    column: $table.budgetAlertPrefsJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppPreferencesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppPreferencesTable> {
  $$AppPreferencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get monthlyBudget => $composableBuilder(
    column: $table.monthlyBudget,
    builder: (column) => column,
  );

  GeneratedColumn<int> get fixedBills => $composableBuilder(
    column: $table.fixedBills,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get biometricLockEnabled => $composableBuilder(
    column: $table.biometricLockEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get smsCaptureEnabled => $composableBuilder(
    column: $table.smsCaptureEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get notificationCaptureEnabled => $composableBuilder(
    column: $table.notificationCaptureEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get onboardingCompleted => $composableBuilder(
    column: $table.onboardingCompleted,
    builder: (column) => column,
  );

  GeneratedColumn<String> get allowlistedSendersJson => $composableBuilder(
    column: $table.allowlistedSendersJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get allowlistedPackagesJson => $composableBuilder(
    column: $table.allowlistedPackagesJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get photoUrl =>
      $composableBuilder(column: $table.photoUrl, builder: (column) => column);

  GeneratedColumn<String> get authProvider => $composableBuilder(
    column: $table.authProvider,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isAuthenticated => $composableBuilder(
    column: $table.isAuthenticated,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get storeRawText => $composableBuilder(
    column: $table.storeRawText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get passwordHash => $composableBuilder(
    column: $table.passwordHash,
    builder: (column) => column,
  );

  GeneratedColumn<String> get pendingOtp => $composableBuilder(
    column: $table.pendingOtp,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get emailVerified => $composableBuilder(
    column: $table.emailVerified,
    builder: (column) => column,
  );

  GeneratedColumn<String> get budgetAlertPrefsJson => $composableBuilder(
    column: $table.budgetAlertPrefsJson,
    builder: (column) => column,
  );
}

class $$AppPreferencesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppPreferencesTable,
          AppPreferenceRow,
          $$AppPreferencesTableFilterComposer,
          $$AppPreferencesTableOrderingComposer,
          $$AppPreferencesTableAnnotationComposer,
          $$AppPreferencesTableCreateCompanionBuilder,
          $$AppPreferencesTableUpdateCompanionBuilder,
          (
            AppPreferenceRow,
            BaseReferences<
              _$AppDatabase,
              $AppPreferencesTable,
              AppPreferenceRow
            >,
          ),
          AppPreferenceRow,
          PrefetchHooks Function()
        > {
  $$AppPreferencesTableTableManager(
    _$AppDatabase db,
    $AppPreferencesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppPreferencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppPreferencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppPreferencesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> monthlyBudget = const Value.absent(),
                Value<int> fixedBills = const Value.absent(),
                Value<bool> biometricLockEnabled = const Value.absent(),
                Value<bool> smsCaptureEnabled = const Value.absent(),
                Value<bool> notificationCaptureEnabled = const Value.absent(),
                Value<bool> onboardingCompleted = const Value.absent(),
                Value<String> allowlistedSendersJson = const Value.absent(),
                Value<String> allowlistedPackagesJson = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<String> email = const Value.absent(),
                Value<String?> photoUrl = const Value.absent(),
                Value<String> authProvider = const Value.absent(),
                Value<bool> isAuthenticated = const Value.absent(),
                Value<bool> storeRawText = const Value.absent(),
                Value<String?> passwordHash = const Value.absent(),
                Value<String?> pendingOtp = const Value.absent(),
                Value<bool> emailVerified = const Value.absent(),
                Value<String> budgetAlertPrefsJson = const Value.absent(),
              }) => AppPreferencesCompanion(
                id: id,
                monthlyBudget: monthlyBudget,
                fixedBills: fixedBills,
                biometricLockEnabled: biometricLockEnabled,
                smsCaptureEnabled: smsCaptureEnabled,
                notificationCaptureEnabled: notificationCaptureEnabled,
                onboardingCompleted: onboardingCompleted,
                allowlistedSendersJson: allowlistedSendersJson,
                allowlistedPackagesJson: allowlistedPackagesJson,
                displayName: displayName,
                email: email,
                photoUrl: photoUrl,
                authProvider: authProvider,
                isAuthenticated: isAuthenticated,
                storeRawText: storeRawText,
                passwordHash: passwordHash,
                pendingOtp: pendingOtp,
                emailVerified: emailVerified,
                budgetAlertPrefsJson: budgetAlertPrefsJson,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> monthlyBudget = const Value.absent(),
                Value<int> fixedBills = const Value.absent(),
                Value<bool> biometricLockEnabled = const Value.absent(),
                Value<bool> smsCaptureEnabled = const Value.absent(),
                Value<bool> notificationCaptureEnabled = const Value.absent(),
                Value<bool> onboardingCompleted = const Value.absent(),
                required String allowlistedSendersJson,
                required String allowlistedPackagesJson,
                Value<String> displayName = const Value.absent(),
                Value<String> email = const Value.absent(),
                Value<String?> photoUrl = const Value.absent(),
                Value<String> authProvider = const Value.absent(),
                Value<bool> isAuthenticated = const Value.absent(),
                Value<bool> storeRawText = const Value.absent(),
                Value<String?> passwordHash = const Value.absent(),
                Value<String?> pendingOtp = const Value.absent(),
                Value<bool> emailVerified = const Value.absent(),
                Value<String> budgetAlertPrefsJson = const Value.absent(),
              }) => AppPreferencesCompanion.insert(
                id: id,
                monthlyBudget: monthlyBudget,
                fixedBills: fixedBills,
                biometricLockEnabled: biometricLockEnabled,
                smsCaptureEnabled: smsCaptureEnabled,
                notificationCaptureEnabled: notificationCaptureEnabled,
                onboardingCompleted: onboardingCompleted,
                allowlistedSendersJson: allowlistedSendersJson,
                allowlistedPackagesJson: allowlistedPackagesJson,
                displayName: displayName,
                email: email,
                photoUrl: photoUrl,
                authProvider: authProvider,
                isAuthenticated: isAuthenticated,
                storeRawText: storeRawText,
                passwordHash: passwordHash,
                pendingOtp: pendingOtp,
                emailVerified: emailVerified,
                budgetAlertPrefsJson: budgetAlertPrefsJson,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppPreferencesTable, AppPreferenceRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AppPreferencesTable,
                    AppPreferenceRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppPreferencesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppPreferencesTable,
      AppPreferenceRow,
      $$AppPreferencesTableFilterComposer,
      $$AppPreferencesTableOrderingComposer,
      $$AppPreferencesTableAnnotationComposer,
      $$AppPreferencesTableCreateCompanionBuilder,
      $$AppPreferencesTableUpdateCompanionBuilder,
      (
        AppPreferenceRow,
        BaseReferences<_$AppDatabase, $AppPreferencesTable, AppPreferenceRow>,
      ),
      AppPreferenceRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$TransactionsTableTableManager get transactions =>
      $$TransactionsTableTableManager(_db, _db.transactions);
  $$MerchantAliasesTableTableManager get merchantAliases =>
      $$MerchantAliasesTableTableManager(_db, _db.merchantAliases);
  $$CategoryBudgetsTableTableManager get categoryBudgets =>
      $$CategoryBudgetsTableTableManager(_db, _db.categoryBudgets);
  $$AppPreferencesTableTableManager get appPreferences =>
      $$AppPreferencesTableTableManager(_db, _db.appPreferences);
}
