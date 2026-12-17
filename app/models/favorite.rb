class Favorite < ApplicationRecord
  MAX_FAVORITES_PER_USER = 10

  belongs_to :user
  belongs_to :airport

  validates :airport, uniqueness: { scope: :user }
  validate :within_favorites_limit, on: :create

  private

  def within_favorites_limit
    return unless user&.persisted?

    # Serialize additions for this user until the save transaction commits.
    user.lock!
    return if user.favorites.count < MAX_FAVORITES_PER_USER

    errors.add(:base, "You can only save up to #{MAX_FAVORITES_PER_USER} favorite airports.")
  end
end
