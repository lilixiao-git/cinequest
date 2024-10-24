module ApplicationHelper
  def genre_image_path(genre_name)
    asset_path("#{genre_name.downcase}.jpg")
  end

  def valid_image_url?(url)
    uri = URI.parse(url)
    response = Net::HTTP.get_response(uri)
    response.is_a?(Net::HTTPSuccess)
  rescue
    false
  end
end
