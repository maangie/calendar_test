# calendar_test

[FullCalendar](https://fullcalendar.io/) 2.0.0 で週表示のカレンダーを描き、[SuperSaaS](https://www.supersaas.com/) の予約の空き枠を表示します。

## 使い方

```sh
% bin/setup --skip-server
% SUPERSAAS_SCHEDULE_ID=... SUPERSAAS_PASSWORD=... bin/rails server
```

http://localhost:3000/sample_calendar/index を開きます。
環境変数が無いときは、空き枠の無いカレンダーを表示します。

## テスト

```sh
% bin/rails test
% bin/rails test:system  # Chrome と、CDN (cdnjs) への接続が必要
```

テストでは SuperSaaS に問い合わせず、決まった応答を返す偽物を使います。
