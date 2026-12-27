# frozen_string_literal: true

require "test_helper"
require "support/client_test_case"

class GitHubClientBytesTest < ClientTestCase
  def test_reads_a_files_bytes_as_github_has_them
    stand_in.raw("GET #{REPO}/contents/page.txt?ref=main", [45, 32, 255, 46].pack("C*"))

    assert_equal [45, 32, 255, 46], client.bytes("page.txt", "main").bytes
  end
end
