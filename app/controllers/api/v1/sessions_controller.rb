# frozen_string_literal: true

module Api
  module V1
    class SessionsController < Devise::SessionsController
      include RackSessionFix
      respond_to :json

      def respond_with(resource, _opts = {})
        if resource.persisted?

          render json: {
            status: { code: 200, message: 'Logged in successfully.' },
            data: resource.as_json(methods: :avatar_path)
          }, status: :ok
        else
          render json: { status: {code: 422, message: I18n.t("devise.failure.invalid") }}, status: 422
        end
      end

      def respond_to_on_destroy
        if current_user
          render json: {
            status: 200,
            message: "logged out successfully"
          }, status: :ok
        else
          render json: {
            status: 401,
            message: "Couldn't find an active session."
          }, status: :unauthorized
        end
      end
    end
  end
end
