require 'committee'

module ApiContract
  include Committee::Test::Methods

  def committee_options
    { schema_path: Rails.root.join('config/openapi.json').to_s, prefix: '/api', strict_reference_validation: true }
  end

  def request_object
    request
  end

  def response_data
    [response.status, response.headers, response.body]
  end
end

RSpec.configure do |config|
  config.include ApiContract, type: :request

  # Only the last request is available here. Use one API request per example for full coverage.
  config.after(:each, type: :request) do
    next unless request&.path&.start_with?('/api/')

    scenario = request.headers['X-Simulate'].to_s.strip.downcase.split(':', 2).first
    next if %w[malformed-json wrong-content-type].include?(scenario)

    assert_response_schema_confirm(response.status)
  end
end
