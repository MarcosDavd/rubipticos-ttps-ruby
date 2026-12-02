class DailyCryptic < ApplicationRecord
  belongs_to :cryptic
  validates :day, presence: true, uniqueness: true
end
