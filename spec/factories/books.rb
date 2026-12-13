FactoryBot.define do
  factory :book do
    sequence(:serial_number) { |n| format("%06d", 200_000 + n) }
    sequence(:title) { |n| "Book #{n}" }
    author { "Some Author" }
  end
end
