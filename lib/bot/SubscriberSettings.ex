defmodule Bot.SubscriberSettings do
  use GenServer

  use Memento.Table,
    attributes: [:chat_id, :exchanges, :interval_minutes, :threshold_percent],
    type: :set

  @exchanges ["binance", "mexc", "kucoin", "okx", "bybit"]
  @intervals [1, 3, 5, 7, 15]
  @thresholds [3.0, 5.0, 7.0, 9.0]

  def exchanges, do: @exchanges
  def intervals, do: @intervals
  def thresholds, do: @thresholds

  def start_link(_), do: GenServer.start_link(__MODULE__, [], name: __MODULE__)

  def init(_) do
    {:ok, []}
  end

  def get(chat_id) do
    case Memento.transaction(fn ->
           case Memento.Query.read(Bot.SubscriberSettings, chat_id) do
             nil -> default_settings(chat_id)
             settings -> settings
           end
         end) do
      {:ok, settings} -> settings
      _ -> default_settings(chat_id)
    end
  end

  def set_exchanges(chat_id, exchanges) do
    valid_exchanges = Enum.filter(exchanges, &(&1 in @exchanges))
    settings = get(chat_id)
    IO.inspect(valid_exchanges, label: "valid_exchanges")

    Memento.transaction(fn ->
      updated = %{settings | exchanges: valid_exchanges}
      Memento.Query.write(updated)
      updated
    end)
  end

  def set_interval(chat_id, minutes) when minutes in @intervals do
    settings = get(chat_id)

    new_intervals =
      if minutes in settings.interval_minutes do
        List.delete(settings.interval_minutes, minutes)
      else
        [minutes | settings.interval_minutes]
      end

    Memento.transaction(fn ->
      updated = %{settings | interval_minutes: new_intervals}
      Memento.Query.write(updated)
    end)
  end

  def set_interval(_chat_id, _minutes), do: {:error, :invalid_interval}

  def set_threshold(chat_id, threshold) when threshold in @thresholds do
    settings = get(chat_id)

    new_thresholds =
      if threshold in settings.threshold_percent do
        List.delete(settings.threshold_percent, threshold)
      else
        [threshold | settings.threshold_percent]
      end

    Memento.transaction(fn ->
      updated = %{settings | threshold_percent: new_thresholds}
      Memento.Query.write(updated)
    end)
  end

  def set_threshold(_chat_id, _threshold), do: {:error, :invalid_threshold}

  defp default_settings(chat_id) do
    %Bot.SubscriberSettings{
      chat_id: chat_id,
      exchanges: @exchanges,
      interval_minutes: [5],
      threshold_percent: [5.0]
    }
  end
end
