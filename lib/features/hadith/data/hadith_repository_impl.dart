import 'package:dartz/dartz.dart';
import 'package:qurb/core/error/failure.dart';
import 'package:qurb/core/native/native_call.dart';
import 'package:qurb/features/hadith/data/hadith_data_source.dart';
import 'package:qurb/features/hadith/domain/hadith.dart';
import 'package:qurb/features/hadith/domain/hadith_repository.dart';

class HadithRepositoryImpl implements HadithRepository {
  const HadithRepositoryImpl(this._source);

  final HadithDataSource _source;

  @override
  Stream<void> get requests => _source.requests;

  @override
  Future<Either<Failure, Hadith?>> takeRequest() => guardNative(() async {
    final map = await _source.takeRequest();
    if (map == null) return null;
    return Hadith(
      text: map['text']!,
      attribution: map['attribution']!,
      grade: map['grade']!,
      withSource: map['withSource']!,
    );
  });

  @override
  Future<Either<Failure, Unit>> share(String text) => guardNative(() async {
    await _source.share(text);
    return unit;
  });
}
