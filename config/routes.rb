Rails.application.routes.draw do
  # Sign-in only: no self-registration, no passwords.
  devise_for :users, skip: %i[registrations passwords], controllers: { sessions: "users/sessions" }
  devise_scope :user do
    get "users/check_email", to: "users/sessions#check_email"
  end

  mount LetterOpenerWeb::Engine, at: "/letter_opener" if Rails.env.development?

  get "up" => "rails/health#show", as: :rails_health_check

  root "home#index"
end
