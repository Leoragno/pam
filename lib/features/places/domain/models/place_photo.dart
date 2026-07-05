import 'package:equatable/equatable.dart';

class PlacePhoto extends Equatable {
  const PlacePhoto({
    required this.url,
    this.attribution,
  });

  final String url;
  final String? attribution;

  @override
  List<Object?> get props => [url, attribution];
}
