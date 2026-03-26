defmodule Bot.AlertBot.Keyboards do
  @back_button [%{text: "🔙 Назад", callback_data: "back"}]

  def main_menu do
    %{keyboard: [[%{text: "⚙️ Настройки"}]], resize_keyboard: true}
    |> Jason.encode!()
  end

  def settings do
    inline([
      [btn("🏦 Биржи", "exchanges"), btn("⏱️ Интервал", "interval")],
      [btn("📊 Порог", "threshold")]
      # [@back_button |> hd()]
    ])
  end

  def exchanges(selected) do
    Bot.SubscriberSettings.exchanges()
    |> toggle_buttons(selected, "exchange_", &"#{&1}")
    |> chunk_with_back(2)
  end

  def intervals(selected) do
    Bot.SubscriberSettings.intervals()
    |> toggle_buttons(selected, "interval_", &"#{&1} мин")
    |> chunk_with_back(3)
  end

  def thresholds(selected) do
    Bot.SubscriberSettings.thresholds()
    |> toggle_buttons(selected, "threshold_", &"#{&1}%")
    |> chunk_with_back(2)
  end

  defp toggle_buttons(items, selected, prefix, label_fn) do
    Enum.map(items, fn item ->
      mark = if item in selected, do: "✅ ", else: ""
      %{text: "#{mark}#{label_fn.(item)}", callback_data: "#{prefix}#{item}"}
    end)
  end

  defp chunk_with_back(buttons, size) do
    inline(Enum.chunk_every(buttons, size) ++ [@back_button])
  end

  defp inline(keyboard), do: %{inline_keyboard: keyboard} |> Jason.encode!()
  defp btn(text, data), do: %{text: text, callback_data: data}
end
