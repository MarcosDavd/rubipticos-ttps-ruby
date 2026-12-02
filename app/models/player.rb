class Player < ApplicationRecord
  has_secure_token
  normalizes :name, with: ->(name) { name.strip }

  validates :name, presence: true, length: { in: 3..20 },
                   uniqueness: { case_sensitive: false }
  has_many :games, dependent: :restrict_with_error
  has_many :cryptics, through: :games
end
