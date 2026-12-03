defmodule Bonfire.Encrypt.PubSub do
  alias Bonfire.Encrypt.Secret

  @pubsub Bonfire.Common.PubSub

  @doc """
  Subscribe to secret
  """
  def subscribe!(id) do
    :ok = Phoenix.PubSub.subscribe(@pubsub, Secret.topic(id))
  end

  @doc """
  Notifies PubSubtopic for the secret that it has been expired. All listeners should update
  their state for this secret.
  """
  def notify_expired(id) do
    Phoenix.PubSub.broadcast(@pubsub, Secret.topic(id), :expired)
  end

  @doc """
  Notifies PubSub topic for the secret that a user has been unlocked. All listeners receive it, but only that user should act on it.
  """
  def notify_unlocked(id, user_id) do
    Phoenix.PubSub.broadcast(@pubsub, Secret.topic(id), {:unlocked, user_id})
  end
end
