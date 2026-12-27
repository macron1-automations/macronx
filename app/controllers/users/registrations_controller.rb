module Users
  class RegistrationsController < Devise::RegistrationsController
    before_action :ensure_signups_enabled, only: %i[new create]

    private

    def ensure_signups_enabled
      return if User.signups_enabled?

      redirect_to new_user_session_path, alert: "Signups are currently disabled."
    end
  end
end
