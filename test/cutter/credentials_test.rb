# frozen_string_literal: true

require "test_helper"
require "open3"
require "tmpdir"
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

  def test_asks_no_credential_helper_the_machine_configured
    Dir.mktmpdir do |home|
      other = File.join(home, "gitconfig")
      File.write(other, %([credential]\n\thelper = "!echo username=other; echo password=other"\n))

      answer = fill("GIT_CONFIG_GLOBAL" => other, "GIT_CONFIG_NOSYSTEM" => "1")

      assert_equal ["username=x-access-token", "password=secret-token"], answer.lines(chomp: true).grep(/\A(user|pass)/)
    end
  end

  def test_gives_git_the_token_for_a_server_with_a_port_of_its_own
    credentials = Cutter::Credentials.new("secret-token", "https://github.example.com:8443")
    answer = fill({}, credentials, QUESTION.sub("github.com", "github.example.com:8443"))

    assert_equal ["username=x-access-token", "password=secret-token"], answer.lines(chomp: true).grep(/\A(user|pass)/)
  end

  private

  # Returns git's answer when it asks its credential helpers for GitHub's, or
  # for the host that `question` names.
  def fill(variables = {}, credentials = @credentials, question = QUESTION)
    credentials.with do |config|
      Open3.capture2({ "GIT_TERMINAL_PROMPT" => "0" }.merge(variables), "git", *config, "credential", "fill",
                     stdin_data: question).first
    end
  end
end
