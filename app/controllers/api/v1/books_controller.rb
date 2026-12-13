module Api
  module V1
    class BooksController < BaseController
      def index
        render_page Book.includes(:active_borrowing), BookSerializer
      end

      def show
        render_data find_book_with_history(params[:id]), BookDetailsSerializer
      end

      def create
        render_data Book.create!(book_params), BookDetailsSerializer, status: :created
      end

      def destroy
        Book.find(params[:id]).destroy!
        head :no_content
      end

      def borrow
        book = Book.find(params[:id])
        reader = Reader.find_by(card_number: params.expect(:card_number))
        return render_validation_failed(card_number: [ "not found" ]) unless reader

        BorrowBook.call(book:, reader:)
        render_data find_book_with_history(book.id), BookDetailsSerializer, status: :created
      end

      def return
        book = Book.find(params[:id])
        ReturnBook.call(book:)
        render_data find_book_with_history(book.id), BookDetailsSerializer
      end

      private

      def book_params
        params.fetch(:book, {}).permit(:serial_number, :title, :author)
      end

      def find_book_with_history(id)
        Book.includes(borrowings: :reader).find(id)
      end
    end
  end
end
