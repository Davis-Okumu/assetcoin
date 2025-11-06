extension StringExtensions on String {
  bool get isEmail {
    final regex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    return regex.hasMatch(this);
  }

  bool get isPhone {
    final regex = RegExp(r'^\+?[0-9]{7,15}$');
    return regex.hasMatch(this);
  }
}

extension IntExtensions on int {
  String get formatted => this.toString().replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
    (match) => '${match[1]},',
  );
}
