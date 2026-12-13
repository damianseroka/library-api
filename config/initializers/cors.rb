# Allow Swagger UI (served from another origin) to call the API in development.
# No CORS rules are configured in other environments.
if Rails.env.development?
  Rails.application.config.middleware.insert_before 0, Rack::Cors do
    allow do
      origins "http://localhost:8080", "http://127.0.0.1:8080"

      resource "/api/*",
        headers: :any,
        methods: %i[get post put patch delete options head]
    end
  end
end
