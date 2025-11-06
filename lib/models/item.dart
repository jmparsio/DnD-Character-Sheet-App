enum Unit {
  cp, // copper
  sp, // silver
  ep, // electrum
  gp, // gold
  pp, // platinum
}

class Item {
  Item({
    required this.name,
    required this.description,
    required this.unit,
    required this.value,
    required this.weight,
    this.quantity = 1,
  });

  final String name;
  final String description;
  int quantity;
  final Unit unit;
  final int value;
  final int weight;

  factory Item.fromJson(Map<String, dynamic> json) {
    try {
      return Item(
        name: json['name'],
        description: json['desc'].join('\n'),
        unit: Unit.values
            .firstWhere((e) => e.toString() == 'Unit.${json['cost']['unit']}'),
        value: json['cost']['quantity'] ?? 0,
        weight: json['weight'] ?? 0,
        quantity: json['quantity'] ?? 1,
      );
    } catch (e) {
      print(json['name']);
      rethrow;
    }
  }

  factory Item.fromMap(Map<String, dynamic> map) {
    return Item(
      name: map['name'],
      description: map['description'],
      quantity: map['quantity'],
      unit: Unit.values[map['unit']],
      value: map['value'],
      weight: map['weight'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'quantity': quantity,
      'unit': unit.index,
      'value': value,
      'weight': weight
    };
  }
}
