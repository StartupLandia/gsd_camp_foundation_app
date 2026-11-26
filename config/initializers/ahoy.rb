# Lightweight product analytics, server-side only (the go.startuplandia.io pattern).
# No ahoy.js: every meaningful action already hits the server, so
# ApplicationController#track_request records one event per signed-in request,
# named "controller#action". Query it in SQL: who came back, what they used.
class Ahoy::Store < Ahoy::DatabaseStore
end

Ahoy.api = false
Ahoy.server_side_visits = :when_needed
Ahoy.geocode = false
Ahoy.mask_ips = true
