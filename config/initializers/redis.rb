require 'redis'
require 'openssl'

# Ensure the Redis URL is correct
redis_url = ENV['HEROKU_REDIS_BRONZE_TLS_URL']

# Create a Redis client with SSL parameters
$redis = Redis.new(
  url: redis_url,
  ssl: true,
  ssl_params: {
    verify_mode: OpenSSL::SSL::VERIFY_NONE, # For testing, use VERIFY_NONE
    # You can add other SSL parameters if needed
  }
)

# Test the connection
begin
  puts $redis.ping # This should return "PONG"
rescue Redis::CannotConnectError => e
  puts "Redis connection error: #{e.message}"
end
