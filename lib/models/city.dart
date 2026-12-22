/// A preset city with coordinates used for sunrise/sunset calculation.
/// All preset cities are in India and use IST (UTC+5:30, no DST).
class City {
  const City({
    required this.name,
    required this.teluguName,
    required this.state,
    required this.latitude,
    required this.longitude,
    this.utcOffsetHours = 5.5,
    this.timeZoneId = 'Asia/Kolkata',
  });

  final String name;
  final String teluguName;
  final String state;
  final double latitude;
  final double longitude;

  /// Offset from UTC in hours. IST is +5.5 year-round.
  final double utcOffsetHours;
  final String timeZoneId;
}

const presetCities = <City>[
  City(
    name: 'Hyderabad',
    teluguName: 'హైదరాబాద్',
    state: 'Telangana',
    latitude: 17.3850,
    longitude: 78.4867,
  ),
  City(
    name: 'Vijayawada',
    teluguName: 'విజయవాడ',
    state: 'Andhra Pradesh',
    latitude: 16.5062,
    longitude: 80.6480,
  ),
  City(
    name: 'Visakhapatnam',
    teluguName: 'విశాఖపట్నం',
    state: 'Andhra Pradesh',
    latitude: 17.6868,
    longitude: 83.2185,
  ),
  City(
    name: 'Chennai',
    teluguName: 'చెన్నై',
    state: 'Tamil Nadu',
    latitude: 13.0827,
    longitude: 80.2707,
  ),
  City(
    name: 'Bengaluru',
    teluguName: 'బెంగళూరు',
    state: 'Karnataka',
    latitude: 12.9716,
    longitude: 77.5946,
  ),
  City(
    name: 'Mumbai',
    teluguName: 'ముంబై',
    state: 'Maharashtra',
    latitude: 19.0760,
    longitude: 72.8777,
  ),
  City(
    name: 'Delhi',
    teluguName: 'ఢిల్లీ',
    state: 'Delhi',
    latitude: 28.6139,
    longitude: 77.2090,
  ),
];
