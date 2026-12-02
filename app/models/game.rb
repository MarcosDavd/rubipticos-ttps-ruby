class Game < ApplicationRecord
  belongs_to :player
  belongs_to :cryptic
  validates :status, presence: true
  validates :attempts_count, numericality: { only_integer: true, in: 0..5 }
  validates :hints_used, numericality: { only_integer: true, in: 0..4 }
  validates :points, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :cryptic_id, uniqueness: { scope: :player_id }
end
