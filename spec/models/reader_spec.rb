require "rails_helper"

RSpec.describe Reader do
  describe "associations" do
    it { is_expected.to have_many(:borrowings).dependent(:nullify).inverse_of(:reader) }
  end

  describe "validations" do
    subject { build(:reader) }

    it { is_expected.to validate_presence_of(:card_number) }
    it { is_expected.to validate_uniqueness_of(:card_number).ignoring_case_sensitivity }
    it { is_expected.to allow_value("000123").for(:card_number) }
    it { is_expected.not_to allow_value("12345", "1234567", "12345a").for(:card_number).with_message("must be exactly 6 digits") }
    it { is_expected.to validate_presence_of(:full_name) }
    it { is_expected.to validate_presence_of(:email) }
    it { is_expected.to validate_uniqueness_of(:email).case_insensitive }
    it { is_expected.to allow_value("anna@example.com").for(:email) }
    it { is_expected.not_to allow_value("plainaddress", "anna.example.com", "anna@@example.com").for(:email) }
  end

  describe "normalizations" do
    it { is_expected.to normalize(:email).from("  Anna.Nowak@Example.COM ").to("anna.nowak@example.com") }
  end
end
