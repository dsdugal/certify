require "test_helper"

class CertificateTest < ActiveSupport::TestCase
  test "requires hostname, not_before, not_after" do
    cert = Certificate.new(user: users(:one))
    assert_not cert.valid?
    assert_includes cert.errors.attribute_names, :hostname
    assert_includes cert.errors.attribute_names, :not_before
    assert_includes cert.errors.attribute_names, :not_after
  end

  test "not_after must be after not_before" do
    cert = Certificate.new(
      user: users(:one),
      hostname: "x.example.com",
      issuer: "CA",
      not_before: Time.current,
      not_after: 1.day.ago
    )
    assert_not cert.valid?
    assert_includes cert.errors[:not_after], "must be after not_before"
  end

  test "active and expired scopes exclude revoked" do
    assert_includes Certificate.active, certificates(:one)
    assert_includes Certificate.expired, certificates(:two)
    assert_not_includes Certificate.active, certificates(:two)
    assert_not_includes Certificate.active, certificates(:revoked_future)
    assert_not_includes Certificate.expired, certificates(:revoked_future)
    assert_includes Certificate.revoked, certificates(:revoked_future)
  end

  test "revoked certificate with future not_after is not active or expired by predicate" do
    cert = certificates(:revoked_future)
    assert cert.revoked?
    assert_not cert.active?
    assert_not cert.expired?
  end

  test "expiring_soon only includes unexpired certs expiring within window" do
    soon = Certificate.create!(
      user: users(:one),
      hostname: "soon.example.com",
      issuer: "CA",
      not_before: 1.year.ago,
      not_after: 10.days.from_now
    )
    assert_includes Certificate.active.expiring_soon, soon
    assert_not_includes Certificate.active.expiring_soon, certificates(:two)
  end

  test "valid_beyond includes only certs expiring more than window from now" do
    assert_includes Certificate.valid_beyond, certificates(:one)
    assert_not_includes Certificate.valid_beyond, certificates(:two)
    assert_not_includes Certificate.valid_beyond, certificates(:revoked_future)
    soon = Certificate.create!(
      user: users(:one),
      hostname: "soon2.example.com",
      issuer: "CA",
      not_before: 1.year.ago,
      not_after: 10.days.from_now
    )
    assert_not_includes Certificate.valid_beyond, soon
  end
end
