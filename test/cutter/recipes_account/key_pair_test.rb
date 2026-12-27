# frozen_string_literal: true

require "test_helper"
require "cutter/recipes_account/key_pair"

class RecipesKeyPairTest < Minitest::Test
  def test_says_what_kept_ssh_keygen_from_making_a_key
    error = assert_raises(Cutter::Unpublishable) { Cutter::RecipesAccount::KeyPair.generate("x", "/nowhere/key") }

    assert_match(/\Assh-keygen made no key: /, error.message)
  end

  def test_says_where_ssh_keygen_comes_from
    path = ENV.fetch("PATH")
    ENV["PATH"] = ""
    error = assert_raises(Cutter::Unpublishable) { Cutter::RecipesAccount::KeyPair.generate("x", "key") }

    assert_equal "found no ssh-keygen, which comes with OpenSSH and makes the key", error.message
  ensure
    ENV["PATH"] = path
  end
end
