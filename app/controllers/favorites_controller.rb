class FavoritesController < ApplicationController
  before_action :authorize

  def clear_all
    current_user.favorites.destroy_all
    redirect_to tokens_path, status: :see_other, notice: 'All your favorite airports have been removed.'
  end
end
