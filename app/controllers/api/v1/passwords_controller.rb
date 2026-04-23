# frozen_string_literal: true

module Api
  module V1
    class PasswordsController < Devise::PasswordsController
      respond_to :json

      skip_before_action :authenticate_user!, only: %i[forgot reset update]

      def forgot
        return render json: { error: 'Email not present' } if forgot_params['email'].blank?

        user = User.find_by(email: forgot_params['email'])

        if user.present?
          render json: { message: 'Email has been sent' }, status: :ok
        else
          render json: { error: ['Email address not found. Please check and try again.'] }, status: :not_found
        end
      end

      def update
        self.resource = resource_class.reset_password_by_token(resource_params)
        yield resource if block_given?

        if resource.valid?
          resource.unlock_access! if unlockable?(resource)

          if Devise.sign_in_after_reset_password
            resource.after_database_authentication
          else
            render json: { message: 'There is an error while updating your password' }, status: :unprocessable_entity
          end
          render json: { message: 'Password has been updated' }, status: :ok

        else
          set_minimum_password_length
          render json: { message: 'Something went wrong' }, status: :not_found
        end
      end

      private

      def forgot_params
        params.require(:user).permit(:email)
      end

      def reset_params
        params.require(:user).permit(:email, :token, :password)
      end
    end
  end
end
