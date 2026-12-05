require "test_helper"

# AvailabilityController のテスト。元の spec/controllers/availability_controller_spec.rb を minitest に移したもの。
class AvailabilityControllerTest < ActionDispatch::IntegrationTest
  # FullCalendar が渡す start (日時) の日付の部分で問い合わせ、イベントの JSON を返すことを確かめる。
  #
  # 戻り値:: なし
  test "空き枠をイベントの JSON で返す" do
    requested = nil
    xml = FakeSupersaas.free_xml([ { title: "空き", start: "2014-06-02 10:00", finish: "2014-06-02 11:00" } ])
    availability = Availability.new(schedule_id: "schedule", password: "secret",
                                    fetch: ->(uri) { requested = uri; FakeSupersaas.response(xml) })

    FakeSupersaas.with_availability(availability) do
      get availability_get_url, params: { start: "2014-06-01T00:00:00+09:00" }
    end

    assert_response :success
    assert_equal [ { "title" => "空き", "start" => "2014-06-02 10:00", "end" => "2014-06-02 11:00" } ],
                 response.parsed_body
    assert_equal "2014-06-01 00:00:00", URI.decode_www_form(requested.query).to_h["from"]
  end

  # 設定が無ければ 503 を返すことを確かめる。
  #
  # 戻り値:: なし
  test "設定が無ければ 503 を返す" do
    FakeSupersaas.with_availability(Availability.new(schedule_id: nil, password: nil)) do
      get availability_get_url, params: { start: "2014-06-01" }
    end

    assert_response :service_unavailable
    assert_match "SUPERSAAS_SCHEDULE_ID", response.parsed_body["error"]
  end

  # 問い合わせに失敗したら 502 を返すことを確かめる。
  #
  # 戻り値:: なし
  test "問い合わせに失敗したら 502 を返す" do
    availability = Availability.new(schedule_id: "schedule", password: "secret",
                                    fetch: ->(_uri) { raise SocketError, "getaddrinfo failed" })

    FakeSupersaas.with_availability(availability) do
      get availability_get_url, params: { start: "2014-06-01" }
    end

    assert_response :bad_gateway
  end
end
