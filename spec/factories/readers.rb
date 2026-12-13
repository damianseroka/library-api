FactoryBot.define do
  factory :reader do
    sequence(:card_number) { |n| format("%06d", 300_000 + n) }
    full_name { "Sample Reader" }
    sequence(:email) { |n| "reader#{n}@example.com" }
  end
end
