# frozen_string_literal: true

require "test_helper"
require "support/past_test_case"

class VersionAuthorsTest < PastTestCase
  def test_takes_a_commit_of_cutters_for_its_own
    write("0.5.0")

    assert_equal ["v0.5.0"], authors.tags
  end

  def test_takes_a_commit_that_copies_the_subject_for_a_persons
    trunk.push({ FILE => %(V = "0.5.0"\n) }, WRITES)

    assert_empty authors.tags
  end

  def test_takes_a_commit_that_changes_more_for_a_persons
    trunk.push_as(BOT, { FILE => %(V = "0.5.0"\n), "README.md" => "# Other\n" }, WRITES)

    assert_empty authors.tags
  end

  def test_takes_a_commit_that_adds_a_file_for_a_persons
    write("0.5.0", "new.rb")

    assert_empty authors.tags
  end
end
