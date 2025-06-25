class Branches {
  final String name;
  final String branchName;

  Branches({
    required this.name,
    required this.branchName,
  });

  factory Branches.fromJson(Map<String, dynamic> json) {
    return Branches(
      name: json['name'] ?? "",
      branchName: json['branch_name'] ?? "",
    );
  }

}