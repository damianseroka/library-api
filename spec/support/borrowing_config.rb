module BorrowingConfigHelpers
  # Runs the block with config.x.borrowing values replaced, restoring them afterwards.
  def with_borrowing_config(**values)
    settings = Rails.configuration.x.borrowing
    original = values.keys.index_with { |key| settings[key] }
    values.each { |key, value| settings[key] = value }
    yield
  ensure
    original&.each { |key, value| settings[key] = value }
  end
end

RSpec.configure do |config|
  config.include BorrowingConfigHelpers
end
