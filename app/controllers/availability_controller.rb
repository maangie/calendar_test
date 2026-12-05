# SuperSaaS の空き枠を、FullCalendar のイベントの JSON として返すコントローラ。
class AvailabilityController < ApplicationController
  # Availability を作る手続き。テストで偽物に差し替える。
  class_attribute :availability_factory, default: -> { Availability.new }

  # GET /availability/get?start=2014-06-01
  # 指定した日からの空き枠を返す。設定が無ければ 503、問い合わせに失敗したら 502 を返す。
  #
  # 戻り値:: なし
  def get
    render json: availability_factory.call.find_by_from_time(params[:start].to_s.first(10))
  rescue Availability::NotConfigured => e
    render json: { error: e.message }, status: :service_unavailable
  rescue Availability::RequestFailed => e
    render json: { error: e.message }, status: :bad_gateway
  end
end
