// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'exercise_progress_entity.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetExerciseProgressEntityCollection on Isar {
  IsarCollection<ExerciseProgressEntity> get exerciseProgressEntitys =>
      this.collection();
}

const ExerciseProgressEntitySchema = CollectionSchema(
  name: r'ExerciseProgressEntity',
  id: 8577738506776806084,
  properties: {
    r'exerciseId': PropertySchema(
      id: 0,
      name: r'exerciseId',
      type: IsarType.string,
    ),
    r'lastWeightLifted': PropertySchema(
      id: 1,
      name: r'lastWeightLifted',
      type: IsarType.double,
    ),
    r'sessionsAtCurrentWeight': PropertySchema(
      id: 2,
      name: r'sessionsAtCurrentWeight',
      type: IsarType.long,
    ),
    r'uid': PropertySchema(
      id: 3,
      name: r'uid',
      type: IsarType.string,
    )
  },
  estimateSize: _exerciseProgressEntityEstimateSize,
  serialize: _exerciseProgressEntitySerialize,
  deserialize: _exerciseProgressEntityDeserialize,
  deserializeProp: _exerciseProgressEntityDeserializeProp,
  idName: r'id',
  indexes: {
    r'uid': IndexSchema(
      id: 8193695471701937315,
      name: r'uid',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'uid',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    ),
    r'exerciseId': IndexSchema(
      id: -5431545612219001672,
      name: r'exerciseId',
      unique: true,
      replace: true,
      properties: [
        IndexPropertySchema(
          name: r'exerciseId',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    )
  },
  links: {},
  embeddedSchemas: {},
  getId: _exerciseProgressEntityGetId,
  getLinks: _exerciseProgressEntityGetLinks,
  attach: _exerciseProgressEntityAttach,
  version: '3.1.0+1',
);

int _exerciseProgressEntityEstimateSize(
  ExerciseProgressEntity object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.exerciseId.length * 3;
  bytesCount += 3 + object.uid.length * 3;
  return bytesCount;
}

void _exerciseProgressEntitySerialize(
  ExerciseProgressEntity object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.exerciseId);
  writer.writeDouble(offsets[1], object.lastWeightLifted);
  writer.writeLong(offsets[2], object.sessionsAtCurrentWeight);
  writer.writeString(offsets[3], object.uid);
}

ExerciseProgressEntity _exerciseProgressEntityDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = ExerciseProgressEntity();
  object.exerciseId = reader.readString(offsets[0]);
  object.id = id;
  object.lastWeightLifted = reader.readDouble(offsets[1]);
  object.sessionsAtCurrentWeight = reader.readLong(offsets[2]);
  object.uid = reader.readString(offsets[3]);
  return object;
}

P _exerciseProgressEntityDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readString(offset)) as P;
    case 1:
      return (reader.readDouble(offset)) as P;
    case 2:
      return (reader.readLong(offset)) as P;
    case 3:
      return (reader.readString(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _exerciseProgressEntityGetId(ExerciseProgressEntity object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _exerciseProgressEntityGetLinks(
    ExerciseProgressEntity object) {
  return [];
}

void _exerciseProgressEntityAttach(
    IsarCollection<dynamic> col, Id id, ExerciseProgressEntity object) {
  object.id = id;
}

extension ExerciseProgressEntityByIndex
    on IsarCollection<ExerciseProgressEntity> {
  Future<ExerciseProgressEntity?> getByExerciseId(String exerciseId) {
    return getByIndex(r'exerciseId', [exerciseId]);
  }

  ExerciseProgressEntity? getByExerciseIdSync(String exerciseId) {
    return getByIndexSync(r'exerciseId', [exerciseId]);
  }

  Future<bool> deleteByExerciseId(String exerciseId) {
    return deleteByIndex(r'exerciseId', [exerciseId]);
  }

  bool deleteByExerciseIdSync(String exerciseId) {
    return deleteByIndexSync(r'exerciseId', [exerciseId]);
  }

  Future<List<ExerciseProgressEntity?>> getAllByExerciseId(
      List<String> exerciseIdValues) {
    final values = exerciseIdValues.map((e) => [e]).toList();
    return getAllByIndex(r'exerciseId', values);
  }

  List<ExerciseProgressEntity?> getAllByExerciseIdSync(
      List<String> exerciseIdValues) {
    final values = exerciseIdValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'exerciseId', values);
  }

  Future<int> deleteAllByExerciseId(List<String> exerciseIdValues) {
    final values = exerciseIdValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'exerciseId', values);
  }

  int deleteAllByExerciseIdSync(List<String> exerciseIdValues) {
    final values = exerciseIdValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'exerciseId', values);
  }

  Future<Id> putByExerciseId(ExerciseProgressEntity object) {
    return putByIndex(r'exerciseId', object);
  }

  Id putByExerciseIdSync(ExerciseProgressEntity object,
      {bool saveLinks = true}) {
    return putByIndexSync(r'exerciseId', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByExerciseId(List<ExerciseProgressEntity> objects) {
    return putAllByIndex(r'exerciseId', objects);
  }

  List<Id> putAllByExerciseIdSync(List<ExerciseProgressEntity> objects,
      {bool saveLinks = true}) {
    return putAllByIndexSync(r'exerciseId', objects, saveLinks: saveLinks);
  }
}

extension ExerciseProgressEntityQueryWhereSort
    on QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity, QWhere> {
  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity, QAfterWhere>
      anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension ExerciseProgressEntityQueryWhere on QueryBuilder<
    ExerciseProgressEntity, ExerciseProgressEntity, QWhereClause> {
  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity,
      QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity,
      QAfterWhereClause> idNotEqualTo(Id id) {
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

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity,
      QAfterWhereClause> idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity,
      QAfterWhereClause> idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity,
      QAfterWhereClause> idBetween(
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

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity,
      QAfterWhereClause> uidEqualTo(String uid) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'uid',
        value: [uid],
      ));
    });
  }

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity,
      QAfterWhereClause> uidNotEqualTo(String uid) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'uid',
              lower: [],
              upper: [uid],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'uid',
              lower: [uid],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'uid',
              lower: [uid],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'uid',
              lower: [],
              upper: [uid],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity,
      QAfterWhereClause> exerciseIdEqualTo(String exerciseId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'exerciseId',
        value: [exerciseId],
      ));
    });
  }

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity,
      QAfterWhereClause> exerciseIdNotEqualTo(String exerciseId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'exerciseId',
              lower: [],
              upper: [exerciseId],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'exerciseId',
              lower: [exerciseId],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'exerciseId',
              lower: [exerciseId],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'exerciseId',
              lower: [],
              upper: [exerciseId],
              includeUpper: false,
            ));
      }
    });
  }
}

extension ExerciseProgressEntityQueryFilter on QueryBuilder<
    ExerciseProgressEntity, ExerciseProgressEntity, QFilterCondition> {
  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity,
      QAfterFilterCondition> exerciseIdEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'exerciseId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity,
      QAfterFilterCondition> exerciseIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'exerciseId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity,
      QAfterFilterCondition> exerciseIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'exerciseId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity,
      QAfterFilterCondition> exerciseIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'exerciseId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity,
      QAfterFilterCondition> exerciseIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'exerciseId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity,
      QAfterFilterCondition> exerciseIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'exerciseId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity,
          QAfterFilterCondition>
      exerciseIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'exerciseId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity,
          QAfterFilterCondition>
      exerciseIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'exerciseId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity,
      QAfterFilterCondition> exerciseIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'exerciseId',
        value: '',
      ));
    });
  }

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity,
      QAfterFilterCondition> exerciseIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'exerciseId',
        value: '',
      ));
    });
  }

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity,
      QAfterFilterCondition> idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity,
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

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity,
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

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity,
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

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity,
      QAfterFilterCondition> lastWeightLiftedEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'lastWeightLifted',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity,
      QAfterFilterCondition> lastWeightLiftedGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'lastWeightLifted',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity,
      QAfterFilterCondition> lastWeightLiftedLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'lastWeightLifted',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity,
      QAfterFilterCondition> lastWeightLiftedBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'lastWeightLifted',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity,
      QAfterFilterCondition> sessionsAtCurrentWeightEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'sessionsAtCurrentWeight',
        value: value,
      ));
    });
  }

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity,
      QAfterFilterCondition> sessionsAtCurrentWeightGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'sessionsAtCurrentWeight',
        value: value,
      ));
    });
  }

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity,
      QAfterFilterCondition> sessionsAtCurrentWeightLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'sessionsAtCurrentWeight',
        value: value,
      ));
    });
  }

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity,
      QAfterFilterCondition> sessionsAtCurrentWeightBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'sessionsAtCurrentWeight',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity,
      QAfterFilterCondition> uidEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'uid',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity,
      QAfterFilterCondition> uidGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'uid',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity,
      QAfterFilterCondition> uidLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'uid',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity,
      QAfterFilterCondition> uidBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'uid',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity,
      QAfterFilterCondition> uidStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'uid',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity,
      QAfterFilterCondition> uidEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'uid',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity,
          QAfterFilterCondition>
      uidContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'uid',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity,
          QAfterFilterCondition>
      uidMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'uid',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity,
      QAfterFilterCondition> uidIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'uid',
        value: '',
      ));
    });
  }

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity,
      QAfterFilterCondition> uidIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'uid',
        value: '',
      ));
    });
  }
}

extension ExerciseProgressEntityQueryObject on QueryBuilder<
    ExerciseProgressEntity, ExerciseProgressEntity, QFilterCondition> {}

extension ExerciseProgressEntityQueryLinks on QueryBuilder<
    ExerciseProgressEntity, ExerciseProgressEntity, QFilterCondition> {}

extension ExerciseProgressEntityQuerySortBy
    on QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity, QSortBy> {
  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity, QAfterSortBy>
      sortByExerciseId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'exerciseId', Sort.asc);
    });
  }

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity, QAfterSortBy>
      sortByExerciseIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'exerciseId', Sort.desc);
    });
  }

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity, QAfterSortBy>
      sortByLastWeightLifted() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastWeightLifted', Sort.asc);
    });
  }

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity, QAfterSortBy>
      sortByLastWeightLiftedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastWeightLifted', Sort.desc);
    });
  }

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity, QAfterSortBy>
      sortBySessionsAtCurrentWeight() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sessionsAtCurrentWeight', Sort.asc);
    });
  }

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity, QAfterSortBy>
      sortBySessionsAtCurrentWeightDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sessionsAtCurrentWeight', Sort.desc);
    });
  }

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity, QAfterSortBy>
      sortByUid() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'uid', Sort.asc);
    });
  }

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity, QAfterSortBy>
      sortByUidDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'uid', Sort.desc);
    });
  }
}

extension ExerciseProgressEntityQuerySortThenBy on QueryBuilder<
    ExerciseProgressEntity, ExerciseProgressEntity, QSortThenBy> {
  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity, QAfterSortBy>
      thenByExerciseId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'exerciseId', Sort.asc);
    });
  }

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity, QAfterSortBy>
      thenByExerciseIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'exerciseId', Sort.desc);
    });
  }

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity, QAfterSortBy>
      thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity, QAfterSortBy>
      thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity, QAfterSortBy>
      thenByLastWeightLifted() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastWeightLifted', Sort.asc);
    });
  }

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity, QAfterSortBy>
      thenByLastWeightLiftedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastWeightLifted', Sort.desc);
    });
  }

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity, QAfterSortBy>
      thenBySessionsAtCurrentWeight() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sessionsAtCurrentWeight', Sort.asc);
    });
  }

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity, QAfterSortBy>
      thenBySessionsAtCurrentWeightDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sessionsAtCurrentWeight', Sort.desc);
    });
  }

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity, QAfterSortBy>
      thenByUid() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'uid', Sort.asc);
    });
  }

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity, QAfterSortBy>
      thenByUidDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'uid', Sort.desc);
    });
  }
}

extension ExerciseProgressEntityQueryWhereDistinct
    on QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity, QDistinct> {
  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity, QDistinct>
      distinctByExerciseId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'exerciseId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity, QDistinct>
      distinctByLastWeightLifted() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lastWeightLifted');
    });
  }

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity, QDistinct>
      distinctBySessionsAtCurrentWeight() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'sessionsAtCurrentWeight');
    });
  }

  QueryBuilder<ExerciseProgressEntity, ExerciseProgressEntity, QDistinct>
      distinctByUid({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'uid', caseSensitive: caseSensitive);
    });
  }
}

extension ExerciseProgressEntityQueryProperty on QueryBuilder<
    ExerciseProgressEntity, ExerciseProgressEntity, QQueryProperty> {
  QueryBuilder<ExerciseProgressEntity, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<ExerciseProgressEntity, String, QQueryOperations>
      exerciseIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'exerciseId');
    });
  }

  QueryBuilder<ExerciseProgressEntity, double, QQueryOperations>
      lastWeightLiftedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lastWeightLifted');
    });
  }

  QueryBuilder<ExerciseProgressEntity, int, QQueryOperations>
      sessionsAtCurrentWeightProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'sessionsAtCurrentWeight');
    });
  }

  QueryBuilder<ExerciseProgressEntity, String, QQueryOperations> uidProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'uid');
    });
  }
}
