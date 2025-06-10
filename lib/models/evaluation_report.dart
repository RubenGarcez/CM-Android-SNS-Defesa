class EvaluationReport{
  int id;
  int avaliacao;
  DateTime dateTime;
  String notas;
  int hospitalId;

  EvaluationReport({required this.id, required this.avaliacao, required this.dateTime, required this.notas, required this.hospitalId});

  Map<String, dynamic> toDb(){
    return {
      'id': id,
      'hospitalId': hospitalId,
      'avaliacao': avaliacao,
      'dateTime': dateTime.toIso8601String(),
      'notas': notas,
    };
  }

  factory EvaluationReport.fromDB(Map<String, dynamic> map) {
    return EvaluationReport(
      id: (map['id'] is int) ? map['id']
          : int.tryParse(map['id']?.toString() ?? '') ?? 0,
      hospitalId:
      (map['hospitalId'] is int) ? map['hospitalId']
          : int.tryParse(map['hospitalId']?.toString() ?? '') ?? 0,
      avaliacao:
      (map['avaliacao'] is int) ? map['avaliacao'] : 0,
      notas: (map['notas'] is String) ? map['notas'] : "",
      dateTime: (map['dateTime'] is DateTime) ? map['dateTime'] : DateTime.parse(map['dateTime'])

    );
  }
}