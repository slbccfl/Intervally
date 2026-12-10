class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy
  has_many :boards
  has_many :views, through: :boards
  has_many :tasks, through: :views

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  validates :email_address, presence: true
  validates :email_address, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }, allow_blank: true
  validates :password, length: { minimum: 8 }, allow_nil: true
  validates :time_zone, inclusion: { in: ActiveSupport::TimeZone.all.map(&:name), message: "is not a recognized time zone" }

  after_create :create_default_board_and_unassigned_view

  private
    # Every user gets a Default Board and an Unassigned View on it. This runs inside
    # the save's own transaction, so a failure here rolls the user back.
    def create_default_board_and_unassigned_view
      board = boards.create!(name: Board::DEFAULT_NAME, is_default: true)
      board.views.create!(name: View::UNASSIGNED_NAME, is_unassigned: true)
    end
end
