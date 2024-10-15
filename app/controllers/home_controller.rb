class HomeController < ApplicationController
  def index
    @random_movies = Content.order("RANDOM()").limit(4)
  end
end
