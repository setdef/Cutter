# frozen_string_literal: true

require "test_helper"
require "shellwords"
require "cutter/recipes/deploy_key"

class DeployKeyTest < Minitest::Test
  Hosts = Data.define(:lines)
  KEY = Cutter::Recipes::DeployKey.new("BEGIN\r\nprivate\r\nEND", Hosts.new("github.com ssh-ed25519 AAAA"))
  # What git gets, and ssh's words in it.
  SETTINGS = KEY.with(&:itself).freeze
  WORDS = Shellwords.split(SETTINGS.fetch(1).delete_prefix("core.sshCommand=")).freeze

  def test_hands_ssh_the_files_with_the_key_and_the_hosts
    texts = KEY.with { |settings| settings.fetch(1).scan(%r{/\S+/(?:key|hosts)\b}).map { File.read(it) } }

    assert_equal ["BEGIN\nprivate\nEND\n", "github.com ssh-ed25519 AAAA\n"], texts
  end

  def test_leaves_neither_file_behind
    refute_path_exists WORDS.fetch(4)
    refute_path_exists WORDS.last.delete_prefix("UserKnownHostsFile=")
  end

  def test_has_git_push_through_ssh_which_trusts_no_other_host_and_asks_nobody
    assert_equal ["-c", "-c", "url.git@github.com:.insteadOf=https://github.com/"], SETTINGS.values_at(0, 2, 3)
    assert_empty %w[none IdentitiesOnly=yes BatchMode=yes StrictHostKeyChecking=yes] - WORDS
  end

  def test_refuses_an_empty_key
    empty = Cutter::Recipes::DeployKey.new(" \n", nil)

    assert_equal "the secret with the deploy key is empty",
                 assert_raises(Cutter::Unpublishable) { empty.with { flunk } }.message
  end

  def test_shows_no_key_when_something_prints_it
    refute_includes KEY.inspect, "private"
  end
end
