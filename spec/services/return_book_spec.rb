require "rails_helper"

RSpec.describe ReturnBook do
  let(:book) { create(:book) }

  context "with an active borrowing" do
    let!(:borrowing) { create(:borrowing, book:) }

    around do |example|
      travel_to(Time.zone.local(2027, 1, 20, 15, 30)) { example.run }
    end

    it "returns the borrowing" do
      expect(described_class.call(book:)).to eq(borrowing)
    end

    it "sets returned_at to now" do
      described_class.call(book:)

      expect(borrowing.reload.returned_at).to eq(Time.zone.local(2027, 1, 20, 15, 30))
    end
  end

  context "when the book has been returned" do
    before { create(:borrowing, book:, returned_at: Time.current) }

    it "raises Book::NotBorrowed" do
      expect { described_class.call(book:) }.to raise_error(Book::NotBorrowed, "Book is not borrowed")
    end
  end
end
