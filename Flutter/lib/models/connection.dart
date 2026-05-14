class Connection {
  final String id;
  final String startComponentId;
  final String endComponentId;
  final double lineWidth;
  final String lineColor;

  Connection({
    required this.id,
    required this.startComponentId,
    required this.endComponentId,
    this.lineWidth = 2.0,
    this.lineColor = '#000000',
  });

  Connection.fromJson(Map<String, dynamic> json)
      : id = json['id'] as String,
        startComponentId = json['start'] as String,
        endComponentId = json['end'] as String,
        lineWidth = (json['lineWidth'] as num?)?.toDouble() ?? 2.0,
        lineColor = json['lineColor'] as String? ?? '#000000';

  Map<String, dynamic> toJson() => {
        'id': id,
        'start': startComponentId,
        'end': endComponentId,
        'lineWidth': lineWidth,
        'lineColor': lineColor,
      };

  Connection copyWith({
    String? id,
    String? startComponentId,
    String? endComponentId,
    double? lineWidth,
    String? lineColor,
  }) {
    return Connection(
      id: id ?? this.id,
      startComponentId: startComponentId ?? this.startComponentId,
      endComponentId: endComponentId ?? this.endComponentId,
      lineWidth: lineWidth ?? this.lineWidth,
      lineColor: lineColor ?? this.lineColor,
    );
  }
}
