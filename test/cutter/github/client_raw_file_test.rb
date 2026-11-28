# frozen_string_literal: true

require "test_helper"
require "support/client_test_case"

class GitHubClientRawFileTest < ClientTestCase
  TAGGED = "2" * 40
  LINE = "GET #{REPO}/contents/CHANGELOG.md?ref=#{TAGGED}".freeze

  def test_asks_for_the_raw_media_type
    stand_in.raw(LINE, "- Added.")
    client.file("CHANGELOG.md", TAGGED)

    assert_equal "application/vnd.github.raw+json", request(0).headers["accept"]
  end

  def test_reads_a_file_of_more_than_a_megabyte_whole
    stand_in.raw(LINE, "x" * 1_048_577)

    assert_equal 1_048_577, client.file("CHANGELOG.md", TAGGED).size
  end
end
