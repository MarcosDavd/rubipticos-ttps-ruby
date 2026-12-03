
#  Ejemplo de la api.
# {
#       "id": "cr-042",
#       "enunciado": "Barro con el norte: fruta ácida",
#       "enumeracion": "(5)",
#       "respuesta": "LIMÓN",
#       "definiciones": ["fruta ácida"],
#       "indicadores": ["con"],
#       "material": ["Barro", "el norte"],
#       "tipo": "combinada",
#       "dificultad": "avanzado",
#       "ayuda": "Un sinónimo de barro, más la letra que abrevia un punto cardinal.",
#       "explicacion": "LIMO (barro) + N (el norte) = LIMÓN.",
#       "autor": "Cátedra"
#     }

class Cryptic < ApplicationRecord
  belongs_to :cryptic_type
  belongs_to :difficulty
  validates :source_id, presence: true, uniqueness: true
  validates :clue, :enumeration, :answer, presence: true
  has_many :games, dependent: :restrict_with_error
  has_many :daily_cryptics, dependent: :restrict_with_error
  validate :validate_enumeration
  validate :validate_parts_in_clue
  
  


  def validate_enumeration
    return if enumeration.blank? || answer.blank?

    expected_length = enumeration[/\d+/]&.to_i
    actual_length = normalizar_letras(answer).length
    errors.add(:enumeration, "no coincide con el largo de la respuesta") if expected_length.nil? || expected_length != actual_length
  end

  def validate_parts_in_clue
    return if clue.blank?

    clue_down = clue.downcase
    parts = Array(definitions) + Array(indicators) + Array(material)
    parts.each do |part|
      next if part.to_s.strip.empty?
      unless clue_down.include?(part.to_s.downcase)
        errors.add(:base, "el fragmento '#{part}' no aparece en el enunciado")
      end
    end
  end

  def validar_doble_definicion
    return unless tipo == "doble_definicion"

    if Array(definiciones).size != 2
      errors.add(:definiciones, "debe tener exactamente 2 definiciones para doble_definicion")
    end
  end

  def validar_regla_por_tipo
    return if respuesta.blank?

    resp = normalizar_letras(respuesta)
    mat_items = Array(material)
    mat_unido = normalizar_letras(mat_items.join(" "))

    case cryptic_type&.code 
      when "oculta"
        errors.add(:base, "la respuesta no está oculta en el material") unless mat_unido.include?(resp)
      when "anagrama"
        errors.add(:base, "el material no es un anagrama válido de la respuesta") unless ordenar_letras(mat_unido) == ordenar_letras(resp)
      when "iniciales"
        letras = mat_items.flat_map { |frag| frag.to_s.split(/\s+/) }.map { |pal| normalizar_letras(pal)[0] }.compact.join
        errors.add(:base, "las iniciales del material no forman la respuesta") unless letras == resp
      when "finales"
        letras = mat_items.flat_map { |frag| frag.to_s.split(/\s+/) }.map { |pal| normalizar_letras(pal)[-1] }.compact.join
        errors.add(:base, "los finales del material no forman la respuesta") unless letras == resp
    end
  end

  def normalizar_letras(texto)
    con_marcador = texto.to_s.gsub(/ñ/i) { |m| m == "Ñ" ? "___ENIE_MAY___" : "___enie_min___" }
    sin_tildes = ActiveSupport::Inflector.transliterate(con_marcador)
    sin_tildes
      .gsub("___ENIE_MAY___", "ñ")
      .gsub("___enie_min___", "ñ")
      .downcase
      .gsub(/[^a-zñ0-9]/, "")
  end

  def ordenar_letras(texto)
    texto.chars.sort.join
  end
end
