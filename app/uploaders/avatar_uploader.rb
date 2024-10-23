class AvatarUploader < CarrierWave::Uploader::Base
  include Cloudinary::CarrierWave

  version :thumbnail do
    process resize_to_fit: [50, 50]
  end

  version :profile do
    process resize_to_fit: [150, 150]
  end
end
