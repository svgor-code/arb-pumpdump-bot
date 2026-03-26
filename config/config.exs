import Config

config :tesla, adapter: {Tesla.Adapter.Hackney, [recv_timeout: 40_000]}

config :bot, telegram_token: System.fetch_env!("BOT_TOKEN")

config :mnesia, dir: ".mnesia/#{Mix.env}/#{node()}"
