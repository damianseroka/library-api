module RequestHelpers
  JSON_HEADERS = { "CONTENT_TYPE" => "application/json", "ACCEPT" => "application/json" }.freeze

  # Sends a flat JSON body, as API clients do.
  def json_request(method, path, body = nil)
    public_send(method, path, params: body&.to_json, headers: JSON_HEADERS)
  end

  def json_data
    response.parsed_body.fetch("data")
  end

  def json_error
    response.parsed_body.fetch("error")
  end
end

RSpec.configure do |config|
  config.include RequestHelpers, type: :request
end
