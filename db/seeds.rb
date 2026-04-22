# frozen_string_literal: true

if Rails.env.production?
  email = ENV["ADMIN_EMAIL"].to_s.strip.downcase.presence
  password = ENV["ADMIN_PASSWORD"].presence
  if email && password
    User.find_or_create_by!(email_address: email) { |u| u.password = password }
  end
else
  User.find_or_create_by!(email_address: "admin@example.com") do |u|
    u.password = ENV.fetch("ADMIN_PASSWORD", "password")
  end
end
