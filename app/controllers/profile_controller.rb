class ProfileController < ApplicationController
  before_action :require_web_auth

  def show
    @mcp_url = "#{request.base_url}/mcp"
  end

  def regenerate_key
    current_web_user.regenerate_api_key!
    redirect_to profile_path, notice: "Nova API key gerada. Atualize a configuração do seu cliente MCP."
  end
end
