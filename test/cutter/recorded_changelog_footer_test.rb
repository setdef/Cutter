# frozen_string_literal: true

require "test_helper"
require "support/record_test_case"

class RecordedChangelogFooterTest < RecordTestCase
  def test_adds_both_links_at_the_foot_of_a_changelog_with_none
    assert recorded("## [Unreleased]\n\n#{RELEASED}").to_s.end_with?(
      "#{RELEASED}\n#{UNRELEASED_LINK}\n#{RELEASE_LINK}\n"
    )
  end

  def test_adds_both_links_above_the_first_release_link_when_unreleased_has_none
    assert_links_above "[0.3.2]: https://github.com/acme/invoice/releases/tag/v0.3.2\n"
  end

  def test_adds_both_links_above_the_link_of_a_prerelease
    assert_links_above "[0.4.0-rc.1]: https://github.com/acme/invoice/releases/tag/v0.4.0-rc.1\n"
  end

  def test_adds_both_links_below_other_definitions
    footer = "[CSV]: https://www.rfc-editor.org/rfc/rfc4180\n"

    assert recorded("## [Unreleased]\n\n#{RELEASED}\n#{footer}").to_s.end_with?(
      "#{RELEASED}\n#{footer}#{UNRELEASED_LINK}\n#{RELEASE_LINK}\n"
    )
  end

  def test_keeps_a_link_to_the_release_that_is_there_already
    footer = "[Unreleased]: https://github.com/acme/invoice/compare/v0.3.2...HEAD\n[0.4.0]: https://example.com/0.4.0\n"

    assert recorded("## [Unreleased]\n\n#{RELEASED}\n#{footer}").to_s.end_with?(
      "#{RELEASED}\n#{UNRELEASED_LINK}\n[0.4.0]: https://example.com/0.4.0\n"
    )
  end

  def test_keeps_a_blank_line_between_links
    footer = "[CSV]: https://www.rfc-editor.org/rfc/rfc4180\n\n[0.3.2]: https://github.com/acme/invoice/releases/tag/v0.3.2\n"

    assert recorded("## [Unreleased]\n\n#{RELEASED}\n#{footer}").to_s.end_with?(
      "[CSV]: https://www.rfc-editor.org/rfc/rfc4180\n\n#{UNRELEASED_LINK}\n#{RELEASE_LINK}\n" \
      "[0.3.2]: https://github.com/acme/invoice/releases/tag/v0.3.2\n"
    )
  end

  def test_writes_the_section_above_links_at_the_foot_of_unreleased
    changelog = "## [Unreleased]\n\n### Added\n\n- `invoice export` writes a CSV file.\n\n" \
                "[unreleased]: https://github.com/acme/invoice/compare/v0.3.2...HEAD\n"

    assert_equal "## [Unreleased]\n\n#{SECTION}\n" \
                 "[unreleased]: https://github.com/acme/invoice/compare/v0.4.0...HEAD\n#{RELEASE_LINK}\n",
                 recorded(changelog).to_s
  end

  private

  # A changelog with no link of Unreleased's, and `footer` after its releases,
  # gets both new links above the footer's first link of a release.
  def assert_links_above(footer)
    assert recorded("## [Unreleased]\n\n#{RELEASED}\n#{footer}").to_s.end_with?(
      "#{RELEASED}\n#{UNRELEASED_LINK}\n#{RELEASE_LINK}\n#{footer}"
    )
  end
end
