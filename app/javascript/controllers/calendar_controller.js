import { Controller } from "@hotwired/stimulus"

/**
 * FullCalendar 2 (CDN から読んだ jQuery プラグイン) で週表示のカレンダーを描き、空き枠を表示するコントローラ。
 * 元は CoffeeScript の $(-> ...) で書いていたものを Stimulus で書き直している。
 */
export default class extends Controller {
  static values = { eventsUrl: String }

  /**
   * カレンダーを描く。
   * @returns {void}
   */
  connect = () => {
    window.jQuery(this.element).fullCalendar({
      lang: "ja",
      header: { right: "agendaDay agendaWeek month today prev next" },
      timezone: "Asia/Tokyo",
      defaultView: "agendaWeek",
      eventSources: [this.eventsUrlValue],
    })
  }

  /**
   * Turbo で画面を離れるときにカレンダーを片付ける。
   * @returns {void}
   */
  disconnect = () => {
    window.jQuery(this.element).fullCalendar("destroy")
  }
}
