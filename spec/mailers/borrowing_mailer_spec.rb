require "rails_helper"

RSpec.describe BorrowingMailer do
  let(:reader) { build(:reader, full_name: "Anna Nowak", email: "anna@example.com") }
  let(:book) { build(:book, serial_number: "000123", title: "Lalka", author: "Bolesław Prus") }
  let(:borrowing) { build(:borrowing, book:, reader:, due_on: Date.new(2027, 1, 31)) }

  describe "#due_soon" do
    subject(:mail) { described_class.due_soon(borrowing) }

    it "is sent to the reader" do
      expect(mail.to).to eq([ "anna@example.com" ])
    end

    it "is sent from the library" do
      expect(mail.from).to eq([ "library@example.com" ])
    end

    it "asks to return the book by the due date in the subject" do
      expect(mail.subject).to eq("Reminder: please return \"Lalka\" by January 31, 2027")
    end

    it "asks to return the book by the due date in the body" do
      expect(mail.text_part.decoded).to include("Please return it by January 31, 2027.")
    end

    it "includes the reader's name and the book details in the HTML part" do
      expect(mail.html_part.decoded).to include("Anna Nowak", "Lalka", "Bolesław Prus", "000123", "January 31, 2027")
    end

    it "includes the reader's name and the book details in the text part" do
      expect(mail.text_part.decoded).to include("Anna Nowak", "Lalka", "Bolesław Prus", "000123", "January 31, 2027")
    end

    context "when the book was returned" do
      before { borrowing.returned_at = Time.zone.local(2027, 1, 30, 10, 0) }

      it "is not sent" do
        expect(mail.message).to be_a(ActionMailer::Base::NullMail)
      end
    end

    context "when the reader was deleted" do
      let(:reader) { nil }

      it "is not sent" do
        expect(mail.message).to be_a(ActionMailer::Base::NullMail)
      end
    end
  end

  describe "#due_today" do
    subject(:mail) { described_class.due_today(borrowing) }

    it "is sent to the reader" do
      expect(mail.to).to eq([ "anna@example.com" ])
    end

    it "is sent from the library" do
      expect(mail.from).to eq([ "library@example.com" ])
    end

    it "says the book is due today in the subject" do
      expect(mail.subject).to eq("Reminder: \"Lalka\" is due today")
    end

    it "asks to return the book today in the body" do
      expect(mail.text_part.decoded).to include("Please return it today.")
    end

    it "includes the reader's name and the book details in the HTML part" do
      expect(mail.html_part.decoded).to include("Anna Nowak", "Lalka", "Bolesław Prus", "000123", "January 31, 2027")
    end

    it "includes the reader's name and the book details in the text part" do
      expect(mail.text_part.decoded).to include("Anna Nowak", "Lalka", "Bolesław Prus", "000123", "January 31, 2027")
    end

    context "when the book was returned" do
      before { borrowing.returned_at = Time.zone.local(2027, 1, 30, 10, 0) }

      it "is not sent" do
        expect(mail.message).to be_a(ActionMailer::Base::NullMail)
      end
    end

    context "when the reader was deleted" do
      let(:reader) { nil }

      it "is not sent" do
        expect(mail.message).to be_a(ActionMailer::Base::NullMail)
      end
    end
  end
end
