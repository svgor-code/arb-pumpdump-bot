defmodule Bot.Subscribers do
  use GenServer

  use Memento.Table,
    attributes: [:chat_id, :inserted_at],
    type: :set

  def start_link(_), do: GenServer.start_link(__MODULE__, [], name: __MODULE__)

  def init(_) do
    {:ok, []}
  end

  def add(chat_id) do
    Memento.transaction(fn ->
      case Memento.Query.read(Bot.Subscribers, chat_id) do
        nil ->
          Memento.Query.write(%Bot.Subscribers{chat_id: chat_id, inserted_at: DateTime.utc_now()})
          :ok

        _ ->
          :already_exists
      end
    end)
  end

  def member?(chat_id) do
    Memento.transaction(fn ->
      case Memento.Query.read(Bot.Subscribers, chat_id) do
        nil -> false
        _ -> true
      end
    end)
  end

  def remove(chat_id) do
    Memento.transaction(fn ->
      Memento.Query.delete(Bot.Subscribers, chat_id)
    end)
  end

  def all do
    case Memento.transaction(fn ->
           Memento.Query.all(__MODULE__)
         end) do
      {:ok, records} -> Enum.map(records, & &1.chat_id)
      _ -> []
    end
  end
end
