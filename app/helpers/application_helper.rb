module ApplicationHelper
  def genre_image_path(genre_name)
    asset_path("#{genre_name.downcase}.jpg")
  end
end
