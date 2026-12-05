require "test_helper"

# SampleCalendarController のテスト。
class SampleCalendarControllerTest < ActionDispatch::IntegrationTest
  # カレンダーの要素と、FullCalendar と空き枠の URL の設定があることを確かめる。
  #
  # 戻り値:: なし
  test "カレンダーの画面を表示する" do
    get sample_calendar_index_url

    assert_response :success
    assert_select "#calendar[data-controller=calendar][data-calendar-events-url-value=?]", availability_get_path
    assert_select "script[src$=?]", "fullcalendar/2.0.0/fullcalendar.min.js"
    assert_select "script[src$=?]", "jquery/2.1.1/jquery.min.js"
  end
end
