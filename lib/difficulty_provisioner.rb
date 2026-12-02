class DifficultyProvisioner
  DIFFICULTIES = [
    { code: "facil",    name: "Fácil",    multiplier: 1, reference_seconds: 60 },
    { code: "medio",    name: "Medio",    multiplier: 2, reference_seconds: 180 },
    { code: "avanzado", name: "Avanzado", multiplier: 3, reference_seconds: 300 }
  ].freeze

  def self.call
    DIFFICULTIES.each do |attrs|
      Difficulty.find_or_create_by!(code: attrs[:code]) do |difficulty|
        difficulty.assign_attributes(attrs.except(:code))
      end
    end
  end
end
