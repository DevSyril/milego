final _vowel = RegExp('^[aeiouàâäéèêëîïôöùûüœæ]', caseSensitive: false);

/// "de Loisirs", "d'Alimentation". An h stays whole: nothing in a name tells
/// whether it is silent.
String ofName(String name) => _vowel.hasMatch(name) ? "d'$name" : 'de $name';
