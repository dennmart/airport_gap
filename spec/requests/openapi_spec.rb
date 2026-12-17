require 'rails_helper'

RSpec.describe 'OpenAPI' do
  it 'publishes a valid contract covering all API routes' do
    get '/openapi.json'
    expect(response).to have_http_status(:ok)
    expect(response.media_type).to eq('application/json')
    paths = response.parsed_body.fetch('paths')
    routes = Rails.application.routes.routes.filter_map do |route|
      path = route.path.spec.to_s
      next unless path.start_with?('/api/')

      [path.delete_prefix('/api').delete_suffix('(.:format)').sub(':id', '{id}'), route.verb.downcase]
    end
    expect(paths.flat_map { |path, verbs| verbs.keys.map { |verb| [path, verb] } }).to match_array(routes)
  end
end
