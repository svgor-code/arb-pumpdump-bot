defmodule Bot.Broadcaster do
  alias Bot.Subscribers
  alias Bot.SubscriberSettings
  alias Bot.AlertHistory
  alias Bot.AlertBot.Texts

  def broadcast_alert(exchange, symbol, change_pct, interval_min) do
    token = Application.fetch_env!(:bot, :telegram_token)
    text = Texts.alert(exchange, symbol, change_pct, interval_min)

    Subscribers.all()
    |> Enum.filter(fn chat_id ->
      matches_settings?(chat_id, exchange, interval_min, change_pct) and
        AlertHistory.can_send?(chat_id, exchange, symbol, interval_min)
    end)
    |> Enum.each(fn chat_id ->
      case Telegram.Api.request(token, "sendMessage", chat_id: chat_id, text: text) do
        {:ok, _} -> AlertHistory.record_sent(chat_id, exchange, symbol, interval_min)
        _ -> :error
      end
    end)
  end

  defp matches_settings?(chat_id, exchange, interval_min, change_pct) do
    settings = SubscriberSettings.get(chat_id)

    threshold_matching = Enum.min(settings.threshold_percent) <= change_pct

    exchange in settings.exchanges and
      interval_min in settings.interval_minutes and
      threshold_matching
  end
end
