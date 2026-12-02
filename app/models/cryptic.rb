class Cryptic < ApplicationRecord
  belongs_to :cryptic_type
  belongs_to :difficulty
  validates :source_id, presence: true, uniqueness: true
  validates :clue, :enumeration, :answer, presence: true
  has_many :games, dependent: :restrict_with_error
  has_many :daily_cryptics, dependent: :restrict_with_error
end
