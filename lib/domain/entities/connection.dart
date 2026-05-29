class Connection {
  final int id;
  final int startComponentId;
  final int endComponentId;

  const Connection({
    required this.id,
    required this.startComponentId,
    required this.endComponentId,
  });

  Connection copyWith({
    int? id,
    int? startComponentId,
    int? endComponentId,
  }) {
    return Connection(
      id: id ?? this.id,
      startComponentId: startComponentId ?? this.startComponentId,
      endComponentId: endComponentId ?? this.endComponentId,
    );
  }
}
