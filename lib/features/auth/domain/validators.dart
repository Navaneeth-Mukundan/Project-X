final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

bool isValidEmail(String s) => _email.hasMatch(s.trim());

const minPasswordLength = 8;

enum PasswordStrength { tooShort, okay, strong }

PasswordStrength passwordStrength(String p) {
  if (p.length < minPasswordLength) return PasswordStrength.tooShort;
  var kinds = 0;
  if (RegExp('[a-z]').hasMatch(p)) kinds++;
  if (RegExp('[A-Z]').hasMatch(p)) kinds++;
  if (RegExp('[0-9]').hasMatch(p)) kinds++;
  if (RegExp(r'[^A-Za-z0-9]').hasMatch(p)) kinds++;
  return (kinds >= 3 && p.length >= 10) ? PasswordStrength.strong : PasswordStrength.okay;
}

String strengthHint(String p) => switch (passwordStrength(p)) {
      PasswordStrength.tooShort => 'At least $minPasswordLength characters (${p.length} so far)',
      PasswordStrength.okay => 'Okay. Mixing letters, numbers and symbols makes it stronger.',
      PasswordStrength.strong => 'Strong',
    };
