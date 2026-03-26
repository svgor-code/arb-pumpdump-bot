defmodule Bot.AlertBot do
  use Telegram.ChatBot
  alias Bot.AlertBot.{Handlers, Keyboards, Texts}

  @impl true
  def init(_chat), do: {:ok, %{}}

  @impl true
  def handle_update(
        %{"message" => %{"text" => "/start", "chat" => %{"id" => chat_id}}},
        token,
        state
      ) do
    Bot.Subscribers.add(chat_id)
    Bot.SubscriberSettings.get(chat_id)

    Telegram.Api.request(token, "sendMessage",
      chat_id: chat_id,
      text: "Hello.",
      reply_markup: Keyboards.main_menu()
    )

    {:ok, state}
  end

  @impl true
  def handle_update(
        %{"message" => %{"text" => "⚙️ Настройки", "chat" => %{"id" => chat_id}}},
        token,
        state
      ) do
    settings = Bot.SubscriberSettings.get(chat_id)

    Telegram.Api.request(token, "sendMessage",
      chat_id: chat_id,
      text: Texts.settings(settings),
      parse_mode: "HTML",
      reply_markup: Keyboards.settings()
    )

    {:ok, state}
  end

  @impl true
  def handle_update(
        %{
          "callback_query" => %{
            "id" => cb_id,
            "data" => data,
            "message" => %{"message_id" => msg_id, "chat" => %{"id" => chat_id}}
          }
        },
        token,
        state
      ) do
    Handlers.handle_callback(data, chat_id, msg_id, token)
    Telegram.Api.request(token, "answerCallbackQuery", callback_query_id: cb_id)
    {:ok, state}
  end

  @impl true
  def handle_update(_update, _token, state), do: {:ok, state}
end
