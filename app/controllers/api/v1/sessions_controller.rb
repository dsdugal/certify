module Api
  module V1
    class SessionsController < ActionController::API
      include ActionController::RateLimiting

      rate_limit to: 10, within: 3.minutes, only: :create,
        with: -> { render json: { error: "Too many requests." }, status: :too_many_requests }

      def create
        permitted = params.permit(:email_address, :password)
        user = User.authenticate_by(
          email_address: permitted[:email_address].to_s.strip.downcase,
          password: permitted[:password]
        )
        unless user
          render json: { error: "Invalid credentials." }, status: :unauthorized
          return
        end

        session_record = user.sessions.create!(
          user_agent: request.user_agent,
          ip_address: request.remote_ip
        )
        render json: { token: session_record.token }, status: :created
      end

      def destroy
        token = bearer_token
        session_record = Session.find_by(token: token) if token.present?
        unless session_record && !session_record.expired?
          render json: { error: "Unauthorized" }, status: :unauthorized
          return
        end

        session_record.destroy!
        head :no_content
      end

      private

      def bearer_token
        auth = request.headers["Authorization"].to_s
        return unless auth.start_with?("Bearer ")

        auth.sub(/\ABearer\s+/i, "").strip.presence
      end
    end
  end
end
