class HadithsModel {
  final String name;
  final String slug;
  final int total;

  HadithsModel({required this.name, required this.slug, required this.total});
}

class HadithsDetailsModel {
  int? number;
  String? arab;

  HadithsDetailsModel({this.number, this.arab});

  HadithsDetailsModel.fromJson(Map<String, dynamic> json) {
    number = json['number'];
    arab = json['arab'];
  }
}
