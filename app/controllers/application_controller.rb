class ApplicationController < ActionController::Base
  before_action :configure_permitted_parameters, if: :devise_controller?

  allow_browser versions: :modern

  def update_resource(resource, params)
    if params[:avatar].present?
      upload_result = Cloudinary::Uploader.upload(params[:avatar].path)
      resource.update(avatar: upload_result['public_id'])
    end
    resource.update(params)
  end

  protected

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [:username, :name, :avatar])
    devise_parameter_sanitizer.permit(:account_update, keys: [:username, :name, :avatar])
  end
end
