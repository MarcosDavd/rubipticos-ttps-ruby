# app/services/answer_normalizer.rb
class AnswerNormalizer
  # Conserva la Ñ/ñ por separado de la N/n, al tiempo que eliminas las tildes de las demás vocales.
  ACCENT_MAP = {
    "á" => "a", "à" => "a", "ä" => "a", "â" => "a",
    "é" => "e", "è" => "e", "ë" => "e", "ê" => "e",
    "í" => "i", "ì" => "i", "ï" => "i", "î" => "i",
    "ó" => "o", "ò" => "o", "ö" => "o", "ô" => "o",
    "ú" => "u", "ù" => "u", "ü" => "u", "û" => "u"
  }.freeze

  def self.normalize(text)
    return "" if text.nil?

    downcased = text.to_s.strip.downcase
    without_accents = downcased.gsub(/[#{ACCENT_MAP.keys.join}]/) { |ch| ACCENT_MAP[ch] }
    # Conserva las letras (incluida la ñ) y los números; elimina los espacios y la puntuación.
    without_accents.gsub(/[^a-zñ0-9]/, "")
  end

  def self.match?(submitted_answer, expected_answer)
    normalize(submitted_answer) == normalize(expected_answer)
  end
end
