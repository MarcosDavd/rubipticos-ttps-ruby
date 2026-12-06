class Cryptic < ApplicationRecord
  belongs_to :cryptic_type
  belongs_to :difficulty
  validates :source_id, presence: true, uniqueness: true
  validates :clue, :enumeration, :answer, presence: true
  validate :enumeration_matches_answer_length
  validate :fragments_appear_in_clue
  validate :double_definition_rules
  validate :oculta_answer_in_material
  validate :anagram_material_matches_answer
  validate :word_ending_material_matches_answer
  has_many :games, dependent: :restrict_with_error
  has_many :daily_cryptics, dependent: :restrict_with_error

    private

  def enumeration_matches_answer_length
    return if answer.blank? || enumeration.blank?

    answer_length = answer.unicode_normalize(:nfc).gsub(/\s+/, "").length
    match = enumeration.match(/\A\((\d+)\)\z/)
    return if match && match[1].to_i == answer_length

    errors.add(:enumeration, "debe coincidir con el largo de la respuesta")
  end
  
  def fragments_appear_in_clue
    return if clue.blank?

    {
      definitions: definitions,
      indicators: indicators,
      material: material
    }.each do |attribute, fragments|
      Array(fragments).each do |fragment|
        next if fragment.present? && clue.include?(fragment.to_s)

        errors.add(attribute, "debe aparecer textualmente en el enunciado")
      end
    end
  end

  def double_definition_rules
  
    return unless cryptic_type&.code == "doble_definicion"

    if Array(definitions).length != 2
      errors.add(:definitions, "deben ser exactamente dos para una doble definición")
    end

    if Array(indicators).any?
      errors.add(:indicators, "deben estar vacíos para una doble definición")
    end
  end

  def oculta_answer_in_material
    return unless cryptic_type&.code == "oculta"
    return if answer.blank?

    answer_text = normalize_wordplay_text(answer).gsub(/\s+/, "")
    material_text = normalize_wordplay_text(Array(material).join).gsub(/\s+/, "")

    return if material_text.include?(answer_text)

    errors.add(:material, "debe contener la respuesta de corrido")
  end

  def normalize_wordplay_text(value)
    text = value.to_s.downcase.unicode_normalize(:nfd)
    text = text.gsub("n\u0303", "ñ")
    text.gsub(/\p{Mn}/, "")
  end
  
  def anagram_material_matches_answer
    return unless cryptic_type&.code == "anagrama"
    return if answer.blank?

    answer_letters = normalize_wordplay_text(answer).scan(/\p{L}/)
    material_letters = normalize_wordplay_text(Array(material).join).scan(/\p{L}/)

    return if answer_letters.tally == material_letters.tally

    errors.add(:material, "debe tener las mismas letras que la respuesta para un anagrama")
  end

  def word_ending_material_matches_answer
  
    wordplay_type = cryptic_type&.code
  
    return unless %w[iniciales finales].include?(wordplay_type)
  
    return if answer.blank?

    # Tuve que agregar esto porque me rechazaba un criptico que tenia "y" en un enunciado y procesaba mal la respuesta.
    stopwords = %w[y e o u]
    words = normalize_wordplay_text(Array(material).join(" "))
              .scan(/\p{L}+/)
              .reject { |w| stopwords.include?(w) }

    # words = normalize_wordplay_text(Array(material).join(" ")).scan(/\p{L}+/)
    answer_letters = normalize_wordplay_text(answer).scan(/\p{L}/)

    material_letters =
      if wordplay_type == CrypticType::INICIALES
        words.map { |word| word[0] }
      else
        words.map { |word| word[-1] }
      end

      material_word = material_letters.join
      answer_word = answer_letters.join

      # Refactor : material_word tiene todas las letras iniciales o finales, entonces hay que preguntar si la respuesta esta dentro 
      # de esa cadena.
      puts(material_word)
      return if material_word.include?(answer_word)

    errors.add(:material, "debe formar la respuesta con las letras #{wordplay_type}")
  end
end
