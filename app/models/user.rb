class User < ApplicationRecord
  # Passwordless: sign in by emailed magic link only. No passwords are ever stored.
  devise :magic_link_authenticatable, :rememberable, :validatable

  def password_required? = false

  # Devise's rememberable derives the cookie token from encrypted_password, which is blank
  # here, so we keep an explicit remember_token instead.
  def rememberable_value = remember_token || generate_remember_token

  def generate_remember_token
    self.remember_token = SecureRandom.hex(20)
    save!(validate: false)
    remember_token
  end
end
