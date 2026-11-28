# frozen_string_literal: true

require "test_helper"
require "support/client_test_case"

class GitHubClientFileTest < ClientTestCase
  TAGGED = "2" * 40

  def test_reads_a_files_text_at_a_commit
    contents("docs/CHANGELOG.md", ["## [Unreleased]\n\n- Écrit."].pack("m"))

    assert_equal "## [Unreleased]\n\n- Écrit.", client.file("docs/CHANGELOG.md", TAGGED)
  end

  def test_reads_text_as_utf_8_and_replaces_invalid_bytes
    contents("CHANGELOG.md", [[45, 32, 255, 46].pack("C*")].pack("m"))

    assert_equal "- �.", client.file("CHANGELOG.md", TAGGED)
  end

  def test_encodes_each_part_of_a_files_path
    client.file("my docs/CHANGELOG#1.md", TAGGED)

    assert_equal "GET #{REPO}/contents/my%20docs/CHANGELOG%231.md?ref=#{TAGGED}", request(0).line
  end

  def test_finds_no_file_where_github_finds_none
    assert_nil client.file("CHANGELOG.md", TAGGED)
  end

  private

  def contents(path, content)
    stand_in.on("GET #{REPO}/contents/#{path}?ref=#{TAGGED}", { encoding: "base64", content: })
  end
end
