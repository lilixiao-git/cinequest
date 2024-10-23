class ApplicationController < ActionController::Base
  before_action :configure_permitted_parameters, if: :devise_controller?

  def update_resource(resource, params)
    if params[:avatar].present?
      upload_result = Cloudinary::Uploader.upload(params[:avatar].tempfile.path)
      public_id = upload_result['public_id']

      params[:avatar] = public_id
    end

    if params[:current_password].blank?
      resource.update(params.except(:current_password))
    else
      resource.update_with_password(params)
    end
  end

  protected

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [:username, :name, :avatar])
    devise_parameter_sanitizer.permit(:account_update, keys: [:username, :name, :avatar])
  end
end
