# Coverage must start before any application code is loaded.
require "simplecov"
SimpleCov.start do
  # Report on every application file, including ones no spec loads, so that
  # untested code lowers the coverage instead of being silently skipped.
  cover "{app,lib}/**/*.rb"

  skip "/spec/"
  skip "/config/"
  skip "/db/"

  minimum_coverage line: 95
end

RSpec.configure do |config|
  config.mock_with :rspec do |mocks|
    mocks.verify_partial_doubles = true
  end

  config.filter_run_when_matching :focus
  config.disable_monkey_patching!

  config.order = :random
  Kernel.srand config.seed
end
