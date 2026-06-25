class ApplicationController < ActionController::Base
  helper_method :current_web_user, :web_signed_in?

  private

  def current_web_user
    @current_web_user ||= User.find_by(id: session[:user_id]) if session[:user_id]
  end

  def web_signed_in?
    current_web_user.present?
  end

  def require_web_auth
    redirect_to root_path, alert: "Faça login para continuar." unless web_signed_in?
  end
end
