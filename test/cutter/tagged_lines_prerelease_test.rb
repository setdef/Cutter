# frozen_string_literal: true

require "test_helper"
require "cutter/tag_form"
require "support/backports_test_case"

class TaggedLinesPrereleaseTest < BackportsTestCase
  def test_finds_no_line_of_a_project_whose_tags_all_have_a_prerelease_part
    @project = Cutter::Project.new("CHANGELOG.md", Cutter::UndeclaredFiles.new,
                                   Cutter::TagForm.new(mark: "", versions: Cutter::TagForm::WITH_PRERELEASE))
    @tags = %w[4.0.0-1 4.0.0-2 4.0.1-1 4.1.0-1].to_h { [it, it.delete(".-").ljust(40, "0")] }
    @released = "4.1.0-1"

    assert_empty lines.to_a
  end
end
