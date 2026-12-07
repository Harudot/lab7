import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

enum City {
  erdenet('Эрдэнэт', 49.0333, 104.0833),
  darkhan('Дархан', 49.4867, 105.9228),
  ulaanbaatar('Улаанбаатар', 47.9189, 106.9176),
  murun('Хөвсгөл (Мөрөн)', 49.6342, 100.1625);

  const City(this.nameMn, this.latitude, this.longitude);
  final String nameMn;
  final double latitude;
  final double longitude;
}

class Weather {
  const Weather(
    this.temperature,
    this.icon,
    this.description,
    this.windKmh,
    this.localTime,
  );
  final double temperature;
  final String icon;
  final String description;
  final double windKmh;
  final DateTime localTime;

  factory Weather.fromJson(Map<String, dynamic> json) {
    final condition = json['weather'][0];
    // UTC суурьтай тооцвол Chrome ажиллаж буй төхөөрөмжийн бүс нөлөөлөхгүй.
    final time = DateTime.fromMillisecondsSinceEpoch(
      json['dt'] * 1000,
      isUtc: true,
    ).add(Duration(seconds: json['timezone']));
    return Weather(
      (json['main']['temp'] as num).toDouble(),
      condition['icon'],
      condition['description'],
      (json['wind']['speed'] as num) * 3.6,
      time,
    );
  }

  String get updatedAt {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final hour = localTime.hour.toString().padLeft(2, '0');
    final minute = localTime.minute.toString().padLeft(2, '0');
    return '${days[localTime.weekday - 1]} $hour:$minute';
  }
}

class WeatherError implements Exception {
  const WeatherError(this.message);
  final String message;
}

Future<Weather> fetchWeather(City city) async {
  const key = String.fromEnvironment('OPENWEATHER_API_KEY');
  if (key.isEmpty) {
    throw const WeatherError(
      'API түлхүүр оруулаагүй байна. YOUR_API_KEY хэсэгт өөрийн түлхүүрийг бичээд аппыг дахин ажиллуулна уу.\n\nflutter run -d chrome --dart-define=OPENWEATHER_API_KEY=YOUR_API_KEY',
    );
  }
  final uri = Uri.https('api.openweathermap.org', '/data/2.5/weather', {
    'lat': city.latitude.toString(),
    'lon': city.longitude.toString(),
    'units': 'metric',
    'appid': key,
  });
  try {
    final response = await http.get(uri).timeout(const Duration(seconds: 15));
    if (response.statusCode == 401) {
      throw const WeatherError(
        'OpenWeather түлхүүрийг хүлээж авсангүй (HTTP 401). Түлхүүр болон идэвхжилтийг шалгана уу.',
      );
    }
    if (response.statusCode == 403) {
      throw const WeatherError(
        'OpenWeather хандалтыг хориглолоо (HTTP 403). Дансныхаа API хандах эрхийг шалгана уу.',
      );
    }
    if (response.statusCode != 200) {
      throw WeatherError(
        'Цаг агаарын үйлчилгээ хүсэлтийг биелүүлж чадсангүй (HTTP ${response.statusCode}).',
      );
    }
    return Weather.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
  } on http.ClientException {
    throw const WeatherError(
      'Үйлчилгээнд холбогдож чадсангүй. Интернэт холболтоо шалгана уу.',
    );
  } on TimeoutException {
    throw const WeatherError(
      'Хариу хүлээх хугацаа дууслаа. Холболтоо шалгаад дахин оролдоно уу.',
    );
  }
}
