defmodule Bot.AlertBot.Texts do
  def settings(settings) do
    exchanges = Enum.join(settings.exchanges, ", ")
    intervals = settings.interval_minutes |> Enum.map(&"#{&1} мин") |> Enum.join(", ")
    thresholds = settings.threshold_percent |> Enum.map(&"#{&1}%") |> Enum.join(", ")

    """
    ⚙️ <b>Ваши настройки</b>

    🏦 Биржи: #{exchanges}
    ⏱️ Интервал: #{intervals}
    📊 Порог: #{thresholds}
    """
  end

  def alert(exchange, symbol, change_pct, interval_min) do
    direction = if change_pct > 0, do: "🚀", else: "🔴"

    "#{direction} #{String.upcase(symbol)} на #{exchange}\n" <>
      "Изменение: #{Float.round(change_pct, 2)}% за #{interval_min} мин"
  end
end
