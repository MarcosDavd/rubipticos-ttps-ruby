class CrypticSeedProvisioner
  CRYPTICS = [
    {
      source_id: "seed-cryptic-001",
      clue: "Pato rosado esconde un animal de las corridas",
      enumeration: "(4)",
      answer: "TORO",
      definitions: ["un animal de las corridas"],
      indicators: ["esconde"],
      material: ["Pato rosado"],
      type_code: "oculta",
      difficulty_code: "facil",
      hint: "La respuesta está escondida entre palabras del enunciado.",
      explanation: "pa[TO RO]sado forma TORO.",
      author: "Seed de desarrollo"
    },
    {
      source_id: "seed-cryptic-002",
      clue: "Amor loco da una fruta del bosque",
      enumeration: "(4)",
      answer: "MORA",
      definitions: ["una fruta del bosque"],
      indicators: ["loco"],
      material: ["Amor"],
      type_code: "anagrama",
      difficulty_code: "facil",
      hint: "Reordená las letras de la primera palabra.",
      explanation: "AMOR reordenado forma MORA.",
      author: "Seed de desarrollo"
    },
    {
      source_id: "seed-cryptic-003",
      clue: "Asiento de plaza y entidad financiera",
      enumeration: "(5)",
      answer: "BANCO",
      definitions: ["Asiento de plaza", "entidad financiera"],
      indicators: [],
      material: [],
      type_code: "doble_definicion",
      difficulty_code: "medio",
      hint: "Una palabra tiene ambos significados.",
      explanation: "BANCO puede ser un asiento o una entidad financiera.",
      author: "Seed de desarrollo"
    }
  ].freeze

  def self.call
    CRYPTICS.each do |attributes|
      cryptic = Cryptic.find_or_initialize_by(source_id: attributes.fetch(:source_id))
      cryptic.assign_attributes(
        attributes.except(:source_id, :type_code, :difficulty_code).merge(
          cryptic_type: CrypticType.find_by!(code: attributes.fetch(:type_code)),
          difficulty: Difficulty.find_by!(code: attributes.fetch(:difficulty_code)),
          active: true
        )
      )
      cryptic.save!
    end
  end
end
