require 'rails_helper'

RSpec.describe 'Account favorites' do
  it 'does not let signed-out visitors clear favorites' do
    favorite = create(:favorite)

    delete clear_all_favorites_path

    expect(response).to redirect_to(new_tokens_path)
    expect(favorite.reload).to be_persisted
  end

  context 'when signed in' do
    let(:user) { create(:user) }

    before do
      post login_path, params: { user: { email: user.email, password: user.password } }
    end

    it 'links to the creation docs when there are no favorites' do
      get tokens_path

      expect(response).to have_http_status(:ok)
      section = response.parsed_body.at_css('#favorites')
      expect(section.at_css('h2').text).to eq('Your Favorite Airports')
      expect(section.at_css('a')['href']).to eq('/docs#api_ref_post_favorites')
      expect(section.css('table, nav, form')).to be_empty
    end

    it 'shows favorites only for the signed-in user and escapes notes' do
      airport = create(:airport)
      note = "<script>alert(1)</script>#{'a' * 500}"
      favorite = create(:favorite, user: user, airport: airport, note: note)
      create(:favorite, airport: airport, note: 'Private note')

      get tokens_path

      section = response.parsed_body.at_css('#favorites')
      expect(section.css('tbody tr').size).to eq(1)
      expect(section.css('th').map(&:text)).to eq(['Favorite ID', 'Airport'])
      expect(section.at_css('td:last-child').text).to include(airport.iata, airport.city, airport.name)
      expect(section.at_css('.favorite-name + .favorite-note').text).to eq("Note: #{note}")
      expect(section.at_css('tbody td').text).to eq("ID #{favorite.id}")
      expect(section.at_css('script')).to be_nil
      expect(section.at_css('form[hidden][data-turbo-confirm]')['action']).to eq(clear_all_favorites_path)
    end

    def create_legacy_favorites
      ('AAA'..'AAK').map do |iata|
        airport = create(:airport, iata: iata)
        # Accounts created before the limit can still have more than 10 favorites.
        favorite = build(:favorite, airport: airport, user: user, note: nil)
        favorite.save!(validate: false)
        favorite
      end
    end

    it 'paginates newest first and handles missing notes' do
      favorites = create_legacy_favorites

      get tokens_path

      section = response.parsed_body.at_css('#favorites')
      expect(section.at_css('h2').text).to eq('Your Favorite Airports')
      expect(section.css('tbody tr').size).to eq(10)
      expect(section.at_css('tbody tr').text).to include(favorites.last.airport.name)
      expect(section.at_css('a[rel=next]')['href']).to eq('/tokens?page=2#favorites')

      get tokens_path(page: 2)

      section = response.parsed_body.at_css('#favorites')
      expect(section.at_css('tbody tr').text).to include(favorites.first.airport.name)
      expect(section.at_css('.favorite-note')).to be_nil
      expect(section.at_css('a[rel=prev]')['href']).to eq('/tokens?page=1#favorites')
    end

    it 'clears all pages for only the signed-in user' do
      favorites = create_legacy_favorites
      other = create(:favorite, airport: favorites.first.airport)

      delete clear_all_favorites_path

      expect(response).to have_http_status(:see_other)
      expect(user.favorites.reload).to be_empty
      expect(other.reload).to be_persisted
      follow_redirect!
      expect(response.body).to include('All your favorite airports have been removed.')
      expect(response.body).to include("You haven't saved any favorite airports yet.")
    end

    it 'returns to the first page if the requested page no longer exists' do
      get tokens_path(page: 2)

      expect(response).to redirect_to(tokens_path(anchor: 'favorites'))
    end
  end
end
