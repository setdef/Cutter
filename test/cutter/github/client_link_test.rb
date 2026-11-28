# frozen_string_literal: true

require "test_helper"
require "support/client_test_case"

# A `next` link in GitHub's `Link` header is followed only when it names the
# API's own scheme, host, and port, since a request carries the token.
class GitHubClientLinkTest < ClientTestCase
  LIST = "GET #{REPO}/releases?per_page=100".freeze

  def test_refuses_a_next_link_to_another_host_and_says_which
    error = refused("http://other.example/page-2")

    assert_equal "GitHub's Link header names http://other.example:80, which is not the API's " \
                 "#{stand_in.url}; Cutter did not send its token there", error.message
  end

  def test_sends_no_request_to_the_other_host
    refused("http://other.example/page-2")

    assert_equal 1, stand_in.requests.size
  end

  def test_refuses_a_next_link_to_another_port_of_the_same_host
    assert_match(%r{names http://127\.0\.0\.1:1,}, refused("http://127.0.0.1:1/page-2").message)
  end

  def test_refuses_a_next_link_with_another_scheme
    port = stand_in.url[/\d+\z/]

    assert_match(%r{names https://127\.0\.0\.1:#{port},}, refused("https://127.0.0.1:#{port}/page-2").message)
  end

  private

  def refused(link)
    stand_in.paginate(LIST, [{ id: 3, tag_name: "v0.4.0", draft: false }], link)
    assert_raises(Cutter::GitHub::Error) { client.discard_drafts("v0.4.0") }
  end
end
