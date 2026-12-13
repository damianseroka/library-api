require "rails_helper"

RSpec.describe Borrowing do
  describe "associations" do
    # A saved borrowing, because the reader is required only on create (see validations).
    subject { create(:borrowing) }

    it { is_expected.to belong_to(:book).inverse_of(:borrowings) }
    it { is_expected.to belong_to(:reader).optional.inverse_of(:borrowings) }
  end

  describe "validations" do
    context "when creating" do
      subject { build(:borrowing) }

      it { is_expected.to validate_presence_of(:reader) }
    end

    context "when updating" do
      # The reader may be deleted later; the borrowing stays in the book's history.
      subject { create(:borrowing) }

      it { is_expected.not_to validate_presence_of(:reader) }
      it { is_expected.to validate_presence_of(:borrowed_at) }
      it { is_expected.to validate_presence_of(:due_on) }
    end

    context "when the book has an active borrowing" do
      let(:book) { create(:book) }

      before { create(:borrowing, book:) }

      it "rejects another borrowing of the book" do
        borrowing = build(:borrowing, book:)

        expect(borrowing).not_to be_valid
        expect(borrowing.errors[:book]).to eq([ "is already borrowed" ])
      end
    end

    context "when the book has been returned" do
      let(:book) { create(:book) }

      before { create(:borrowing, book:, returned_at: Time.current) }

      it "accepts a new borrowing of the book" do
        expect(build(:borrowing, book:)).to be_valid
      end
    end
  end

  describe "dates on create" do
    around do |example|
      with_borrowing_config(loan_period_days: 30) do
        travel_to(Time.zone.local(2027, 1, 10, 12, 0)) { example.run }
      end
    end

    it "sets borrowed_at to now" do
      expect(create(:borrowing).borrowed_at).to eq(Time.zone.local(2027, 1, 10, 12, 0))
    end

    it "sets due_on to the loan period after today" do
      expect(create(:borrowing).due_on).to eq(Date.new(2027, 2, 9))
    end

    context "with a given borrowed_at" do
      it "sets due_on to the loan period after that day" do
        borrowing = create(:borrowing, borrowed_at: Time.zone.local(2027, 1, 1, 9, 0))

        expect(borrowing.due_on).to eq(Date.new(2027, 1, 31))
      end
    end
  end

  describe "dates on create just after midnight in the library's time zone" do
    # 00:30 in Warsaw is 23:30 UTC of the previous day; the loan counts from the local date.
    around do |example|
      with_borrowing_config(loan_period_days: 30) do
        travel_to(Time.zone.local(2027, 1, 10, 0, 30)) { example.run }
      end
    end

    it "sets due_on to the loan period after the local date" do
      expect(create(:borrowing).due_on).to eq(Date.new(2027, 2, 9))
    end
  end

  describe "database constraints" do
    it "allows only one active borrowing per book, also when the validation is skipped" do
      book = create(:book)
      create(:borrowing, book:)
      second = build(:borrowing, book:, borrowed_at: Time.current, due_on: Date.current)

      expect { second.save!(validate: false) }.to raise_error(ActiveRecord::RecordNotUnique)
    end
  end

  describe ".active" do
    it "returns borrowings that have not been returned" do
      active = create(:borrowing)
      create(:borrowing, returned_at: Time.current)

      expect(described_class.active).to eq([ active ])
    end
  end

  describe ".with_reader" do
    it "returns borrowings whose reader has not been deleted" do
      with_reader = create(:borrowing)
      create(:borrowing).reader.destroy!

      expect(described_class.with_reader).to eq([ with_reader ])
    end
  end

  describe "#mark_reminder_sent" do
    let(:borrowing) { create(:borrowing) }

    around do |example|
      travel_to(Time.zone.local(2027, 1, 28, 8, 0)) { example.run }
    end

    it "returns true" do
      expect(borrowing.mark_reminder_sent(:due_soon_reminder_sent_at)).to be(true)
    end

    it "sets the reminder timestamp to now" do
      borrowing.mark_reminder_sent(:due_soon_reminder_sent_at)

      expect(borrowing.reload.due_soon_reminder_sent_at).to eq(Time.zone.local(2027, 1, 28, 8, 0))
    end

    context "when the reminder was already sent" do
      before { borrowing.update!(due_soon_reminder_sent_at: Time.zone.local(2027, 1, 27, 8, 0)) }

      it "returns false" do
        expect(borrowing.mark_reminder_sent(:due_soon_reminder_sent_at)).to be(false)
      end

      it "keeps the original timestamp" do
        borrowing.mark_reminder_sent(:due_soon_reminder_sent_at)

        expect(borrowing.reload.due_soon_reminder_sent_at).to eq(Time.zone.local(2027, 1, 27, 8, 0))
      end
    end

    context "with a column that is not a reminder timestamp" do
      it "raises ArgumentError" do
        expect { borrowing.mark_reminder_sent(:returned_at) }
          .to raise_error(ArgumentError, "unknown reminder column: returned_at")
      end
    end
  end
end
