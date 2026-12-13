require "rails_helper"

RSpec.describe DueTodayReminderJob do
  # Today is 2027-01-31.
  around do |example|
    travel_to(Time.zone.local(2027, 1, 31, 8, 0)) { example.run }
  end

  context "with a borrowing due today" do
    let!(:borrowing) { create(:borrowing, due_on: Date.new(2027, 1, 31)) }

    it "sends the due today reminder" do
      expect { described_class.perform_now }.to have_enqueued_mail(BorrowingMailer, :due_today).with(borrowing)
    end

    it "marks the reminder as sent" do
      described_class.perform_now

      expect(borrowing.reload.due_today_reminder_sent_at).to eq(Time.zone.local(2027, 1, 31, 8, 0))
    end
  end

  context "with a borrowing due tomorrow" do
    before { create(:borrowing, due_on: Date.new(2027, 2, 1)) }

    it "does not send a reminder" do
      expect { described_class.perform_now }.not_to have_enqueued_mail
    end
  end

  context "with a borrowing due yesterday" do
    before { create(:borrowing, due_on: Date.new(2027, 1, 30)) }

    it "does not send a reminder" do
      expect { described_class.perform_now }.not_to have_enqueued_mail
    end
  end

  context "when the book has been returned" do
    before { create(:borrowing, due_on: Date.new(2027, 1, 31), returned_at: Time.current) }

    it "does not send a reminder" do
      expect { described_class.perform_now }.not_to have_enqueued_mail
    end
  end

  context "when the reminder was already sent" do
    before { create(:borrowing, due_on: Date.new(2027, 1, 31), due_today_reminder_sent_at: Time.current) }

    it "does not send it again" do
      expect { described_class.perform_now }.not_to have_enqueued_mail
    end
  end

  context "when the reader was deleted" do
    before { create(:borrowing, due_on: Date.new(2027, 1, 31)).reader.destroy! }

    it "does not send a reminder" do
      expect { described_class.perform_now }.not_to have_enqueued_mail
    end
  end
end
