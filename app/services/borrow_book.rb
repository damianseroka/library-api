class BorrowBook
  def self.call(book:, reader:) = new(book:, reader:).call

  def initialize(book:, reader:)
    @book = book
    @reader = reader
  end

  def call
    Borrowing.create!(book:, reader:)
  rescue ActiveRecord::RecordNotUnique
    raise Book::AlreadyBorrowed
  rescue ActiveRecord::RecordInvalid => e
    raise Book::AlreadyBorrowed if e.record.errors.added?(:book, :already_borrowed)

    raise
  end

  private

  attr_reader :book, :reader
end
