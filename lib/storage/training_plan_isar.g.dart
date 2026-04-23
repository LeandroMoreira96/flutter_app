// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'training_plan_isar.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetTrainingPlanSnapshotCollection on Isar {
  IsarCollection<TrainingPlanSnapshot> get trainingPlanSnapshots =>
      this.collection();
}

const TrainingPlanSnapshotSchema = CollectionSchema(
  name: r'TrainingPlanSnapshot',
  id: -5695866531683252057,
  properties: {
    r'jsonPayload': PropertySchema(
      id: 0,
      name: r'jsonPayload',
      type: IsarType.string,
    )
  },
  estimateSize: _trainingPlanSnapshotEstimateSize,
  serialize: _trainingPlanSnapshotSerialize,
  deserialize: _trainingPlanSnapshotDeserialize,
  deserializeProp: _trainingPlanSnapshotDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {},
  embeddedSchemas: {},
  getId: _trainingPlanSnapshotGetId,
  getLinks: _trainingPlanSnapshotGetLinks,
  attach: _trainingPlanSnapshotAttach,
  version: '3.1.0+1',
);

int _trainingPlanSnapshotEstimateSize(
  TrainingPlanSnapshot object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.jsonPayload.length * 3;
  return bytesCount;
}

void _trainingPlanSnapshotSerialize(
  TrainingPlanSnapshot object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.jsonPayload);
}

TrainingPlanSnapshot _trainingPlanSnapshotDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = TrainingPlanSnapshot();
  object.id = id;
  object.jsonPayload = reader.readString(offsets[0]);
  return object;
}

P _trainingPlanSnapshotDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readString(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _trainingPlanSnapshotGetId(TrainingPlanSnapshot object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _trainingPlanSnapshotGetLinks(
    TrainingPlanSnapshot object) {
  return [];
}

void _trainingPlanSnapshotAttach(
    IsarCollection<dynamic> col, Id id, TrainingPlanSnapshot object) {
  object.id = id;
}

extension TrainingPlanSnapshotQueryWhereSort
    on QueryBuilder<TrainingPlanSnapshot, TrainingPlanSnapshot, QWhere> {
  QueryBuilder<TrainingPlanSnapshot, TrainingPlanSnapshot, QAfterWhere>
      anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension TrainingPlanSnapshotQueryWhere
    on QueryBuilder<TrainingPlanSnapshot, TrainingPlanSnapshot, QWhereClause> {
  QueryBuilder<TrainingPlanSnapshot, TrainingPlanSnapshot, QAfterWhereClause>
      idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<TrainingPlanSnapshot, TrainingPlanSnapshot, QAfterWhereClause>
      idNotEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<TrainingPlanSnapshot, TrainingPlanSnapshot, QAfterWhereClause>
      idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<TrainingPlanSnapshot, TrainingPlanSnapshot, QAfterWhereClause>
      idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<TrainingPlanSnapshot, TrainingPlanSnapshot, QAfterWhereClause>
      idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: lowerId,
        includeLower: includeLower,
        upper: upperId,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension TrainingPlanSnapshotQueryFilter on QueryBuilder<TrainingPlanSnapshot,
    TrainingPlanSnapshot, QFilterCondition> {
  QueryBuilder<TrainingPlanSnapshot, TrainingPlanSnapshot,
      QAfterFilterCondition> idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<TrainingPlanSnapshot, TrainingPlanSnapshot,
      QAfterFilterCondition> idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<TrainingPlanSnapshot, TrainingPlanSnapshot,
      QAfterFilterCondition> idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<TrainingPlanSnapshot, TrainingPlanSnapshot,
      QAfterFilterCondition> idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'id',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<TrainingPlanSnapshot, TrainingPlanSnapshot,
      QAfterFilterCondition> jsonPayloadEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'jsonPayload',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrainingPlanSnapshot, TrainingPlanSnapshot,
      QAfterFilterCondition> jsonPayloadGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'jsonPayload',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrainingPlanSnapshot, TrainingPlanSnapshot,
      QAfterFilterCondition> jsonPayloadLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'jsonPayload',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrainingPlanSnapshot, TrainingPlanSnapshot,
      QAfterFilterCondition> jsonPayloadBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'jsonPayload',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrainingPlanSnapshot, TrainingPlanSnapshot,
      QAfterFilterCondition> jsonPayloadStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'jsonPayload',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrainingPlanSnapshot, TrainingPlanSnapshot,
      QAfterFilterCondition> jsonPayloadEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'jsonPayload',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrainingPlanSnapshot, TrainingPlanSnapshot,
          QAfterFilterCondition>
      jsonPayloadContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'jsonPayload',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrainingPlanSnapshot, TrainingPlanSnapshot,
          QAfterFilterCondition>
      jsonPayloadMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'jsonPayload',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrainingPlanSnapshot, TrainingPlanSnapshot,
      QAfterFilterCondition> jsonPayloadIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'jsonPayload',
        value: '',
      ));
    });
  }

  QueryBuilder<TrainingPlanSnapshot, TrainingPlanSnapshot,
      QAfterFilterCondition> jsonPayloadIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'jsonPayload',
        value: '',
      ));
    });
  }
}

extension TrainingPlanSnapshotQueryObject on QueryBuilder<TrainingPlanSnapshot,
    TrainingPlanSnapshot, QFilterCondition> {}

extension TrainingPlanSnapshotQueryLinks on QueryBuilder<TrainingPlanSnapshot,
    TrainingPlanSnapshot, QFilterCondition> {}

extension TrainingPlanSnapshotQuerySortBy
    on QueryBuilder<TrainingPlanSnapshot, TrainingPlanSnapshot, QSortBy> {
  QueryBuilder<TrainingPlanSnapshot, TrainingPlanSnapshot, QAfterSortBy>
      sortByJsonPayload() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'jsonPayload', Sort.asc);
    });
  }

  QueryBuilder<TrainingPlanSnapshot, TrainingPlanSnapshot, QAfterSortBy>
      sortByJsonPayloadDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'jsonPayload', Sort.desc);
    });
  }
}

extension TrainingPlanSnapshotQuerySortThenBy
    on QueryBuilder<TrainingPlanSnapshot, TrainingPlanSnapshot, QSortThenBy> {
  QueryBuilder<TrainingPlanSnapshot, TrainingPlanSnapshot, QAfterSortBy>
      thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<TrainingPlanSnapshot, TrainingPlanSnapshot, QAfterSortBy>
      thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<TrainingPlanSnapshot, TrainingPlanSnapshot, QAfterSortBy>
      thenByJsonPayload() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'jsonPayload', Sort.asc);
    });
  }

  QueryBuilder<TrainingPlanSnapshot, TrainingPlanSnapshot, QAfterSortBy>
      thenByJsonPayloadDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'jsonPayload', Sort.desc);
    });
  }
}

extension TrainingPlanSnapshotQueryWhereDistinct
    on QueryBuilder<TrainingPlanSnapshot, TrainingPlanSnapshot, QDistinct> {
  QueryBuilder<TrainingPlanSnapshot, TrainingPlanSnapshot, QDistinct>
      distinctByJsonPayload({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'jsonPayload', caseSensitive: caseSensitive);
    });
  }
}

extension TrainingPlanSnapshotQueryProperty on QueryBuilder<
    TrainingPlanSnapshot, TrainingPlanSnapshot, QQueryProperty> {
  QueryBuilder<TrainingPlanSnapshot, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<TrainingPlanSnapshot, String, QQueryOperations>
      jsonPayloadProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'jsonPayload');
    });
  }
}
