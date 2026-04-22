class Certificate < ApplicationRecord
  belongs_to :user

  validates :hostname, presence: true
  validates :not_before, :not_after, presence: true
  validate :not_after_after_not_before

  scope :revoked, -> { where.not(revoked_at: nil) }
  scope :not_revoked, -> { where(revoked_at: nil) }

  scope :active, -> { not_revoked.where("not_after > ?", Time.current) }
  scope :expired, -> { not_revoked.where("not_after <= ?", Time.current) }
  scope :expiring_soon, lambda { |within = 30.days|
    now = Time.current
    not_revoked.where("not_after > ? AND not_after <= ?", now, now + within)
  }
  scope :valid_beyond, lambda { |within = 30.days|
    not_revoked.where("not_after > ?", Time.current + within)
  }

  def revoked?
    revoked_at.present?
  end

  def expired?
    !revoked? && not_after <= Time.current
  end

  def active?
    !revoked? && not_after > Time.current
  end

  private

  def not_after_after_not_before
    return if not_before.blank? || not_after.blank?

    errors.add(:not_after, "must be after not_before") if not_after <= not_before
  end
end
