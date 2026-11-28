# frozen_string_literal: true

require "test_helper"
require "open3"
require "cutter/credentials"

class CredentialsTest < Minitest::Test
  QUESTION = "protocol=https\nhost=github.com\n\n"

  def initialize(name)
    super
    @credentials = Cutter::Credentials.new("secret-token", "https://github.com")
  end

  def test_gives_git_the_token_with_the_user_name_github_takes
    assert_equal ["username=x-access-token", "password=secret-token"], fill.lines(chomp: true).grep(/\A(user|pass)/)
  end

  def test_keeps_the_token_off_gits_command_line
    refute_match(/secret-token/, @credentials.with { it.join(" ") })
  end

  def test_deletes_the_token_once_git_is_done
    store = @credentials.with { it.last[/--file=(.*)\z/, 1].delete("\\") }

    refute_path_exists store
  end

  private

  # Returns git's answer when it asks its credential helpers for GitHub's.
  def fill
    @credentials.with do |config|
      Open3.capture2({ "GIT_TERMINAL_PROMPT" => "0" }, "git", *config, "credential", "fill", stdin_data: QUESTION).first
    end
  end
end
