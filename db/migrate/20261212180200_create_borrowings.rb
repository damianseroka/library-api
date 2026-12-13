class CreateBorrowings < ActiveRecord::Migration[8.1]
  def change
    create_table :borrowings do |t|
      # No separate book_id index: the (book_id, borrowed_at) index below covers lookups by book_id.
      t.references :book, null: false, index: false, foreign_key: { on_delete: :cascade }

      # Nullable: deleting a reader keeps the book's history, anonymised.
      t.references :reader, null: true, foreign_key: { on_delete: :nullify }

      t.datetime :borrowed_at, null: false
      t.date :due_on, null: false
      t.datetime :returned_at
      t.datetime :due_soon_reminder_sent_at
      t.datetime :due_today_reminder_sent_at

      t.timestamps
    end

    # A book can have only one active (not returned) borrowing.
    add_index :borrowings, :book_id, unique: true, where: "returned_at IS NULL",
      name: "index_borrowings_on_book_id_active"

    add_index :borrowings, [ :book_id, :borrowed_at ]

    # Reminder jobs look up active borrowings by due date.
    add_index :borrowings, :due_on, where: "returned_at IS NULL",
      name: "index_borrowings_on_due_on_active"
  end
end
