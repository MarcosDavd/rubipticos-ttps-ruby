class Difficulty < ApplicationRecord
  validates :code, presence: true, uniqueness: true
  validates :name, presence: true
  validates :multiplier, presence: true,
                        numericality: { greater_than: 0, less_than_or_equal_to: 5 }
  validates :reference_seconds, presence: true,
                              numericality: { only_integer: true, greater_than: 0 }
  has_many :cryptics, dependent: :restrict_with_error

  FACIL = "fácil"
  MEDIO = "medio"
  AVANZADO = "avanzado"
end
