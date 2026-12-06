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
  def self.suggest_name(name)
    name=name.to_s.strip
    match= name.match(/\A(.+)_(\d+)\z/)

    if match
      stem, number=match[1], match[2].to_i + 1
    else
      stem, number=name, 2
    end
    # hago un loop hasta encontrar un nombre disponible
    loop do
      suffix = "_#{number}"
      candidate=stem[0, 20 - suffix.length] + suffix
      return candidate unless name_taken?(candidate)
      number+= 1
    end
  end
  def self.name_taken?(name)
    where("lower(name)=?", name.downcase).exists?
  end
  def played_today?
    last_played_on == Date.current
  end

  def streak_bonus
    [ 1 + ScoreCalculator:: STREAK_BONUS * active_streak, ScoreCalculator::MAX_STREAK_FACTOR ].min
  end
end
