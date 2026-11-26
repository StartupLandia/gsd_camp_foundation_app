// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails"
import "controllers"

// Browser errors to Honeybadger, only when the layout provides a key (see config/honeybadger.yml).
import Honeybadger from "@honeybadger-io/js"
const hbKey = document.querySelector('meta[name="honeybadger-api-key"]')?.content
if (hbKey) {
  Honeybadger.configure({
    apiKey: hbKey,
    environment: document.querySelector('meta[name="honeybadger-env"]')?.content
  })
}
