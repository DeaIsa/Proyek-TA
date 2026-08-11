void main() {
  List<dynamic> detailResp = [{'alokasiid': 'a', 'nominal': 100}];
  try {
    final detail = detailResp.firstWhere(
      (d) => d['alokasiid'] == 'b', 
      orElse: () => null
    );
    print('Found: $detail');
  } catch (e) {
    print('Error: $e');
  }
}
