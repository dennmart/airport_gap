class DocsController < ApplicationController
  def index; end

  def swagger; end

  def openapi
    send_file Rails.root.join('config/openapi.json'), type: 'application/json', disposition: 'inline'
  end
end
