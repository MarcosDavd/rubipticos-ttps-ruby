class Synchronization < ApplicationRecord
  belongs_to :user, optional: true

  validates :status, presence: true, inclusion: { in: %w[success unchanged failed] }
  validates :created_count, :updated_count, :deactivated_count, :rejected_count,
            numericality: { only_integer: true, greater_than_or_equal_to: 0 }
end
