# SuperSaaS API の代わりに決まった応答を返す、テスト用の部品。
module FakeSupersaas
  # 空き枠の API の応答 (XML) を組み立てる。
  #
  # slots:: { title:, start:, finish: } の配列
  # 戻り値:: XML の文字列
  def self.free_xml(slots)
    items = slots.map do |slot|
      %(<slot start="#{slot[:start]}" finish="#{slot[:finish]}"><title>#{slot[:title]}</title></slot>)
    end
    %(<?xml version="1.0" encoding="UTF-8"?><slots>#{items.join}</slots>)
  end

  # 本文を持つ Net::HTTP の応答を作る。
  #
  # body:: 応答の本文
  # code:: ステータスコード
  # 戻り値:: Net::HTTPResponse
  def self.response(body, code: "200")
    response = Net::HTTPResponse::CODE_TO_OBJ.fetch(code).new("1.1", code, "")
    response.instance_variable_set(:@read, true)
    response.body = body
    response
  end

  # 決まった空き枠を返す Availability を作る。
  #
  # slots:: 応答に含める空き枠
  # 戻り値:: Availability
  def self.availability(slots)
    Availability.new(schedule_id: "schedule", password: "secret", fetch: ->(_uri) { response(free_xml(slots)) })
  end

  # ブロックの間だけ、AvailabilityController が使う Availability を差し替える。
  #
  # availability:: 代わりに使う Availability
  # 戻り値:: ブロックの戻り値
  def self.with_availability(availability)
    original = AvailabilityController.availability_factory
    AvailabilityController.availability_factory = -> { availability }
    yield
  ensure
    AvailabilityController.availability_factory = original
  end
end
