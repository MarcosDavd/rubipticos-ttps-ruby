class Player < ApplicationRecord
  has_secure_token
  normalizes :name, with: ->(name) { name.strip }

  validates :name, presence: true, length: { in: 3..20 },
                   uniqueness: { case_sensitive: false }
  has_many :games, dependent: :restrict_with_error
  has_many :cryptics, through: :games
  # Muestra como esta la racha del jugador
  def active_streak
    return 0 if last_played_on.nil? || last_played_on < Date.current.yesterday
    current_streak
  end
end
