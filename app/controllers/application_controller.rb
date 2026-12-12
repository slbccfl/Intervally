class ApplicationController < ActionController::Base
  include Authentication
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  add_flash_types :success, :error, :warning, :info

  # Runs each request in the signed-in user's time zone, so Date.current (and
  # the urgency sort and due labels built on it) follow that user. Signed-out
  # requests (sign-in, sign-up) keep the app's configured zone.
  around_action :use_user_time_zone

  private
    def use_user_time_zone(&block)
      Time.use_zone(Current.user&.time_zone || Time.zone, &block)
    end
end
