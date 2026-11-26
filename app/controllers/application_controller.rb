class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  before_action :set_honeybadger_context
  after_action :track_request

  # Properties allowlisted onto analytics events. Never log full params.
  TRACKED_PARAMS = %w[id].freeze

  private

  # Every error report says which user hit it.
  def set_honeybadger_context
    Honeybadger.context(user_id: current_user.id) if current_user
  end

  # One Ahoy event per signed-in request. Turbo prefetch is off in the layout, so one
  # click is one request; this skips any prefetch that still arrives (a hover is not a view).
  def track_request
    return unless current_user
    return if request.headers["X-Sec-Purpose"].to_s.include?("prefetch") || request.headers["Purpose"] == "prefetch"

    ahoy.track "#{controller_path}##{action_name}", request.parameters.slice(*TRACKED_PARAMS)
  end
end
