class Reader < ApplicationRecord
  # Readers are managed by another system (no API here); if one is deleted, the books'
  # history is kept, anonymised (reader_id = NULL).
  has_many :borrowings, dependent: :nullify, inverse_of: :reader

  validates :card_number, presence: true, uniqueness: true,
    format: { with: /\A\d{6}\z/, message: "must be exactly 6 digits", allow_blank: true }
  normalizes :email, with: ->(email) { email.strip.downcase }
  validates :full_name, presence: true
  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP, allow_blank: true },
    uniqueness: { case_sensitive: false }
end
