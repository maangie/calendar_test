require "test_helper"

# Availability のテスト。
class AvailabilityTest < ActiveSupport::TestCase
  # 空き枠を問い合わせる URI に、開始日時・件数・パスワードが入ることを確かめる。
  #
  # 戻り値:: なし
  test "空き枠を問い合わせる URI を組み立てる" do
    uri = Availability.new(schedule_id: "my schedule", password: "p@ss").free_slots_uri("2014-06-01")

    assert_equal "https://www.supersaas.com/api/free/my%20schedule.xml", "#{uri.scheme}://#{uri.host}#{uri.path}"
    assert_equal({ "from" => "2014-06-01 00:00:00", "maxresults" => "100", "password" => "p@ss" },
                 URI.decode_www_form(uri.query).to_h)
  end

  # API の XML を FullCalendar のイベントの形にすることを確かめる。
  #
  # 戻り値:: なし
  test "空き枠を FullCalendar のイベントの形で返す" do
    availability = FakeSupersaas.availability([
      { title: "空き", start: "2014-06-02 10:00", finish: "2014-06-02 11:00" },
      { title: "空き", start: "2014-06-03 13:00", finish: "2014-06-03 14:30" }
    ])

    assert_equal [ { title: "空き", start: "2014-06-02 10:00", end: "2014-06-02 11:00" },
                   { title: "空き", start: "2014-06-03 13:00", end: "2014-06-03 14:30" } ],
                 availability.find_by_from_time("2014-06-01")
  end

  # 設定が無ければ問い合わせずに NotConfigured を投げることを確かめる。
  #
  # 戻り値:: なし
  test "設定が無ければ NotConfigured を投げる" do
    availability = Availability.new(schedule_id: nil, password: nil, fetch: ->(_uri) { flunk "問い合わせてはいけない" })

    assert_raises(Availability::NotConfigured) { availability.find_by_from_time("2014-06-01") }
  end

  # API のエラーや接続の失敗では RequestFailed を投げることを確かめる。
  #
  # 戻り値:: なし
  test "API のエラーや接続の失敗では RequestFailed を投げる" do
    [ ->(_uri) { FakeSupersaas.response("Unauthorized", code: "401") }, ->(_uri) { raise Errno::ECONNRESET } ]
      .each do |fetch|
        availability = Availability.new(schedule_id: "schedule", password: "secret", fetch: fetch)

        assert_raises(Availability::RequestFailed) { availability.find_by_from_time("2014-06-01") }
      end
  end
end
