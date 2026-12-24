require "test_helper"

class Admin::TicketDesignsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = User.take
    @user.update!(role: :admin)
  end

  test "admin sees a sample PDF of each design" do
    sign_in_as(@user)

    TicketDesigns.all.each_key do |key|
      get admin_ticket_design_path(key)

      assert_response :success
      assert_equal "application/pdf", response.media_type
      assert_match(/\Ainline/, response.headers["Content-Disposition"])
    end
  end

  test "unknown design is not found" do
    sign_in_as(@user)
    get admin_ticket_design_path("nope")

    assert_response :not_found
  end

  test "non-admins cannot see samples" do
    @user.update!(role: :viewer)
    sign_in_as(@user)
    get admin_ticket_design_path(TicketDesigns::DEFAULT)

    assert_redirected_to admin_root_path
  end

  test "signed-out visitors cannot see samples" do
    get admin_ticket_design_path(TicketDesigns::DEFAULT)

    assert_redirected_to admin_new_session_path
  end
end
