# frozen_string_literal: true

require "test_helper"
require "support/client_test_case"

class GitHubClientDiscardTest < ClientTestCase
  LIST = "GET #{REPO}/releases?per_page=100".freeze

  def test_deletes_a_draft_of_the_tag_and_says_which
    stand_in.on(LIST, [{ id: 5, tag_name: "v0.4.0", draft: true }])
    stand_in.on("DELETE #{REPO}/releases/5", {}, 204)

    assert_equal [5], client.discard_drafts("v0.4.0")
  end

  def test_deletes_nothing_but_drafts_of_the_tag
    stand_in.on(LIST, [{ id: 3, tag_name: "v0.4.0", draft: false }, { id: 4, tag_name: "v0.5.0", draft: true }])

    assert_empty client.discard_drafts("v0.4.0")
  end

  def test_asks_for_the_next_page_of_releases
    stand_in.paginate(LIST, [{ id: 3, tag_name: "v0.4.0", draft: false }], "/page-2")
    stand_in.on("GET /page-2", [{ id: 5, tag_name: "v0.4.0", draft: true }])
    stand_in.on("DELETE #{REPO}/releases/5", {}, 204)

    assert_equal [5], client.discard_drafts("v0.4.0")
  end

  def test_deletes_a_draft_by_its_id
    stand_in.on(LIST, [{ id: 5, tag_name: "v0.4.0", draft: true }])
    stand_in.on("DELETE #{REPO}/releases/5", {}, 204)
    client.discard_drafts("v0.4.0")

    assert_equal ["GET #{REPO}/releases?per_page=100", "DELETE #{REPO}/releases/5"], stand_in.requests.map(&:line)
  end
end
