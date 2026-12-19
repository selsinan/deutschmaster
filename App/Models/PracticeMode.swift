enum PracticeMode: String, CaseIterable {
  case wheel = "Glücksrad"
  case match = "Kelime & Anlam"
  case chunks = "Karışık hece"
  case synonym = "Eş anlamlılar ve deyimler"
  case article = "Artikel"
  case deck = "Fiil çekimleri"
  case prep = "Edatlar"
  case writing = "Cümleyi tamamla"
  case daily = "Günlük tekrar"
  case errors = "Yanlışlar"

  enum Category: String, CaseIterable {
    case words = "Kelime oyunları"
    case grammar = "Dil bilgisi oyunları"

    var games: [PracticeMode] { PracticeMode.allCases.filter { $0.game?.category == self } }
  }

  // Daily practice and mistake reviews use the same quiz engine but live outside Games.
  var game: (category: Category, hint: String)? {
    switch self {
    case .wheel: return (.words, "Çarkı çevir, kelimenin anlamını bul")
    case .match: return (.words, "Doğru karşılığı seç")
    case .chunks: return (.words, "Heceleri sıraya koy")
    case .synonym: return (.words, "Almanca açıklamayı bul")
    case .article: return (.grammar, "der, die veya das seç")
    case .deck: return (.grammar, "Fiili çek, kartı çevirip kontrol et")
    case .prep: return (.grammar, "Boşluğa uygun edatı seç")
    case .writing: return (.grammar, "Eksik ifadeyi yaz")
    case .daily, .errors: return nil
    }
  }
}
