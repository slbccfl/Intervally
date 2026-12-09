class AddMarkersToBoardsAndViews < ActiveRecord::Migration[8.1]
  # Table-mapped stand-ins (intervally-deployment.md section 4, gotcha #8).
  class MigrationBoard < ActiveRecord::Base
    self.table_name = "boards"
  end

  class MigrationView < ActiveRecord::Base
    self.table_name = "views"
  end

  DEFAULT_NAME = "Default"
  UNASSIGNED_NAME = "Unassigned"

  def up
    check_no_duplicate_special_rows

    add_column :boards, :is_default, :boolean, default: false, null: false
    add_column :views, :is_unassigned, :boolean, default: false, null: false
    MigrationBoard.reset_column_information
    MigrationView.reset_column_information

    MigrationBoard.where(name: DEFAULT_NAME).update_all(is_default: true)
    MigrationView.where(name: UNASSIGNED_NAME).update_all(is_unassigned: true)

    add_index :boards, :user_id, unique: true, where: "is_default", name: "index_boards_on_user_id_where_default"
  end

  def down
    remove_index :boards, name: "index_boards_on_user_id_where_default"
    remove_column :views, :is_unassigned
    remove_column :boards, :is_default
  end

  private
    # Raises before any schema change if a user has more than one row that the
    # backfill would mark as special (the unique index would otherwise fail halfway).
    def check_no_duplicate_special_rows
      boards = MigrationBoard.where(name: DEFAULT_NAME).group(:user_id).having("count(*) > 1").count
      views = MigrationView.where(name: UNASSIGNED_NAME)
        .joins("INNER JOIN boards ON boards.id = views.board_id")
        .group("boards.user_id").having("count(*) > 1").count

      return if boards.empty? && views.empty?

      raise "Cannot backfill markers: users with more than one Default Board: #{boards.keys.inspect}; " \
            "users with more than one Unassigned View: #{views.keys.inspect}. Rename the extras first."
    end
end
