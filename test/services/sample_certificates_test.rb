# frozen_string_literal: true

require "test_helper"

class SampleCertificatesTest < ActiveSupport::TestCase
  test "insert creates ten valid records with varied states" do
    user = users(:one)
    user.certificates.delete_all
    fixed = Random.new(42)
    assert_difference -> { user.certificates.count }, 10 do
      SampleCertificates.insert!(user: user, count: 10, random: fixed)
    end
    assert(user.certificates.all?(&:valid?))
  end
end
