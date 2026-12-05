require "net/http"
require "rexml/document"

# SuperSaaS の無料 API から、予約の空き枠を FullCalendar のイベントとして取り出す。
# スケジュールの ID とパスワードは環境変数 SUPERSAAS_SCHEDULE_ID と SUPERSAAS_PASSWORD から読む。
class Availability
  HOST = "www.supersaas.com".freeze

  # スケジュールの ID かパスワードが設定されていないときに投げる例外。
  class NotConfigured < StandardError; end

  # API への問い合わせに失敗したときに投げる例外。
  class RequestFailed < StandardError; end

  # 問い合わせ中に起こりうる通信の例外。
  NETWORK_ERRORS = [ SocketError, SystemCallError, Timeout::Error, OpenSSL::SSL::SSLError, Net::HTTPBadResponse ].freeze

  # 空き枠を取り出すオブジェクトを作る。
  #
  # schedule_id:: SuperSaaS のスケジュールの ID
  # password:: SuperSaaS の管理者パスワード
  # fetch:: URI を受け取って Net::HTTPResponse を返す手続き (テストで差し替える)
  # 戻り値:: Availability
  def initialize(schedule_id: ENV["SUPERSAAS_SCHEDULE_ID"], password: ENV["SUPERSAAS_PASSWORD"],
                 fetch: ->(uri) { Net::HTTP.get_response(uri) })
    @schedule_id = schedule_id
    @password = password
    @fetch = fetch
  end

  # スケジュールの ID とパスワードが設定されているかどうかを返す。
  #
  # 戻り値:: 設定されていれば true
  def configured?
    @schedule_id.present? && @password.present?
  end

  # 指定した日から最大 100 件の空き枠を、FullCalendar のイベントの形で返す。
  #
  # start:: 取り出し始める日 ("2014-06-01" など)
  # 戻り値:: { title:, start:, end: } の配列
  def find_by_from_time(start)
    raise NotConfigured, "SUPERSAAS_SCHEDULE_ID と SUPERSAAS_PASSWORD を設定してください" unless configured?

    response = begin
      @fetch.call(free_slots_uri(start))
    rescue *NETWORK_ERRORS => e
      raise RequestFailed, "SuperSaaS に接続できませんでした: #{e.message}"
    end
    raise RequestFailed, "SuperSaaS がエラーを返しました: #{response.code}" unless response.is_a?(Net::HTTPSuccess)

    parse(response.body)
  end

  # 空き枠を問い合わせる URI を組み立てる。
  #
  # start:: 取り出し始める日
  # 戻り値:: URI::HTTPS
  def free_slots_uri(start)
    query = URI.encode_www_form(from: "#{start} 00:00:00", maxresults: 100, password: @password)
    URI::HTTPS.build(host: HOST, path: "/api/free/#{ERB::Util.url_encode(@schedule_id)}.xml", query: query)
  end

  private

  # API の XML を FullCalendar のイベントの配列にする。
  #
  # xml:: API の応答の本文
  # 戻り値:: { title:, start:, end: } の配列
  def parse(xml)
    REXML::Document.new(xml).root.elements.map do |slot|
      { title: slot.elements["title"]&.text, start: slot.attribute("start").to_s, end: slot.attribute("finish").to_s }
    end
  end
end
