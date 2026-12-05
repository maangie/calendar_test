require "application_system_test_case"

# ブラウザでカレンダーを開き、空き枠がイベントとして表示されることを確かめるテスト。
# FullCalendar などは CDN から読むので、cdnjs に接続できる必要がある。
class SampleCalendarTest < ApplicationSystemTestCase
  # 今週の空き枠が、週表示のカレンダーにイベントとして表示されることを確かめる。
  #
  # 戻り値:: なし
  test "空き枠をカレンダーに表示する" do
    # カレンダーは日本時間 (Asia/Tokyo) で日曜始まりの今週を表示する
    day = Time.current.in_time_zone("Asia/Tokyo").to_date.beginning_of_week(:sunday) + 2.days
    slots = [ { title: "相談の空き枠", start: "#{day} 10:00:00", finish: "#{day} 11:00:00" } ]

    FakeSupersaas.with_availability(FakeSupersaas.availability(slots)) do
      visit sample_calendar_index_url

      assert_selector "#calendar .fc-view-agendaWeek"
      assert_selector "#calendar .fc-event", text: "相談の空き枠"
    end
  end
end
