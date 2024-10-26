require 'redis'

REDIS_URL = ENV['HEROKU_REDIS_BRONZE_TLS_URL']

$redis = Redis.new(url: REDIS_URL, ssl_params: { verify_mode: OpenSSL::SSL::VERIFY_PEER })