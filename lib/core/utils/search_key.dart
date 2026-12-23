/// Lowercases [text] and treats i, ı, I and İ as the same letter.
String searchKey(String text) => text
    .replaceAll('İ', 'i')
    .replaceAll('I', 'i')
    .toLowerCase()
    .replaceAll('ı', 'i')
    .trim();
