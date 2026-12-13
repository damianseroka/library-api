require "rails_helper"

RSpec.describe ReaderSerializer do
  it "serializes the reader" do
    reader = build(:reader, id: 7, card_number: "000123", full_name: "Anna Nowak", email: "anna@example.com")

    expect(described_class.new(reader).serializable_hash).to eq(
      "id" => 7,
      "card_number" => "000123",
      "full_name" => "Anna Nowak",
      "email" => "anna@example.com"
    )
  end
end
