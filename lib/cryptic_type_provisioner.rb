class CrypticTypeProvisioner
  TYPES = {
    "anagrama" => "Anagrama", "oculta" => "Oculta", "charada" => "Charada",
    "contenedor" => "Contenedor", "inversion" => "Inversión", "supresion" => "Supresión",
    "homofono" => "Homófono", "doble_definicion" => "Doble definición",
    "iniciales" => "Iniciales", "finales" => "Finales", "sustitucion" => "Sustitución",
    "simbolos" => "Símbolos", "combinada" => "Combinada"
  }.freeze

  def self.call
    TYPES.each do |code, name|
      CrypticType.find_or_create_by!(code: code) do |type|
        type.name = name
        type.points = 100
      end
    end
  end
end
