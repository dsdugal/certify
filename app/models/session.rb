class Session < ApplicationRecord
  belongs_to :user

  has_secure_token

  before_validation :set_default_expires_at, on: :create

  def expired?
    expires_at.present? && expires_at < Time.current
  end

  private

  def set_default_expires_at
    self.expires_at ||= 30.days.from_now
  end
end
