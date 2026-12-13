class Borrowing < ApplicationRecord
  belongs_to :book, inverse_of: :borrowings
  # Optional only for existing rows: the reader may have been deleted.
  belongs_to :reader, optional: true, inverse_of: :borrowings

  REMINDER_COLUMNS = %i[due_soon_reminder_sent_at due_today_reminder_sent_at].freeze

  scope :active, -> { where(returned_at: nil) }
  scope :with_reader, -> { where.not(reader_id: nil) }

  before_validation :set_dates, on: :create

  validates :reader, presence: true, on: :create
  validates :borrowed_at, :due_on, presence: true
  validate :book_not_already_borrowed, on: :create

  def active?
    returned_at.nil?
  end

  # Sets a reminder timestamp only if it is still empty, in a single UPDATE, so that two runs
  # of a reminder job can't both claim the same borrowing. True only for the run that set it.
  def mark_reminder_sent(column)
    raise ArgumentError, "unknown reminder column: #{column}" unless REMINDER_COLUMNS.include?(column)

    Borrowing.where(id:, column => nil).update_all(column => Time.current) == 1
  end

  private

  def set_dates
    self.borrowed_at ||= Time.current
    self.due_on ||= borrowed_at.in_time_zone.to_date + Rails.configuration.x.borrowing.loan_period_days
  end

  def book_not_already_borrowed
    return if book.nil? || !active?

    errors.add(:book, :already_borrowed) if Borrowing.active.exists?(book:)
  end
end
