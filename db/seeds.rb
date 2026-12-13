# Sample data for development: books, readers, active borrowings (some due soon, one due
# today) and returned ones. Dates are relative to the day the seeds run.
#
# Loaded once, into an empty database (db:prepare runs it only when creating the database);
# running it again does nothing.
return unless Rails.env.development?

if Book.exists? || Reader.exists?
  puts "Seeds skipped: the database already has data."
  return
end

loan_period_days = Rails.configuration.x.borrowing.loan_period_days
reminder_days_before = Rails.configuration.x.borrowing.reminder_days_before

ActiveRecord::Base.transaction do
  # Public-domain classics.
  books = [
    [ "Pride and Prejudice", "Jane Austen", "000142" ],
    [ "Emma", "Jane Austen", "000143" ],
    [ "Moby-Dick", "Herman Melville", "004410" ],
    [ "Great Expectations", "Charles Dickens", "001207" ],
    [ "Bleak House", "Charles Dickens", "002318" ],
    [ "Jane Eyre", "Charlotte Brontë", "010203" ],
    [ "Wuthering Heights", "Emily Brontë", "003456" ],
    [ "Middlemarch", "George Eliot", "004411" ],
    [ "Crime and Punishment", "Fyodor Dostoevsky", "020001" ],
    [ "The Brothers Karamazov", "Fyodor Dostoevsky", "011820" ],
    [ "Anna Karenina", "Leo Tolstoy", "012345" ],
    [ "War and Peace", "Leo Tolstoy", "030405" ],
    [ "Madame Bovary", "Gustave Flaubert", "021002" ],
    [ "Les Misérables", "Victor Hugo", "022870" ],
    [ "The Count of Monte Cristo", "Alexandre Dumas", "047700" ],
    [ "Don Quixote", "Miguel de Cervantes", "031117" ],
    [ "Frankenstein", "Mary Shelley", "040612" ],
    [ "Dracula", "Bram Stoker", "050505" ],
    [ "The Picture of Dorian Gray", "Oscar Wilde", "047701" ],
    [ "Heart of Darkness", "Joseph Conrad", "053300" ],
    [ "Lord Jim", "Joseph Conrad", "061218" ],
    [ "The Adventures of Huckleberry Finn", "Mark Twain", "054417" ],
    [ "Little Women", "Louisa May Alcott", "062001" ],
    [ "The Scarlet Letter", "Nathaniel Hawthorne", "070070" ],
    [ "Lalka", "Bolesław Prus", "065432" ],
    [ "Pan Tadeusz", "Adam Mickiewicz", "071804" ],
    [ "Quo Vadis", "Henryk Sienkiewicz", "081966" ],
    [ "Chłopi", "Władysław Reymont", "082230" ],
    [ "The Odyssey", "Homer", "083001" ],
    [ "The Divine Comedy", "Dante Alighieri", "090001" ]
  ].map do |title, author, serial_number|
    Book.create!(title:, author:, serial_number:)
  end

  # Fictional readers.
  readers = [
    [ "Alex Example", "alex@example.com", "100001" ],
    [ "Sam Sample", "sam@example.com", "100002" ],
    [ "Robin Reader", "robin@example.com", "100003" ],
    [ "Jordan Demo", "jordan@example.com", "100004" ],
    [ "Casey Tester", "casey@example.com", "100005" ],
    [ "Morgan Placeholder", "morgan@example.com", "100006" ],
    [ "Taylor Fictional", "taylor@example.com", "100007" ],
    [ "Jamie Specimen", "jamie@example.com", "100008" ],
    [ "Riley Mock", "riley@example.com", "100009" ],
    [ "Avery Stub", "avery@example.com", "100010" ]
  ].map do |full_name, email, card_number|
    Reader.create!(full_name:, email:, card_number:)
  end

  borrow = lambda do |book, reader, days_ago:, returned_days_ago: nil|
    borrowing = Borrowing.create!(book:, reader:, borrowed_at: days_ago.days.ago)
    borrowing.update!(returned_at: returned_days_ago.days.ago) if returned_days_ago
  end

  # Returned borrowings: history only.
  borrow.call(books[0], readers[0], days_ago: 90, returned_days_ago: 75)
  borrow.call(books[0], readers[1], days_ago: 60, returned_days_ago: 41)
  borrow.call(books[2], readers[2], days_ago: 50, returned_days_ago: 20)
  borrow.call(books[5], readers[3], days_ago: 45, returned_days_ago: 30)
  borrow.call(books[8], readers[4], days_ago: 40, returned_days_ago: 12)

  # A former reader whose account was deleted: their history stays, with reader = NULL.
  former_reader = Reader.create!(full_name: "Former Reader", email: "former@example.com", card_number: "100011")
  borrow.call(books[3], former_reader, days_ago: 70, returned_days_ago: 50)
  borrow.call(books[11], former_reader, days_ago: 35, returned_days_ago: 10)
  former_reader.destroy!

  # Active borrowings. Due today and due within the reminder window, for the reminder jobs
  # (on books with no history, so they never overlap a returned borrowing).
  borrow.call(books[1], readers[5], days_ago: loan_period_days)
  borrow.call(books[6], readers[6], days_ago: loan_period_days - 1)
  borrow.call(books[4], readers[7], days_ago: loan_period_days - [ reminder_days_before - 1, 1 ].max)
  # Due later.
  borrow.call(books[5], readers[0], days_ago: 1)
  borrow.call(books[8], readers[0], days_ago: 3)
  borrow.call(books[12], readers[1], days_ago: 5)
  borrow.call(books[17], readers[8], days_ago: 0)
  borrow.call(books[24], readers[9], days_ago: 2)
end

puts "Seeded #{Book.count} books, #{Reader.count} readers and #{Borrowing.count} borrowings " \
  "(#{Borrowing.active.count} active)."
