require "rails_helper"

RSpec.describe Book do
  describe "associations" do
    it { is_expected.to have_many(:borrowings).order(borrowed_at: :desc).dependent(:destroy).inverse_of(:book) }
    it { is_expected.to have_one(:active_borrowing).class_name("Borrowing").conditions(returned_at: nil).inverse_of(:book) }
  end

  describe "validations" do
    subject { build(:book) }

    it { is_expected.to validate_presence_of(:serial_number) }
    it { is_expected.to validate_uniqueness_of(:serial_number).ignoring_case_sensitivity }
    it { is_expected.to allow_value("000123").for(:serial_number) }
    it { is_expected.not_to allow_value("12345", "1234567", "12345a").for(:serial_number).with_message("must be exactly 6 digits") }
    it { is_expected.to validate_presence_of(:title) }
    it { is_expected.to validate_presence_of(:author) }
  end

  describe "#status" do
    let(:book) { create(:book) }

    context "when the book has never been borrowed" do
      it "returns 'available'" do
        expect(book.status).to eq("available")
      end
    end

    context "when the book has been returned" do
      before { create(:borrowing, book:, returned_at: Time.current) }

      it "returns 'available'" do
        expect(book.status).to eq("available")
      end
    end

    context "with an active borrowing" do
      before { create(:borrowing, book:) }

      it "returns 'borrowed'" do
        expect(book.status).to eq("borrowed")
      end
    end

    context "when the borrowings are already loaded" do
      before { create(:borrowing, book:) }

      it "does not query the database" do
        book_with_borrowings = described_class.includes(:borrowings).find(book.id)

        expect { book_with_borrowings.status }.not_to exceed_query_limit(0)
      end
    end
  end
end
