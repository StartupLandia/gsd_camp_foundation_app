# Fabricated demo data only. Never commit real names, emails or customer data.
# Never seed production: db:prepare runs this on a fresh Railway database.
return if Rails.env.production?

User.find_or_create_by!(email: "demo@example.com")
puts "Seeded. Sign in as demo@example.com, then open /letter_opener for the link."
