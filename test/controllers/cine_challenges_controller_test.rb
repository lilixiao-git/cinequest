require "test_helper"

class CineChallengesControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get cine_challenges_index_url
    assert_response :success
  end
end
