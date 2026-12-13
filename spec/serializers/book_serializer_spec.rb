require "rails_helper"

RSpec.describe BookSerializer do
  let(:book) { create(:book, serial_number: "000123", title: "Lalka", author: "Bolesław Prus") }

  context "when the book is available" do
    it "serializes the book without borrowing dates" do
      expect(described_class.new(book).serializable_hash).to eq(
        "id" => book.id,
        "serial_number" => "000123",
        "title" => "Lalka",
        "author" => "Bolesław Prus",
        "status" => "available",
        "borrowed_at" => nil,
        "due_on" => nil
      )
    end
  end

  context "when the book is borrowed" do
    before do
      create(:borrowing, book:, borrowed_at: Time.zone.local(2027, 1, 10, 12, 0), due_on: Date.new(2027, 2, 9))
    end

    it "serializes the book with the active borrowing dates" do
      expect(described_class.new(book).serializable_hash).to eq(
        "id" => book.id,
        "serial_number" => "000123",
        "title" => "Lalka",
        "author" => "Bolesław Prus",
        "status" => "borrowed",
        "borrowed_at" => Time.zone.local(2027, 1, 10, 12, 0),
        "due_on" => Date.new(2027, 2, 9)
      )
    end
  end
end
