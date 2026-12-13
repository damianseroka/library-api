class CreateBooks < ActiveRecord::Migration[8.1]
  def change
    create_table :books do |t|
      t.string :serial_number, null: false, index: { unique: true }
      t.string :title, null: false
      t.string :author, null: false

      t.timestamps

      t.check_constraint "serial_number ~ '^[0-9]{6}$'", name: "books_serial_number_format"
    end
  end
end
