/// Shortens the home folder to ~.
String displayPath(String path) =>
    path.replaceFirst(RegExp('^/Users/[^/]+'), '~');

/// Turns a title into a file name: "Mağaza görselleri" -> "magaza-gorselleri".
String fileSlug(String title) {
  const letters = {'ç': 'c', 'ğ': 'g', 'ı': 'i', 'ö': 'o', 'ş': 's', 'ü': 'u'};
  return title
      .replaceAll('İ', 'i')
      .replaceAll('I', 'i')
      .toLowerCase()
      .split('')
      .map((letter) => letters[letter] ?? letter)
      .join()
      .replaceAll(RegExp('[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
}
