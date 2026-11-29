/// Converte o código do país (ex.: "US") em um texto amigável com bandeira
/// e nome (ex.: "🇺🇸 Estados Unidos").
class CountryHelper {
  static const String unknownLabel = 'Unknown';

  static const Map<String, String> _names = {
    'BR': 'Brasil',
    'US': 'Estados Unidos',
    'PT': 'Portugal',
    'AR': 'Argentina',
    'UY': 'Uruguai',
    'PY': 'Paraguai',
    'CL': 'Chile',
    'CO': 'Colômbia',
    'PE': 'Peru',
    'BO': 'Bolívia',
    'VE': 'Venezuela',
    'EC': 'Equador',
    'MX': 'México',
    'CA': 'Canadá',
    'GB': 'Reino Unido',
    'IE': 'Irlanda',
    'FR': 'França',
    'DE': 'Alemanha',
    'IT': 'Itália',
    'ES': 'Espanha',
    'NL': 'Países Baixos',
    'JP': 'Japão',
    'CN': 'China',
    'KR': 'Coreia do Sul',
    'IN': 'Índia',
    'AU': 'Austrália',
    'AO': 'Angola',
    'MZ': 'Moçambique',
  };

  /// Aceita apenas códigos de duas letras. Qualquer outra coisa (vazio,
  /// "Unknown", texto de erro) é tratada como país não encontrado.
  static bool _isValid(String? code) {
    return RegExp(r'^[A-Za-z]{2}$').hasMatch(code?.trim() ?? '');
  }

  /// Cada letra A-Z vira o "símbolo regional" Unicode correspondente;
  /// duas delas juntas formam o emoji da bandeira.
  static String flag(String code) {
    const int offset = 0x1F1E6 - 0x41; // 0x41 é a letra 'A'
    return String.fromCharCodes(code.codeUnits.map((unit) => unit + offset));
  }

  /// Ex.: 'US' -> '🇺🇸 Estados Unidos'. Código fora do mapa mostra a bandeira
  /// com o próprio código. Código inválido devolve [unknownLabel].
  static String format(String? code) {
    if (!_isValid(code)) return unknownLabel;
    final String normalized = code!.trim().toUpperCase();
    return '${flag(normalized)} ${_names[normalized] ?? normalized}';
  }
}
