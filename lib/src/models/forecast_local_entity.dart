import 'forecast_model.dart';

class ForecastLocalEntity {
  final int? id;
  final String cityName;
  final String date;
  final String weekday;
  final int max;
  final int min;
  final int humidity;
  final double cloudiness;
  final double rain;
  final int rainProbability;
  final String windSpeedy;
  final String sunrise;
  final String sunset;
  final String moonPhase;
  final String description;
  final String condition;
  final String updatedAt;

  ForecastLocalEntity({
    this.id,
    required this.cityName,
    required this.date,
    required this.weekday,
    required this.max,
    required this.min,
    required this.humidity,
    required this.cloudiness,
    required this.rain,
    required this.rainProbability,
    required this.windSpeedy,
    required this.sunrise,
    required this.sunset,
    required this.moonPhase,
    required this.description,
    required this.condition,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'city_name': cityName,
      'date': date,
      'weekday': weekday,
      'max': max,
      'min': min,
      'humidity': humidity,
      'cloudiness': cloudiness,
      'rain': rain,
      'rain_probability': rainProbability,
      'wind_speedy': windSpeedy,
      'sunrise': sunrise,
      'sunset': sunset,
      'moon_phase': moonPhase,
      'description': description,
      'condition': condition,
      'updated_at': updatedAt,
    };
  }

  factory ForecastLocalEntity.fromMap(Map<String, dynamic> map) {
    return ForecastLocalEntity(
      id: map['id'] as int?,
      cityName: map['city_name'] as String,
      date: map['date'] as String,
      weekday: map['weekday'] as String,
      max: map['max'] as int,
      min: map['min'] as int,
      humidity: map['humidity'] as int,
      cloudiness: (map['cloudiness'] as num).toDouble(),
      rain: (map['rain'] as num).toDouble(),
      rainProbability: map['rain_probability'] as int,
      windSpeedy: map['wind_speedy'] as String,
      sunrise: map['sunrise'] as String,
      sunset: map['sunset'] as String,
      moonPhase: map['moon_phase'] as String,
      description: map['description'] as String,
      condition: map['condition'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }

  ForecastModel toModel() {
    return ForecastModel(
      date: date,
      weekday: weekday,
      max: max,
      min: min,
      humidity: humidity,
      cloudiness: cloudiness,
      rain: rain,
      rainProbability: rainProbability,
      windSpeedy: windSpeedy,
      sunrise: sunrise,
      sunset: sunset,
      moonPhase: moonPhase,
      description: description,
      condition: condition,
    );
  }

  factory ForecastLocalEntity.fromModel(
    ForecastModel model,
    String cityName,
    String updatedAt,
  ) {
    return ForecastLocalEntity(
      cityName: cityName,
      date: model.date,
      weekday: model.weekday,
      max: model.max,
      min: model.min,
      humidity: model.humidity,
      cloudiness: model.cloudiness,
      rain: model.rain,
      rainProbability: model.rainProbability,
      windSpeedy: model.windSpeedy,
      sunrise: model.sunrise,
      sunset: model.sunset,
      moonPhase: model.moonPhase,
      description: model.description,
      condition: model.condition,
      updatedAt: updatedAt,
    );
  }
}
