class BookSerializer
  include Alba::Resource

  attributes :id, :serial_number, :title, :author, :status

  attribute(:borrowed_at) { |book| book.active_borrowing&.borrowed_at }
  attribute(:due_on) { |book| book.active_borrowing&.due_on }
end
