require "test_helper"

class CinetuneControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get cinetune_index_url
    assert_response :success
  end

  test "should get choose" do
    get cinetune_choose_url
    assert_response :success
  end

  test "should get recommend" do
    get cinetune_recommend_url
    assert_response :success
  end
end
