
class ApplicationController < ActionController::Base
  allow_browser versions: :modern

  before_action :configure_permitted_parameters, if: :devise_controller?

  add_flash_types :success, :error, :warning, :info

  protected

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(
      :sign_up,
      keys: [ :full_name, :address, :city, :postal_code, :province_id ]
    )

    devise_parameter_sanitizer.permit(
      :account_update,
      keys: [ :full_name, :address, :city, :postal_code, :province_id ]
    )
  end
end
