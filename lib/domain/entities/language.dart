import 'package:equatable/equatable.dart';

class Language extends Equatable {
  final int id;
  final String name;
  final String code;
  final String flag;

  const Language({
    required this.id,
    required this.name,
    required this.code,
    required this.flag,
  });

  @override
  List<Object?> get props => [id, name, code, flag];
}