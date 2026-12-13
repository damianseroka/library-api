# A range rather than an exact date, so a reminder isn't lost
# when the worker was down on the day or reminder_days_before was increased.

class DueSoonReminderJob < ApplicationJob
  queue_as :default

  def perform
    today = Date.current
    due_within = today.tomorrow..today.advance(days: Rails.configuration.x.borrowing.reminder_days_before)

    Borrowing.active.with_reader.where(due_on: due_within, due_soon_reminder_sent_at: nil).find_each do |borrowing|
      next unless borrowing.mark_reminder_sent(:due_soon_reminder_sent_at)

      BorrowingMailer.due_soon(borrowing).deliver_later
    end
  end
end
