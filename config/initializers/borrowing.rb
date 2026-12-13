Rails.application.configure do
  read_days = lambda do |name, default|
    value = ENV.fetch(name, default)
    Integer(value, 10)
  rescue ArgumentError
    raise ArgumentError, "#{name} must be a whole number of days, got #{value.inspect}"
  end

  # Applies to new borrowings only: due_on is stored when a book is borrowed, so changing
  # this doesn't affect active borrowings – we don't change a loan's terms while it runs.
  config.x.borrowing.loan_period_days = read_days.call("LOAN_PERIOD_DAYS", "30")

  # Takes effect from the next run of the reminder jobs.
  config.x.borrowing.reminder_days_before = read_days.call("REMINDER_DAYS_BEFORE", "3")

  loan_period_days = config.x.borrowing.loan_period_days
  reminder_days_before = config.x.borrowing.reminder_days_before

  unless loan_period_days.positive?
    raise ArgumentError, "LOAN_PERIOD_DAYS must be greater than 0, got #{loan_period_days}"
  end

  unless reminder_days_before.positive?
    raise ArgumentError, "REMINDER_DAYS_BEFORE must be greater than 0, got #{reminder_days_before}"
  end

  unless reminder_days_before < loan_period_days
    raise ArgumentError, "REMINDER_DAYS_BEFORE (#{reminder_days_before}) must be less than " \
      "LOAN_PERIOD_DAYS (#{loan_period_days})"
  end
end
