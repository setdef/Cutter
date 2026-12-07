# frozen_string_literal: true

require "test_helper"
require "support/download_test_case"

class GitHubSignedLinkTest < DownloadTestCase
  SIGNED = "/signed/invoice-1.2.0.gem"

  def test_gives_the_bytes_from_where_github_sends_them
    sign

    assert_equal "gem bytes", bytes
  end

  def test_sends_no_token_to_where_github_sends_the_bytes
    sign
    bytes

    assert_nil request(1).headers["authorization"]
  end

  def test_logs_where_github_sends_the_bytes_without_the_links_signature
    sign
    bytes

    assert_equal "Cutter: GET #{stand_in.url}#{SIGNED}\n", log.string.lines.last
  end

  def test_follows_no_second_link
    sign
    url = stand_in.url
    stand_in.limit("GET #{SIGNED}?signature=s3cret", 302, { "Location" => "#{url}#{ASSET}" })

    assert_equal "GitHub answered 302 to GET #{url}#{SIGNED}", refusal
  end

  private

  def sign
    stand_in.limit("GET #{ASSET}", 302, { "Location" => "#{stand_in.url}#{SIGNED}?signature=s3cret" })
    stand_in.raw("GET #{SIGNED}?signature=s3cret", "gem bytes")
  end
end
