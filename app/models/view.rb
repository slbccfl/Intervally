class View < ApplicationRecord
  # The name a user's Unassigned view is given when it is created. The row itself
  # is identified by the is_unassigned marker, so the name is an ordinary label.
  UNASSIGNED_NAME = "Unassigned"
  # Handles the automatic drag-and-drop position sorting
  acts_as_list scope: :board_id

  belongs_to :board
  # Relates views to tasks.
  has_many :tasks

  # A view must have a name to be valid
  validates :name, presence: true
  validate :only_one_unassigned_view_per_user, if: :is_unassigned?

  before_destroy :prevent_unassigned_deletion
  before_destroy :reassign_tasks_to_unassigned

  def unassigned?
    is_unassigned?
  end

  private

  def prevent_unassigned_deletion
    if unassigned?
      errors.add(:base, "The Unassigned view cannot be deleted")
      throw :abort
    end
  end

  def reassign_tasks_to_unassigned
    tasks.update_all(view_id: board.user.views.find_by!(is_unassigned: true).id)
  end

  def only_one_unassigned_view_per_user
    return unless board

    others = View.joins(:board).where(is_unassigned: true, boards: { user_id: board.user_id })
    others = others.where.not(id: id) if persisted?
    errors.add(:base, "Each user can have only one Unassigned view") if others.exists?
  end
end
