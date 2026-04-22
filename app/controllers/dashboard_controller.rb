class DashboardController < ApplicationController
  def index
    certs = current_user.certificates
    @inventory_chart = {
      "Revoked" => certs.revoked.count,
      "Expired" => certs.expired.count,
      "Lapsing" => certs.expiring_soon.count,
      "Active" => certs.valid_beyond.count
    }
  end
end
