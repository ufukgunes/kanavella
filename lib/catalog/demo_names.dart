import '../domain/thread.dart';

/// Demo renk adlarının çevirisi. Kataloğun kendisi (ve yedekler) İngilizce adı saklar; kullanıcı
/// listesinden gelen iplik adlarına dokunulmaz.
const _words = <String, Map<String, String>>{
  'Neutral': {'tr': 'Nötr', 'de': 'Neutral', 'es': 'Neutro', 'pt': 'Neutro'},
  'Skin': {'tr': 'Ten', 'de': 'Hautton', 'es': 'Piel', 'pt': 'Pele'},
  'Brown': {'tr': 'Kahverengi', 'de': 'Braun', 'es': 'Marrón', 'pt': 'Castanho'},
  'Muted': {'tr': 'Soluk', 'de': 'Gedämpft', 'es': 'Apagado', 'pt': 'Esbatido'},
  'Warm gray': {'tr': 'Sıcak gri', 'de': 'Warmgrau', 'es': 'Gris cálido', 'pt': 'Cinzento quente'},
  'Cool gray': {'tr': 'Soğuk gri', 'de': 'Kaltgrau', 'es': 'Gris frío', 'pt': 'Cinzento frio'},
  'Blush': {'tr': 'Pudra', 'de': 'Puder', 'es': 'Rubor', 'pt': 'Blush'},
  'Red': {'tr': 'Kırmızı', 'de': 'Rot', 'es': 'Rojo', 'pt': 'Vermelho'},
  'Coral': {'tr': 'Mercan', 'de': 'Koralle', 'es': 'Coral', 'pt': 'Coral'},
  'Orange': {'tr': 'Turuncu', 'de': 'Orange', 'es': 'Naranja', 'pt': 'Laranja'},
  'Amber': {'tr': 'Kehribar', 'de': 'Bernstein', 'es': 'Ámbar', 'pt': 'Âmbar'},
  'Yellow': {'tr': 'Sarı', 'de': 'Gelb', 'es': 'Amarillo', 'pt': 'Amarelo'},
  'Lime': {'tr': 'Misket limonu', 'de': 'Limette', 'es': 'Lima', 'pt': 'Lima'},
  'Leaf': {'tr': 'Yaprak', 'de': 'Blattgrün', 'es': 'Hoja', 'pt': 'Folha'},
  'Green': {'tr': 'Yeşil', 'de': 'Grün', 'es': 'Verde', 'pt': 'Verde'},
  'Jade': {'tr': 'Yeşim', 'de': 'Jade', 'es': 'Jade', 'pt': 'Jade'},
  'Teal': {'tr': 'Petrol', 'de': 'Petrol', 'es': 'Petróleo', 'pt': 'Petróleo'},
  'Aqua': {'tr': 'Su yeşili', 'de': 'Aqua', 'es': 'Aguamarina', 'pt': 'Água-marinha'},
  'Sky': {'tr': 'Gök mavisi', 'de': 'Himmelblau', 'es': 'Celeste', 'pt': 'Azul-celeste'},
  'Blue': {'tr': 'Mavi', 'de': 'Blau', 'es': 'Azul', 'pt': 'Azul'},
  'Cobalt': {'tr': 'Kobalt', 'de': 'Kobalt', 'es': 'Cobalto', 'pt': 'Cobalto'},
  'Indigo': {'tr': 'Çivit', 'de': 'Indigo', 'es': 'Índigo', 'pt': 'Índigo'},
  'Violet': {'tr': 'Menekşe', 'de': 'Violett', 'es': 'Violeta', 'pt': 'Violeta'},
  'Purple': {'tr': 'Mor', 'de': 'Lila', 'es': 'Púrpura', 'pt': 'Púrpura'},
  'Orchid': {'tr': 'Orkide', 'de': 'Orchidee', 'es': 'Orquídea', 'pt': 'Orquídea'},
  'Magenta': {'tr': 'Macenta', 'de': 'Magenta', 'es': 'Magenta', 'pt': 'Magenta'},
  'Rose': {'tr': 'Gül', 'de': 'Rosé', 'es': 'Rosa', 'pt': 'Rosa'},
};

final _pattern = RegExp(r'^(Soft )?(.+?) (\d+)$');

/// Arayüz ve PDF'te görünecek iplik adı.
String threadName(ThreadColor t, String lang) {
  if (!t.isDemo || lang == 'en') return t.name;
  final m = _pattern.firstMatch(t.name);
  final word = _words[m?[2]]?[lang];
  if (m == null || word == null) return t.name;
  if (m[1] == null) return '$word ${m[3]}';
  return switch (lang) {
    'tr' => 'Mat ${word[0] == 'İ' ? 'i' : word[0].toLowerCase()}${word.substring(1)} ${m[3]}',
    'de' => '$word matt ${m[3]}',
    _ => '$word suave ${m[3]}',
  };
}
