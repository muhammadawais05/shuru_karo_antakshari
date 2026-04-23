# frozen_string_literal: true

module Api
  module V1
    class RegistrationsController < Devise::RegistrationsController
      include RackSessionFix
      skip_before_action :authenticate_user!, only: %i[ create ]
      before_action :configure_sign_up_params, only: [:create]
      respond_to :json

      def respond_with(resource, _opts = {})
        if request.method == "POST" && resource.persisted?
          render json: {
            status: {code: 200, message: "Signed up sucessfully."},
            data: resource
          }, status: :ok
        elsif request.method == "DELETE"
          render json: {
            status: { code: 200, message: "Account deleted successfully."}
          }, status: :ok
        else
          render json: {
            status: {code: 422, message: resource.errors.full_messages.first}
          }, status: :unprocessable_entity
        end
      end

      private

      def configure_sign_up_params
        devise_parameter_sanitizer.permit(:sign_up, keys: [:name, :username, :nickname, :email, :password, :password_confirmation, :phone_number, :device_id])
      end
    end
  end
end
