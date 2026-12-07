class AddOwnerToBoards < ActiveRecord::Migration[8.1]
  # Table-mapped stand-ins: a migration must not use application model classes
  # (intervally-deployment.md section 4, gotcha #8).
  class MigrationBoard < ActiveRecord::Base
    self.table_name = "boards"
  end

  class MigrationUser < ActiveRecord::Base
    self.table_name = "users"
  end

  OWNER_TIME_ZONE = "Pacific Time (US & Canada)"
  MINIMUM_PASSWORD_LENGTH = 8

  def up
    owner = owner_for_existing_boards

    add_reference :boards, :user, null: true, foreign_key: true
    MigrationBoard.reset_column_information
    MigrationBoard.update_all(user_id: owner.id) if owner
    change_column_null :boards, :user_id, false
  end

  def down
    remove_reference :boards, :user, foreign_key: true
  end

  private
    # Returns nil when there are no Boards (a fresh database needs no owner).
    # Raises before any schema change when Boards exist and the owner
    # environment variables are missing or invalid.
    def owner_for_existing_boards
      return nil unless MigrationBoard.exists?

      email = ENV["INTERVALLY_OWNER_EMAIL"].to_s.strip.downcase
      unless email.match?(URI::MailTo::EMAIL_REGEXP)
        raise "Boards already exist, so INTERVALLY_OWNER_EMAIL must be set to a valid email address."
      end

      existing = MigrationUser.find_by(email_address: email)
      if existing
        say "Owner account already exists; its password was not changed."
        return existing
      end

      password = ENV["INTERVALLY_OWNER_PASSWORD"].to_s
      if password.length < MINIMUM_PASSWORD_LENGTH
        raise "No account exists for INTERVALLY_OWNER_EMAIL, so INTERVALLY_OWNER_PASSWORD must be set to at least #{MINIMUM_PASSWORD_LENGTH} characters."
      end

      say "Creating the owner account."
      MigrationUser.create!(
        email_address: email,
        password_digest: BCrypt::Password.create(password),
        time_zone: OWNER_TIME_ZONE
      )
    end
end
