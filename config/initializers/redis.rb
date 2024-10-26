require 'redis'

REDIS_URL = ENV['REDIS_TLS_URL'] || 'rediss://:p7e3023ed43f38b15fbc5a46d40f1c469777f218ca6c207310b78caa0a63a22e5@ec2-54-72-141-51.eu-west-1.compute.amazonaws.com:6380'

$redis = Redis.new(url: REDIS_URL, ssl_params: { verify_mode: OpenSSL::SSL::VERIFY_PEER })