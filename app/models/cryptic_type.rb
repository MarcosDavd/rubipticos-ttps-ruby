class CrypticType < ApplicationRecord
  validates :code, presence: true, uniqueness: true
  validates :name, presence: true
  validates :points, presence: true, numericality: { only_integer: true, in: 10..1000 }
  has_many :cryptics, dependent: :restrict_with_error

  FINALES= "finales"
  ANAGRAMA= "anagrama"
  OCULTA= "oculta"
  INICIALES= "iniciales"
  
end


