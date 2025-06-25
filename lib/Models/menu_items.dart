class MenuItems {
  final int id;
  final String name;
  final String displayName;
  final int type;
  final int? parentID;
  final String? icon;
  final List<MenuItems>? children;
  final bool? isEnabled;

  MenuItems(
      {required this.id,
        required this.name,
        required this.displayName,
        required this.type,
        this.parentID,
        this.isEnabled,
        this.icon,
        this.children});

  factory MenuItems.fromJson(Map<String, dynamic> json) {
    List<MenuItems> localItems = [];
    if (json["services"] != null) {
      for (var itemJson in json["services"]) {
        final item = MenuItems.fromJson(itemJson);
        localItems.add(item);
      }
    }
    return MenuItems(
        id: json['id'],
        name: json['name'],
        displayName: json['displayname'],
        type: json['type'],
        parentID: json['parentid'],
        icon: json['icon'],
        children: localItems,
        isEnabled: json['is_enabled'] != null ? json['is_enabled'] == 1 : true);
  }
}
