class Book < ApplicationRecord
  class AlreadyBorrowed < DomainError
    def initialize(message = "Book is already borrowed") = super
  end

  class NotBorrowed < DomainError
    def initialize(message = "Book is not borrowed") = super
  end

  has_many :borrowings, -> { order(borrowed_at: :desc) }, dependent: :destroy, inverse_of: :book
  has_one :active_borrowing, -> { active }, class_name: "Borrowing", inverse_of: :book

  validates :serial_number, presence: true, uniqueness: true,
    format: { with: /\A\d{6}\z/, message: "must be exactly 6 digits", allow_blank: true }
  validates :title, :author, presence: true

  def status
    borrowed? ? "borrowed" : "available"
  end

  def borrowed?
    # Uses the loaded history when there is one, so it needs no extra query.
    borrowings.loaded? ? borrowings.any?(&:active?) : active_borrowing.present?
  end
end
