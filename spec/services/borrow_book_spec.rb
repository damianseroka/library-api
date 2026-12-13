require "rails_helper"

RSpec.describe BorrowBook do
  let(:book) { create(:book) }
  let(:reader) { create(:reader) }

  it "returns a saved borrowing of the book by the reader" do
    borrowing = described_class.call(book:, reader:)

    expect(borrowing).to be_persisted
    expect(borrowing).to have_attributes(book:, reader:, returned_at: nil)
  end

  context "when the book is already borrowed" do
    before { create(:borrowing, book:) }

    it "raises Book::AlreadyBorrowed" do
      expect { described_class.call(book:, reader:) }
        .to raise_error(Book::AlreadyBorrowed, "Book is already borrowed")
    end
  end

  context "when another request borrows the book at the same time" do
    # The validation passed, but the unique index on active borrowings rejected the insert.
    before { allow(Borrowing).to receive(:create!).and_raise(ActiveRecord::RecordNotUnique) }

    it "raises Book::AlreadyBorrowed" do
      expect { described_class.call(book:, reader:) }.to raise_error(Book::AlreadyBorrowed)
    end
  end

  context "without a reader" do
    it "raises a validation error" do
      expect { described_class.call(book:, reader: nil) }
        .to raise_error(ActiveRecord::RecordInvalid, "Validation failed: Reader can't be blank")
    end
  end
end
