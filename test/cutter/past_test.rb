# frozen_string_literal: true

require "test_helper"
require "support/past_test_case"

class PastTest < PastTestCase
  def test_shows_the_last_commit_that_changed_a_file
    changed = trunk.push({ FILE => %(V = "0.4.5"\n) }).then { tip }
    trunk.push({ "README.md" => "# Other\n" })

    assert_equal [changed, "0.4.5", "0.3.2"], [last.sha, *stated(last)]
  end

  def test_shows_the_text_of_the_release_too
    trunk.push({ "README.md" => "# Other\n" })

    refute_equal(%w[0.3.2 0.4.0], last&.then { stated(it).reverse })
  end

  def test_shows_no_text_where_there_is_no_commit
    write("0.5.0")

    assert_nil past.text(FILE, "")
  end

  private

  def last = past.change(FILE, tip)

  def stated(commit) = [commit.sha, commit.parent].map { past.text(FILE, it)[/"(.*)"/, 1] }
end
