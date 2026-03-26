defmodule Bot do
  use Application

  @impl true
  def start(_start_type, _start_args) do
    IO.inspect(node(), label: "Current node")

    Memento.stop()
    Memento.Schema.create([node() | Node.list()])
    Memento.start()

    :timer.sleep(100)

    Memento.Table.create(Bot.Subscribers)
    Memento.Table.create(Bot.SubscriberSettings)
    Memento.Table.create(Bot.AlertHistory)

    token = Application.get_env(:bot, :telegram_token)
    IO.inspect(token)

    setup_bot_commands(token)

    children = [
      Bot.Subscribers,
      Bot.SubscriberSettings,
      Bot.AlertHistory,
      {Telegram.Poller, bots: [{Bot.AlertBot, [token: token, max_bot_concurrency: 100]}]}
    ]

    Supervisor.start_link(children, strategy: :one_for_one)
  end

  defp setup_bot_commands(token) do
    commands =
      Jason.encode!(%{
        commands: [
          %{command: "start", description: "🚀 Старт"},
          %{command: "settings", description: "⚙️ Настройки"}
        ]
      })

    Telegram.Api.request(token, "setMyCommands", commands)
  rescue
    _ -> :ok
  end
end
