# Sent emails are stored as files in this directory and listed at /letter_opener.
# docker-compose.yml mounts it as a volume shared by the web and worker services.
if defined?(LetterOpenerWeb)
  LetterOpenerWeb.configure do |config|
    config.letters_location = Rails.root.join("tmp/letter_opener")
  end
end
