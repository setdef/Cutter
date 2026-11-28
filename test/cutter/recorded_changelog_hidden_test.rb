# frozen_string_literal: true

require "test_helper"
require "support/record_test_case"

class RecordedChangelogHiddenTest < RecordTestCase
  def test_takes_an_entry_out_of_unreleased_with_its_code_block
    entry = "- `invoice export` writes a CSV file:\n\n  ```sh\n  invoice export > out.csv\n  ```\n"
    tagged("## [Unreleased]\n\n### Added\n\n#{entry}")

    assert recorded("## [Unreleased]\n\n### Added\n\n#{entry}").to_s.start_with?("## [Unreleased]\n\n## [0.4.0]")
  end

  def test_leaves_an_entry_in_a_comment_where_it_is
    comment = "<!--\n- `invoice export` writes a CSV file.\n-->\n"
    changelog = "## [Unreleased]\n\n### Added\n\n#{comment}- `invoice export` writes a CSV file.\n"

    assert_equal "## [Unreleased]\n\n### Added\n\n#{comment}\n#{SECTION}\n#{UNRELEASED_LINK}\n#{RELEASE_LINK}\n",
                 recorded(changelog).to_s
  end

  def test_reads_no_heading_in_a_code_block_as_the_end_of_unreleased
    block = "Before 0.4.0:\n\n```markdown\n## [0.3.2]\n```\n"

    changelog = "## [Unreleased]\n\n#{block}\n### Added\n\n- `invoice export` writes a CSV file.\n"

    assert recorded(changelog).to_s.start_with?("## [Unreleased]\n\n#{block}\n#{SECTION}")
  end

  def test_keeps_a_paragraph_after_a_listed_entry
    changelog = "## [Unreleased]\n\n### Added\n\n- `invoice export` writes a CSV file.\n\nSee the guide.\n"

    assert recorded(changelog).to_s.start_with?("## [Unreleased]\n\n### Added\n\nSee the guide.\n\n## [0.4.0]")
  end
end
