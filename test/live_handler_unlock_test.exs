defmodule Bonfire.Encrypt.LiveHandlerUnlockTest do
  @moduledoc """
  On the admin page of a secret, the `unlock` event tells everyone listening to that secret which user was unlocked.
  """

  use Bonfire.Encrypt.ConnCase, async: false

  import Bonfire.UI.Common.Testing.Helpers, only: [conn: 1]
  import Bonfire.Me.Fake

  alias Bonfire.Encrypt.Secret

  test "unlock tells the secret's listeners which user unlocked" do
    account = fake_account!()
    me = fake_user!(account)
    secret = Secret.insert!(%{id: me.id, creator_key: "unlock-key"})
    unlocked_user_id = fake_user!().id

    Bonfire.Encrypt.PubSub.subscribe!(secret.id)

    {:ok, view, _html} =
      live(conn(user: me, account: account), "/encrypt/admin/#{secret.id}?key=unlock-key")

    # the page renders with the secret before the event (positive control)
    assert render(view) =~ "Managing Secret"

    render_hook(view, "unlock", %{"id" => unlocked_user_id})

    assert_receive {:unlocked, ^unlocked_user_id}
  end
end
