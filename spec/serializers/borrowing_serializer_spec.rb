require "rails_helper"

RSpec.describe BorrowingSerializer do
  let(:reader) { build(:reader, id: 7, card_number: "000123", full_name: "Anna Nowak", email: "anna@example.com") }
  let(:borrowing) do
    build(:borrowing,
      id: 3,
      reader:,
      borrowed_at: Time.zone.local(2027, 1, 10, 12, 0),
      due_on: Date.new(2027, 2, 9),
      returned_at: Time.zone.local(2027, 1, 20, 15, 30))
  end

  it "serializes the borrowing with its reader" do
    expect(described_class.new(borrowing).serializable_hash).to eq(
      "id" => 3,
      "borrowed_at" => Time.zone.local(2027, 1, 10, 12, 0),
      "due_on" => Date.new(2027, 2, 9),
      "returned_at" => Time.zone.local(2027, 1, 20, 15, 30),
      "reader" => {
        "id" => 7,
        "card_number" => "000123",
        "full_name" => "Anna Nowak",
        "email" => "anna@example.com"
      }
    )
  end

  context "when the reader was deleted" do
    let(:reader) { nil }

    it "returns null reader" do
      expect(described_class.new(borrowing).serializable_hash).to include("reader" => nil)
    end
  end
end
