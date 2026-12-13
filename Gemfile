source "https://rubygems.org"

gem "rails", "~> 8.1.4", ">= 8.1.4.1"
gem "pg", "~> 1.1"
gem "puma", ">= 5.0"
gem "alba", "~> 4.0"
gem "pagy", "~> 43.8"
gem "solid_queue", "~> 1.7"
gem "tzinfo-data", platforms: %i[ windows jruby ]
gem "bootsnap", require: false
gem "rack-cors", "~> 3.0"

group :development, :test do
  gem "debug", platforms: %i[ mri windows ], require: "debug/prelude"
  gem "bundler-audit", require: false
  gem "brakeman", require: false
  gem "rubocop-rails-omakase", require: false
  gem "factory_bot_rails", "~> 6.5"
  gem "rspec-rails", "~> 8.1"
end

group :development do
  gem "letter_opener_web", "~> 3.0"
end

group :test do
  gem "committee-rails", "~> 0.10"
  gem "rspec-sqlimit", "~> 1.0"
  gem "shoulda-matchers", "~> 7.0"
  gem "simplecov", "~> 1.3", require: false
end
