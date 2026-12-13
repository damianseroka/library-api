class BookDetailsSerializer
  include Alba::Resource

  attributes :id, :serial_number, :title, :author, :status

  many :borrowings, resource: BorrowingSerializer
end
