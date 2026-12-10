class Board < ApplicationRecord
  # The name a user's Default Board is given when it is created. The row itself
  # is identified by the is_default marker, so the name is an ordinary label.
  DEFAULT_NAME = "Default"

  acts_as_list scope: :user_id

  belongs_to :user

  has_many :views

  validates :name, presence: true

  before_destroy :prevent_default_deletion
  before_destroy :reassign_views_to_default

  def default?
    is_default?
  end

  private

  def prevent_default_deletion
    if default?
      errors.add(:base, "The Default board cannot be deleted")
      throw :abort
    end
  end

  def reassign_views_to_default
    views.update_all(board_id: user.boards.find_by!(is_default: true).id)
  end
end
