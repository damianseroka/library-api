require "rails_helper"

RSpec.describe DueSoonReminderJob do
  # Today is 2027-01-28; reminders go out for books due within the next 3 days (29th–31st).
  around do |example|
    with_borrowing_config(reminder_days_before: 3) do
      travel_to(Time.zone.local(2027, 1, 28, 8, 0)) { example.run }
    end
  end

  context "with a borrowing due tomorrow" do
    let!(:borrowing) { create(:borrowing, due_on: Date.new(2027, 1, 29)) }

    it "sends the due soon reminder" do
      expect { described_class.perform_now }.to have_enqueued_mail(BorrowingMailer, :due_soon).with(borrowing)
    end

    it "marks the reminder as sent" do
      described_class.perform_now

      expect(borrowing.reload.due_soon_reminder_sent_at).to eq(Time.zone.local(2027, 1, 28, 8, 0))
    end
  end

  context "with a borrowing due in 3 days" do
    let!(:borrowing) { create(:borrowing, due_on: Date.new(2027, 1, 31)) }

    it "sends the due soon reminder" do
      expect { described_class.perform_now }.to have_enqueued_mail(BorrowingMailer, :due_soon).with(borrowing)
    end
  end

  context "with a borrowing due in 4 days" do
    before { create(:borrowing, due_on: Date.new(2027, 2, 1)) }

    it "does not send a reminder" do
      expect { described_class.perform_now }.not_to have_enqueued_mail
    end
  end

  context "when reminder_days_before was increased" do
    let!(:borrowing) { create(:borrowing, due_on: Date.new(2027, 2, 2)) }

    it "sends the reminder for a borrowing in the wider window" do
      with_borrowing_config(reminder_days_before: 5) do
        expect { described_class.perform_now }.to have_enqueued_mail(BorrowingMailer, :due_soon).with(borrowing)
      end
    end
  end

  context "with a borrowing due today" do
    before { create(:borrowing, due_on: Date.new(2027, 1, 28)) }

    it "does not send a reminder" do
      expect { described_class.perform_now }.not_to have_enqueued_mail
    end
  end

  context "when the book has been returned" do
    before { create(:borrowing, due_on: Date.new(2027, 1, 29), returned_at: Time.current) }

    it "does not send a reminder" do
      expect { described_class.perform_now }.not_to have_enqueued_mail
    end
  end

  context "when the reminder was already sent" do
    before { create(:borrowing, due_on: Date.new(2027, 1, 29), due_soon_reminder_sent_at: Time.current) }

    it "does not send it again" do
      expect { described_class.perform_now }.not_to have_enqueued_mail
    end
  end

  context "when the reader was deleted" do
    before { create(:borrowing, due_on: Date.new(2027, 1, 29)).reader.destroy! }

    it "does not send a reminder" do
      expect { described_class.perform_now }.not_to have_enqueued_mail
    end
  end
end
