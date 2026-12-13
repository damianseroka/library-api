# Validates responses in request specs against the OpenAPI document:
# call assert_response_schema_confirm(expected_status) after a request.
RSpec.configure do |config|
  config.add_setting :committee_options
  config.committee_options = {
    schema_path: Rails.root.join("docs/openapi.yaml").to_s,
    # Committee ignores `servers`; paths in openapi.yaml are relative to this prefix.
    prefix: "/api/v1",
    strict_reference_validation: true
  }

  config.include Committee::Rails::Test::Methods, type: :request
end
