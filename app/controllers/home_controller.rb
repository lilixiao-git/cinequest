class HomeController < ApplicationController
  def index
    @contents = Content.all  # Fetch all contents or whatever logic you have
  end
end
