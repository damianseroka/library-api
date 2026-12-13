class ReturnBook
  def self.call(book:) = new(book:).call

  def initialize(book:)
    @book = book
  end

  def call
    Borrowing.transaction do
      active = Borrowing.active.lock.find_by(book:) || raise(Book::NotBorrowed)
      active.update!(returned_at: Time.current)
      active
    end
  end

  private

  attr_reader :book
end
