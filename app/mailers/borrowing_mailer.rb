class BorrowingMailer < ApplicationMailer
  def due_soon(borrowing)
    remind(borrowing, subject: "Reminder: please return \"#{borrowing.book.title}\" by #{borrowing.due_on.to_fs(:long)}")
  end

  def due_today(borrowing)
    remind(borrowing, subject: "Reminder: \"#{borrowing.book.title}\" is due today")
  end

  private

  def remind(borrowing, subject:)
    # The mail is delivered later; skip it if the book was returned in the meantime.
    return unless borrowing.active? && borrowing.reader

    @borrowing = borrowing
    @book = borrowing.book
    @reader = borrowing.reader
    mail(to: @reader.email, subject:)
  end
end
