import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

Future<List<LatLng>> fetchRoute(LatLng start, LatLng end) async {
  final url =
      'https://router.project-osrm.org/route/v1/driving/${start.longitude},${start.latitude};${end.longitude},${end.latitude}?overview=full&geometries=geojson';

  final response = await http.get(Uri.parse(url));

  if (response.statusCode == 200) {
    final data = json.decode(response.body);
    final List coords =
        data['routes'][0]['geometry']['coordinates'] as List<dynamic>;

    return coords
        .map((c) => LatLng(c[1] as double, c[0] as double))
        .toList();
  } else {
    throw Exception('Failed to fetch route');
  }
}
