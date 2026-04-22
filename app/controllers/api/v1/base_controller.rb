module Api
  module V1
    class BaseController < ActionController::API
      before_action :authenticate_with_bearer_token!

      private

      def current_user
        Current.user
      end

      def authenticate_with_bearer_token!
        token = bearer_token
        session_record = Session.find_by(token: token) if token.present?
        if session_record&.expired?
          session_record.destroy
          render json: { error: "Unauthorized" }, status: :unauthorized
          return
        end

        if session_record
          Current.session = session_record
        else
          render json: { error: "Unauthorized" }, status: :unauthorized
        end
      end

      def bearer_token
        auth = request.headers["Authorization"].to_s
        return unless auth.start_with?("Bearer ")

        auth.sub(/\ABearer\s+/i, "").strip.presence
      end
    end
  end
end
