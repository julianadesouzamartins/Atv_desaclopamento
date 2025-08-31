import 'dart:math';

class NEOItem {
  final String id;
  final String name;
  final bool hazardous;
  final DateTime? closeApproachDate;
  final double? absMagnitudeH;
  final double? estDiameterMinM;
  final double? estDiameterMaxM;
  final double? velocityKmS;
  final double? missDistanceKm;

  NEOItem({
    required this.id,
    required this.name,
    required this.hazardous,
    this.closeApproachDate,
    this.absMagnitudeH,
    this.estDiameterMinM,
    this.estDiameterMaxM,
    this.velocityKmS,
    this.missDistanceKm,
  });

  factory NEOItem.fromFeedMap(Map<String, dynamic> m, {String? dateKey}) {
    final estDiameter = m['estimated_diameter']?['meters'] ?? {};
    double? diamMin = estDiameter['estimated_diameter_min'];
    double? diamMax = estDiameter['estimated_diameter_max'];

    DateTime? approachDate;
    double? vel;
    double? missKm;

    final closeApproachData = (m['close_approach_data'] as List?);
    if (closeApproachData != null && closeApproachData.isNotEmpty) {
      Map<String, dynamic>? chosen;
      if (dateKey != null) {
        chosen = closeApproachData.firstWhere(
          (e) => (e['close_approach_date'] as String?) == dateKey,
          orElse: () => null,
        );
      }
      chosen ??= closeApproachData.first;

      if (chosen != null) {
        final cad = chosen['close_approach_date_full'] as String?;
        if (cad != null) approachDate = DateTime.tryParse(cad);

        final rv = chosen['relative_velocity'];
        if (rv != null) {
          final velStr = rv['kilometers_per_second'] as String?;
          if (velStr != null) vel = double.tryParse(velStr);
        }

        final md = chosen['miss_distance'];
        if (md != null) {
          final missStr = md['kilometers'] as String?;
          if (missStr != null) missKm = double.tryParse(missStr);
        }
      }
    }

    return NEOItem(
      id: m['id'] as String,
      name: m['name'] as String,
      hazardous: m['is_potentially_hazardous_asteroid'] as bool,
      absMagnitudeH: m['absolute_magnitude_h'],
      estDiameterMinM: diamMin,
      estDiameterMaxM: diamMax,
      closeApproachDate: approachDate,
      velocityKmS: vel,
      missDistanceKm: missKm,
    );
  }

  factory NEOItem.fromLookup(Map<String, dynamic> m) {
    final estDiameter = m['estimated_diameter']?['meters'] ?? {};
    double? diamMin = estDiameter['estimated_diameter_min'];
    double? diamMax = estDiameter['estimated_diameter_max'];

    DateTime? approachDate;
    double? vel;
    double? missKm;

    final closeApproachData = (m['close_approach_data'] as List?);
    if (closeApproachData != null && closeApproachData.isNotEmpty) {
      // Para o lookup, vamos pegar a aproximação mais recente no tempo.
      closeApproachData.sort((a, b) {
        final ad = DateTime.tryParse(a['close_approach_date_full'] ?? '')
                ?.millisecondsSinceEpoch ??
            0;
        final bd = DateTime.tryParse(b['close_approach_date_full'] ?? '')
                ?.millisecondsSinceEpoch ??
            0;
        return bd.compareTo(ad); // Mais recente primeiro
      });
      final chosen = closeApproachData.first;

      final cad = chosen['close_approach_date_full'] as String?;
      if (cad != null) approachDate = DateTime.tryParse(cad);

      final rv = chosen['relative_velocity'];
      if (rv != null) {
        final velStr = rv['kilometers_per_second'] as String?;
        if (velStr != null) vel = double.tryParse(velStr);
      }

      final md = chosen['miss_distance'];
      if (md != null) {
        final missStr = md['kilometers'] as String?;
        if (missStr != null) missKm = double.tryParse(missStr);
      }
    }

    return NEOItem(
      id: m['id'] as String,
      name: m['name'] as String,
      hazardous: m['is_potentially_hazardous_asteroid'] as bool,
      absMagnitudeH: m['absolute_magnitude_h'],
      estDiameterMinM: diamMin,
      estDiameterMaxM: diamMax,
      closeApproachDate: approachDate,
      velocityKmS: vel,
      missDistanceKm: missKm,
    );
  }
}
