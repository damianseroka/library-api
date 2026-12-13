class DueTodayReminderJob < ApplicationJob
  queue_as :default

  def perform
    Borrowing.active.with_reader.where(due_on: Date.current, due_today_reminder_sent_at: nil).find_each do |borrowing|
      next unless borrowing.mark_reminder_sent(:due_today_reminder_sent_at)

      BorrowingMailer.due_today(borrowing).deliver_later
    end
  end
end
