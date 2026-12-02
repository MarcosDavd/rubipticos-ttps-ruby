# class Cryptic < ApplicationRecord
#   belongs_to :cryptic_type
#   belongs_to :difficulty
#   validates :source_id, presence: true, uniqueness: true
#   validates :clue, :enumeration, :answer, presence: true
#   has_many :games, dependent: :restrict_with_error
#   has_many :daily_cryptics, dependent: :restrict_with_error
# end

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

# class Cryptic < ApplicationRecord
#   id : string, primary_key: true
#   enunciado : string
#   enumeracion : string
#   respuesta : string
#   definiciones : jsonb
#   indicadores : jsonb
#   material : jsonb
#   tipo : string
#   dificultad : string
#   ayuda : string
#   explicacion : string
#   autor : string 
# end

class Cryptic < ApplicationRecord
  TIPOS = %w[
    anagrama
    oculta
    charada
    contenedor
    inversion
    supresion
    homofono
    doble_definicion
    iniciales
    finales
    sustitucion
    simbolos
    combinada
  ].freeze

  DIFICULTADES = %w[facil medio avanzado].freeze

  validates :external_id, presence: true, uniqueness: true
  validates :enunciado, :enumeracion, :respuesta, :tipo, :dificultad, presence: true
  validates :tipo, inclusion: { in: TIPOS }
  validates :dificultad, inclusion: { in: DIFICULTADES }
  validate :validar_reglas_de_criptico

  scope :activos, -> { where(activo: true) }

  private

  def validar_enumeracion
    return if enumeracion.blank? || respuesta.blank?

    esperado = enumeracion[/\d+/]&.to_i
    largo_real = normalizar_letras(respuesta).length
    errors.add(:enumeracion, "no coincide con el largo de la respuesta") if esperado.nil? || esperado != largo_real
  end

  def validar_partes_en_enunciado
    return if enunciado.blank?

    enunciado_down = enunciado.downcase
    partes = Array(definiciones) + Array(indicadores) + Array(material)
    partes.each do |fragmento|
      next if fragmento.to_s.strip.empty?
      unless enunciado_down.include?(fragmento.to_s.downcase)
        errors.add(:base, "el fragmento '#{fragmento}' no aparece en el enunciado")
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

    case tipo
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

  # Quita tildes manteniendo 'ñ' distinta de 'n', y deja solo letras/números en minúscula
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