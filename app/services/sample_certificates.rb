# frozen_string_literal: true

# Inserts synthetic certificate rows for development/demo use.
class SampleCertificates
  ISSUERS = [
    "DigiCert TLS RSA SHA256 2020 CA1",
    "Let's Encrypt E7",
    "GlobalSign GCC R6 AlphaSSL CA 2023",
    "Sectigo RSA Domain Validation Secure Server CA",
    "Amazon RSA 2048 M01",
    "Google Trust Services WE1",
    "Entrust Certification Authority - L1K"
  ].freeze

  DOMAIN_SUFFIXES = %w[
    example.net
    internal.corp
    staging.app
    services.local
  ].freeze

  class << self
    def insert!(user:, count: 10, random: Random.new)
      count.times do
        attrs = attributes_for_one(random: random).merge(user: user)
        Certificate.create!(attrs)
      end
    end

    def attributes_for_one(random:)
      issuer = ISSUERS.sample(random: random)
      hostname = unique_hostname(random: random)
      roll = random.rand(10)

      if roll < 4
        active_long(random: random, hostname: hostname, issuer: issuer)
      elsif roll < 6
        lapsing(random: random, hostname: hostname, issuer: issuer)
      elsif roll < 8
        expired(random: random, hostname: hostname, issuer: issuer)
      else
        revoked(random: random, hostname: hostname, issuer: issuer)
      end
    end

    private

    def unique_hostname(random:)
      "#{random.rand(100..999)}-#{SecureRandom.hex(3)}.#{DOMAIN_SUFFIXES.sample(random: random)}"
    end

    def active_long(random:, hostname:, issuer:)
      not_before = random.rand(20..500).days.ago.beginning_of_day
      not_after = random.rand(45..800).days.from_now.end_of_day
      { hostname: hostname, issuer: issuer, not_before: not_before, not_after: not_after }
    end

    def lapsing(random:, hostname:, issuer:)
      not_before = random.rand(200..500).days.ago.beginning_of_day
      not_after = random.rand(5..29).days.from_now.change(usec: 0)
      { hostname: hostname, issuer: issuer, not_before: not_before, not_after: not_after }
    end

    def expired(random:, hostname:, issuer:)
      not_after = random.rand(30..900).days.ago.end_of_day
      not_before = not_after - random.rand(30..365).days
      { hostname: hostname, issuer: issuer, not_before: not_before, not_after: not_after }
    end

    def revoked(random:, hostname:, issuer:)
      not_before = random.rand(400..700).days.ago.beginning_of_day
      not_after = random.rand(180..900).days.from_now.end_of_day
      revoked_at = random.rand(1..120).days.ago.change(usec: 0)
      {
        hostname: hostname,
        issuer: issuer,
        not_before: not_before,
        not_after: not_after,
        revoked_at: revoked_at
      }
    end
  end
end
