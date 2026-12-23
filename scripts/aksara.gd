extends RefCounted
# Data aksara Jawa (Nglegena / Hanacaraka), kamus sabda, dan pembuka aksara bertahap.

const SYLLABLES := ["ha", "na", "ca", "ra", "ka",
    "da", "ta", "sa", "wa", "la",
    "pa", "dha", "ja", "ya", "nya",
    "ma", "ga", "ba", "tha", "nga"]

# Codepoint Unicode blok Javanese (U+A980..U+A9DF)
const CODEPOINTS := [0xA9B2, 0xA9A4, 0xA995, 0xA9AB, 0xA98F,
    0xA9A2, 0xA9A0, 0xA9B1, 0xA9AE, 0xA9AD,
    0xA9A5, 0xA99D, 0xA997, 0xA9AA, 0xA99A,
    0xA9A9, 0xA992, 0xA9A7, 0xA99B, 0xA994]

# Tiap tahap = 5 aksara (satu baris Hanacaraka)
const GROUP_NAMES := ["Hanacaraka", "Datasawala", "Padhajayanya", "Magabathanga"]

# Pemilik eksklusif tiap Sabda Pusaka (1 jurus puncak hanya dapat dirapal oleh tokoh pemiliknya)
const PUSAKA_OWNER := {
    "hanacaraka": "Aji Saka",
    "datasawala": "Sembada",
    "padhajayanya": "Dora",
    "magabathanga": "Dora & Sembada",
}

const KIND_NAMES := {"serang": "Serang", "lindung": "Lindung", "pulih": "Pulih", "pusaka": "Sabda Pusaka"}

# Pengali daya berdasarkan jumlah aksara dalam kata
const LENGTH_MULT := {2: 1.0, 3: 1.5, 4: 2.0, 5: 3.0}
const LINDUNG_MULT := 2.5
const PULIH_MULT := 2.5
const NAGARA_BASE_SHIELD := 40.0
const KARANA_BASE_HEAL := 40.0
const SHIELD_THORNS_DMG := 2
# Daya dasar Sabda Pusaka (seragam 1.0x -> 110 DMG AOE)
const PUSAKA_BASE_POWER := 109.52

# 17 Sabda Utama (wajib dikuasai bertahap); 18 kata lain di WORDS aktif sebagai Sabda Rahasia temuan manual
const CORE_WORDS := [
    # Tahap 1 (6 kata inti Tutorial)
    "rana", "caraka", "cara", "hana", "karana", "hanacaraka",
    # Tahap 2 (+4 kata inti termasuk Sabda Pusaka Sembada)
    "saka", "tata", "rasa", "datasawala",
    # Tahap 3 (+3 kata inti)
    "jaya", "pada", "nyawa",
    # Tahap 4 (+4 kata puncak)
    "jayabaya", "nagara", "raga", "magabathanga",
]

const CORE_WORDS_BY_TAHAP := {
    1: ["rana", "caraka", "cara", "hana", "karana", "hanacaraka"],
    2: ["saka", "tata", "rasa", "datasawala"],
    3: ["jaya", "pada", "nyawa"],
    4: ["jayabaya", "nagara", "raga", "magabathanga"],
}

# k = jenis efek, arti = makna kata
const WORDS := {
    # --- Tahap 1: ha na ca ra ka
    "rana": {"k": "serang", "arti": "medan perang"},
    "kara": {"k": "serang", "arti": "tangan"},
    "caraka": {"k": "serang", "arti": "utusan"},
    "cara": {"k": "lindung", "arti": "tata cara"},
    "raka": {"k": "lindung", "arti": "kakak, pelindung"},
    "nara": {"k": "lindung", "arti": "manusia"},
    "hana": {"k": "pulih", "arti": "ada, hidup"},
    "karana": {"k": "pulih", "arti": "sebab, anugerah"},
    # --- Tahap 2: da ta sa wa la
    "saka": {"k": "serang", "arti": "tombak; tahun Saka"},
    "kala": {"k": "serang", "arti": "waktu; Batara Kala"},
    "lara": {"k": "serang", "arti": "derita, luka"},
    "tata": {"k": "lindung", "arti": "tertib"},
    "wana": {"k": "lindung", "arti": "hutan"},
    "dana": {"k": "pulih", "arti": "pemberian"},
    "rasa": {"k": "pulih", "arti": "rasa, jiwa"},
    # --- Tahap 3: pa dha ja ya nya
    "jaya": {"k": "serang", "arti": "kemenangan"},
    "daya": {"k": "serang", "arti": "kekuatan"},
    "nyala": {"k": "serang", "arti": "api yang berkobar"},
    "pada": {"k": "lindung", "arti": "setara"},
    "nyata": {"k": "lindung", "arti": "kenyataan"},
    "nyawa": {"k": "pulih", "arti": "jiwa"},
    # --- Tahap 4: ma ga ba tha nga
    "naga": {"k": "serang", "arti": "ular raksasa"},
    "bala": {"k": "serang", "arti": "pasukan"},
    "baya": {"k": "serang", "arti": "bahaya"},
    "gada": {"k": "serang", "arti": "senjata gada"},
    "jayabaya": {"k": "serang", "arti": "raja pembawa ramalan"},
    "bata": {"k": "lindung", "arti": "tembok"},
    "paga": {"k": "lindung", "arti": "pagar"},
    "nagara": {"k": "lindung", "arti": "negeri"},
    "raga": {"k": "pulih", "arti": "tubuh, jiwa raga"},
    "laba": {"k": "pulih", "arti": "berkah, keuntungan"},
    # --- Sabda Pusaka
    "hanacaraka": {"k": "pusaka", "arti": "ada utusan — sabda pusaka pertama"},
    "datasawala": {"k": "pusaka", "arti": "saling berselisih — sabda pusaka kedua (Sembada)"},
    "padhajayanya": {"k": "pusaka", "arti": "sama-sama sakti — sabda pusaka ketiga"},
    "magabathanga": {"k": "pusaka", "arti": "sama-sama gugur — sabda pusaka keempat"},
}

static var _parse_cache: Dictionary = {}
static var _word_needs_cache: Dictionary = {}

static func glyph(syl: String) -> String:
    var i := SYLLABLES.find(syl)
    if i < 0:
        return "?"
    return String.chr(CODEPOINTS[i])

static func syllables_upto(tahap: int) -> Array:
    return SYLLABLES.slice(0, tahap * 5)

# Memecah kata latin menjadi suku aksara (cached). Mengembalikan [] bila gagal.
static func parse(w: String) -> Array:
    if _parse_cache.has(w):
        return _parse_cache[w]
    var out := []
    var i := 0
    while i < w.length():
        var found := false
        for L in [3, 2]:
            if i + L <= w.length() and SYLLABLES.has(w.substr(i, L)):
                out.append(w.substr(i, L))
                i += L
                found = true
                break
        if not found:
            _parse_cache[w] = []
            return []
    _parse_cache[w] = out
    return out

# Mengembalikan Dictionary {syllable: count} untuk suatu kata (cached).
static func word_needs(w: String) -> Dictionary:
    if _word_needs_cache.has(w):
        return _word_needs_cache[w]
    var need := {}
    for s in parse(w):
        need[s] = need.get(s, 0) + 1
    _word_needs_cache[w] = need
    return need

# Daya dasar kata sebelum dikalikan afinitas karakter
static func base_power(w: String) -> float:
    if not WORDS.has(w):
        return 0.0
    var info: Dictionary = WORDS[w]
    if String(info["k"]) == "pusaka":
        return PUSAKA_BASE_POWER
    if w == "karana":
        return KARANA_BASE_HEAL
    var n: int = parse(w).size()
    var mult: float = LENGTH_MULT.get(n, 1.0)
    var base := float(n) * 6.0 * mult
    if String(info["k"]) == "pulih":
        base *= PULIH_MULT
    return base

# Daya perisai dasar Lindung sebelum dikalikan afinitas karakter
static func base_shield(w: String) -> float:
    if not WORDS.has(w) or String(WORDS[w]["k"]) != "lindung":
        return 0.0
    if w == "nagara":
        return NAGARA_BASE_SHIELD
    return base_power(w) * LINDUNG_MULT

# Apakah semua suku kata dalam kata sudah dikenal?
static func word_ok(w: String, known: Array) -> bool:
    for s in parse(w):
        if not known.has(s):
            return false
    return true

static func is_core(w: String) -> bool:
    return CORE_WORDS.has(w)

static func is_secret(w: String) -> bool:
    return WORDS.has(w) and not CORE_WORDS.has(w)

static func pusaka_owner(w: String) -> String:
    return String(PUSAKA_OWNER.get(w, ""))

static func pusaka_for_char(char_name: String) -> String:
    for pw: String in PUSAKA_OWNER:
        if String(PUSAKA_OWNER[pw]) == char_name:
            return pw
    return ""

static func word_usable_by(w: String, char_name: String) -> bool:
    if not WORDS.has(w):
        return false
    if String(WORDS[w]["k"]) != "pusaka":
        return true
    if char_name.is_empty():
        return false
    return pusaka_owner(w) == char_name

static func core_words_unlocked_at(target_tahap: int) -> Array:
    return CORE_WORDS_BY_TAHAP.get(target_tahap, [])

static func secret_word_count() -> int:
    return maxi(0, WORDS.size() - CORE_WORDS.size())
