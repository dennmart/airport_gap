require 'rails_helper'

RSpec.describe 'Account Quick Start' do
  it 'redirects signed-out visitors to registration' do
    get tokens_path

    expect(response).to redirect_to(new_tokens_path)
  end

  context 'when signed in' do
    let(:user) { create(:user) }

    before do
      post login_path, params: { user: { email: user.email, password: user.password } }
    end

    it 'shows a copyable favorites request and an example response' do
      get tokens_path

      expect(response).to have_http_status(:ok)
      page = response.parsed_body
      command = page.at_css('#favorites_command').text
      expect(command).to eq(%(curl -H "Authorization: Bearer token=#{user.token}" http://www.example.com/api/favorites))
      expect(page.at_css('.quick-start button')['data-copy']).to eq('#favorites_command')
      expect(page.at_css('.account-token-box button')['data-copy']).to eq('#auth_token_value')
      expect(page.at_css('.quick-start .status').text).to include('200 OK')
      expect(JSON.parse(page.at_css('.quick-start pre').text)).to eq('data' => [])
      expect(page.at_css('.quick-start a')['href']).to eq(swagger_path)
    end

    it 'uses the regenerated token in the command' do
      old_token = user.token
      post regenerate_tokens_path
      follow_redirect!

      expect(response).to have_http_status(:ok)
      expect(response.body).to_not include(old_token)
      expect(response.parsed_body.at_css('#favorites_command').text).to include(user.reload.token)
    end
  end
end
