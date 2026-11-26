# Passwordless sign-in: the email form posts here, we email a magic link, then show
# "check your email". Sign-in itself happens when the link is clicked.
class Users::SessionsController < Devise::Passwordless::SessionsController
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
