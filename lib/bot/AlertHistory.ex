defmodule Bot.AlertHistory do
  use GenServer

  use Memento.Table,
    attributes: [:key, :sent_at],
    type: :set

  def start_link(_), do: GenServer.start_link(__MODULE__, [], name: __MODULE__)

  def init(_) do
    schedule_cleanup()
    {:ok, []}
  end

  def can_send?(chat_id, exchange, symbol, interval_min) do
    key = {chat_id, exchange, symbol, interval_min}

    Memento.transaction(fn ->
      case Memento.Query.read(Bot.AlertHistory, key) do
        nil ->
          true

        record ->
          now = DateTime.utc_now()
          cooldown_seconds = interval_min * 60
          elapsed = DateTime.diff(now, record.sent_at, :second)
          elapsed >= cooldown_seconds
      end
    end)
    |> case do
      {:ok, result} -> result
      _ -> true
    end
  end

  def record_sent(chat_id, exchange, symbol, interval_min) do
    key = {chat_id, exchange, symbol, interval_min}

    Memento.transaction(fn ->
      Memento.Query.write(%Bot.AlertHistory{
        key: key,
        sent_at: DateTime.utc_now()
      })
    end)
  end

  def handle_info(:cleanup, state) do
    cleanup_old_records()
    schedule_cleanup()
    {:noreply, state}
  end

  defp cleanup_old_records do
    Memento.transaction(fn ->
      now = DateTime.utc_now()

      Bot.AlertHistory
      |> Memento.Query.all()
      |> Enum.filter(fn record ->
        {_, _, _, interval_min} = record.key
        cooldown_seconds = interval_min * 60
        elapsed = DateTime.diff(now, record.sent_at, :second)
        elapsed >= cooldown_seconds
      end)
      |> Enum.each(fn record ->
        Memento.Query.delete(Bot.AlertHistory, record.key)
      end)
    end)
  end

  defp schedule_cleanup do
    Process.send_after(self(), :cleanup, 60_000)
  end
end
