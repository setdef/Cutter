# frozen_string_literal: true

require "test_helper"
require "support/beside_record_test_case"

class RecordStepBesideFilesTest < BesideRecordTestCase
  def test_leaves_a_higher_version_as_it_is
    record_with(GEM => %(VERSION = "1.0.0"\n))

    assert_equal %(VERSION = "1.0.0"\n), pushed_file(GEM)
  end

  def test_records_the_release_when_a_later_commit_took_a_version_file_away
    record_with(GEM => "# See the gemspec.\n")

    assert_equal ["# See the gemspec.\n", BROUGHT],
                 pushed.last.files.values_at(GEM, "docs/later.md")
  end

  def test_records_the_release_when_a_later_commit_deleted_a_version_file
    @files = FILES.except(GEM)
    record_with

    assert_equal ["CHANGELOG.md", "docs/later.md"], pushed.last.files.keys
  end
end
