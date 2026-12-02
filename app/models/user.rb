class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy
  has_many :synchronizations, dependent: :restrict_with_error

  enum :role, { admin: "admin", score_editor: "score_editor" }

  normalizes :email, with: ->(email) { email.strip.downcase }

  validates :email, presence: true, uniqueness: { case_sensitive: false }

  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }, allow_blank: true

  validates :password, length: { minimum: 6 }, if: -> { password.present? }
end
