# frozen_string_literal: true

require "test_helper"
require "support/client_test_case"

class GitHubClientStoredNameTest < ClientTestCase
  def setup
    super
    publish("invoice 0.4.0.gem", "gem bytes", stored: { "invoice 0.4.0.gem" => "invoice.0.4.0.gem" })
  end

  def test_uploads_each_file_under_the_name_it_has
    assert_equal "POST /uploads/5?name=invoice+0.4.0.gem", request(1).line
  end

  def test_hands_the_block_each_file_under_the_name_github_stored_it_by
    assert_equal "invoice.0.4.0.gem\n", request(2).body
  end
end
