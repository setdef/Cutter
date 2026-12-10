# frozen_string_literal: true

require "test_helper"
require "cutter/tag_form"
require "support/backports_test_case"

class TaggedLinesPrereleaseTest < BackportsTestCase
  def test_finds_no_line_whose_newest_tag_is_a_prerelease
    @project = Cutter::Project.new("CHANGELOG.md", Cutter::UndeclaredFiles.new,
                                   Cutter::TagForm.new(versions: Cutter::TagForm::WITH_PRERELEASE))
    @tags = %w[v1.4.5 v2.0.0-beta.1 v2.0.0-beta.2 v3.0.0-beta.1].to_h { [it, it.delete("v.-a-z").ljust(40, "0")] }
    @released = "3.0.0-beta.1"

    assert_equal ["release/1.4"], lines.map(&:branch)
  end
end
