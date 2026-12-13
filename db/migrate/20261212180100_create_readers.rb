class CreateReaders < ActiveRecord::Migration[8.1]
  def change
    create_table :readers do |t|
      t.string :card_number, null: false, index: { unique: true }
      t.string :full_name, null: false
      t.string :email, null: false

      t.timestamps

      t.check_constraint "card_number ~ '^[0-9]{6}$'", name: "readers_card_number_format"
    end

    # Case-insensitive uniqueness; the model also stores emails downcased.
    add_index :readers, "lower(email)", unique: true, name: "index_readers_on_lower_email"
  end
end
