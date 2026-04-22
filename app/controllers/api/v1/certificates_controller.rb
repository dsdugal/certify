module Api
  module V1
    class CertificatesController < BaseController
      before_action :set_certificate, only: %i[show update destroy]

      def index
        certs = current_user.certificates.order(:hostname)
        err = validate_status_param!
        return render json: { error: err }, status: :bad_request if err

        certs = filter_by_status(certs)
        render json: certs.map { |c| certificate_json(c) }
      end

      def show
        render json: certificate_json(@certificate)
      end

      def create
        cert = current_user.certificates.build(certificate_params)
        if cert.save
          render json: certificate_json(cert), status: :created
        else
          render json: { errors: cert.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def update
        if @certificate.update(certificate_params)
          render json: certificate_json(@certificate)
        else
          render json: { errors: @certificate.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def destroy
        @certificate.destroy!
        head :no_content
      end

      private

      def set_certificate
        @certificate = current_user.certificates.find(params[:id])
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Not found" }, status: :not_found
      end

      def certificate_params
        params.require(:certificate).permit(:hostname, :issuer, :not_before, :not_after, :revoked_at)
      end

      def validate_status_param!
        s = params[:status].to_s
        return if s.blank? || %w[active expired revoked].include?(s)

        "status must be active, expired, revoked, or omitted"
      end

      def filter_by_status(scope)
        case params[:status].to_s
        when "active"
          scope.active
        when "expired"
          scope.expired
        when "revoked"
          scope.revoked
        else
          scope
        end
      end

      def certificate_json(cert)
        {
          id: cert.id,
          hostname: cert.hostname,
          issuer: cert.issuer,
          not_before: cert.not_before&.iso8601,
          not_after: cert.not_after&.iso8601,
          revoked: cert.revoked?,
          revoked_at: cert.revoked_at&.iso8601,
          active: cert.active?,
          created_at: cert.created_at.iso8601,
          updated_at: cert.updated_at.iso8601
        }
      end
    end
  end
end
