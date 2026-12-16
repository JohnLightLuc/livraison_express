/// Ne conserve que les chiffres de [input].
String phoneDigits(String input) => input.replaceAll(RegExp(r'\D'), '');
