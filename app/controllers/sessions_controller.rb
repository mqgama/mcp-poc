class SessionsController < ApplicationController
  def new
    redirect_to profile_path if web_signed_in?
  end

  def create
    auth = request.env["omniauth.auth"]
    user = User.find_or_create_from_github(auth)
    session[:user_id] = user.id
    redirect_to profile_path
  end

  def destroy
    session.delete(:user_id)
    redirect_to root_path
  end

  def failure
    redirect_to root_path, alert: "Falha na autenticação com GitHub: #{params[:message]}"
  end
end
