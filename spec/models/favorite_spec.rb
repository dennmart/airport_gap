require 'rails_helper'

RSpec.describe Favorite do
  describe 'associations' do
    it { is_expected.to belong_to(:user) }
    it { is_expected.to belong_to(:airport) }
  end

  describe 'per-user limit' do
    let(:user) { create(:user) }

    before { create_list(:favorite, 10, user: user) }

    it 'allows another user to save the same airport' do
      expect(build(:favorite, user: create(:user), airport: user.favorites.first.airport)).to be_valid
    end

    it 'allows note updates at the limit' do
      expect(user.favorites.first.update(note: 'New note')).to be(true)
    end

    it 'allows another favorite after one is removed' do
      user.favorites.first.destroy!
      expect(build(:favorite, user: user)).to be_valid
    end
  end
end
