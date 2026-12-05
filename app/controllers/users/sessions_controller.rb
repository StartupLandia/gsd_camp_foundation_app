# Passwordless sign-in: the email form posts here, we email a magic link, then show
# "check your email". Sign-in itself happens when the link is clicked.
# Sign in and sign up are one form: an unknown email gets an account on the spot.
class Users::SessionsController < Devise::Passwordless::SessionsController
  def create
    user = User.find_or_create_by(email: create_params[:email].to_s.strip.downcase)
    return super if user.persisted?

    self.resource = user
    render :new, status: :unprocessable_entity
  end

  # Clear the remember token so the remember cookie can't sign the user straight back in.
  def destroy
    current_user&.update_columns(remember_token: nil)
    ahoy.reset # a shared browser starts a fresh visit
    super
  end

  def check_email
  end

  protected

  def after_magic_link_sent_path_for(_resource)
    users_check_email_path
  end

  def after_sign_out_path_for(_resource_or_scope)
    new_user_session_path
  end
end
