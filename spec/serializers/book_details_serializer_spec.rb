require "rails_helper"

RSpec.describe BookDetailsSerializer do
  let(:book) { create(:book, serial_number: "000123", title: "Lalka", author: "Bolesław Prus") }

  context "when the book has never been borrowed" do
    it "serializes the book with an empty history" do
      expect(described_class.new(book).serializable_hash).to eq(
        "id" => book.id,
        "serial_number" => "000123",
        "title" => "Lalka",
        "author" => "Bolesław Prus",
        "status" => "available",
        "borrowings" => []
      )
    end
  end

  context "with a borrowing" do
    let(:reader) { create(:reader, card_number: "000456", full_name: "Anna Nowak", email: "anna@example.com") }
    let!(:borrowing) do
      create(:borrowing, book:, reader:, borrowed_at: Time.zone.local(2027, 1, 10, 12, 0), due_on: Date.new(2027, 2, 9))
    end

    it "serializes the book with its borrowings and their readers" do
      expect(described_class.new(book).serializable_hash).to eq(
        "id" => book.id,
        "serial_number" => "000123",
        "title" => "Lalka",
        "author" => "Bolesław Prus",
        "status" => "borrowed",
        "borrowings" => [
          {
            "id" => borrowing.id,
            "borrowed_at" => Time.zone.local(2027, 1, 10, 12, 0),
            "due_on" => Date.new(2027, 2, 9),
            "returned_at" => nil,
            "reader" => {
              "id" => reader.id,
              "card_number" => "000456",
              "full_name" => "Anna Nowak",
              "email" => "anna@example.com"
            }
          }
        ]
      )
    end
  end
end
