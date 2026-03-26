defmodule Bot.AlertBot.Handlers do
  alias Bot.AlertBot.{Keyboards, Texts}
  alias Bot.SubscriberSettings

  def handle_callback("settings", chat_id, message_id, token) do
    settings = SubscriberSettings.get(chat_id)
    edit(token, chat_id, message_id, Texts.settings(settings), Keyboards.settings())
  end

  def handle_callback("exchanges", chat_id, message_id, token) do
    settings = SubscriberSettings.get(chat_id)

    edit(
      token,
      chat_id,
      message_id,
      "🏦 <b>Выберите биржи</b>",
      Keyboards.exchanges(settings.exchanges)
    )
  end

  def handle_callback("interval", chat_id, message_id, token) do
    settings = SubscriberSettings.get(chat_id)

    edit(
      token,
      chat_id,
      message_id,
      "⏱️ <b>Выберите интервал</b>",
      Keyboards.intervals(settings.interval_minutes)
    )
  end

  def handle_callback("threshold", chat_id, message_id, token) do
    settings = SubscriberSettings.get(chat_id)

    edit(
      token,
      chat_id,
      message_id,
      "📊 <b>Выберите порог</b>",
      Keyboards.thresholds(settings.threshold_percent)
    )
  end

  def handle_callback("exchange_" <> exchange, chat_id, message_id, token) do
    settings = SubscriberSettings.get(chat_id)
    new_exchanges = toggle(settings.exchanges, exchange)
    SubscriberSettings.set_exchanges(chat_id, new_exchanges)

    edit(
      token,
      chat_id,
      message_id,
      "🏦 <b>Выберите биржи</b>",
      Keyboards.exchanges(new_exchanges)
    )
  end

  def handle_callback("interval_" <> interval_str, chat_id, message_id, token) do
    interval = String.to_integer(interval_str)
    SubscriberSettings.set_interval(chat_id, interval)
    settings = SubscriberSettings.get(chat_id)

    edit(
      token,
      chat_id,
      message_id,
      "⏱️ <b>Выберите интервал</b>",
      Keyboards.intervals(settings.interval_minutes)
    )
  end

  def handle_callback("threshold_" <> threshold_str, chat_id, message_id, token) do
    threshold = threshold_str |> String.to_float() |> Float.round(1)
    SubscriberSettings.set_threshold(chat_id, threshold)
    settings = SubscriberSettings.get(chat_id)

    edit(
      token,
      chat_id,
      message_id,
      "📊 <b>Выберите порог</b>",
      Keyboards.thresholds(settings.threshold_percent)
    )
  end

  def handle_callback("back", chat_id, message_id, token) do
    handle_callback("settings", chat_id, message_id, token)
  end

  def handle_callback(_unknown, _chat_id, _message_id, _token), do: :ok

  # Хелперы

  defp edit(token, chat_id, message_id, text, keyboard) do
    Telegram.Api.request(token, "editMessageText",
      chat_id: chat_id,
      message_id: message_id,
      text: text,
      parse_mode: "HTML",
      reply_markup: keyboard
    )
  end

  defp toggle(list, item) do
    IO.inspect(list, label: "list")
    IO.inspect(item, label: "item")
    if item in list, do: List.delete(list, item), else: [item | list]
  end
end
