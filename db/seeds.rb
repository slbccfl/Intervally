# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

# Single-user-era stopgap, removed in Multi-user: 4 (a User callback creates these rows then).
# A Board needs an owner, so a database with no user gets nothing until someone signs up.
default_board = Board.find_by(is_default: true)
default_board ||= User.order(:id).first&.boards&.create!(name: Board::DEFAULT_NAME, is_default: true)

if default_board
  View.find_or_create_by!(is_unassigned: true) do |view|
    view.name = View::UNASSIGNED_NAME
    view.board = default_board
  end
end
