# frozen_string_literal: true

require "test_helper"
require "support/record_test_case"

class RecordedChangelogCopyTest < RecordTestCase
  LATER = "[Unreleased]: https://github.com/acme/invoice/compare/v0.9.0...HEAD\n"

  def test_adds_no_unreleased_link_to_a_changelog_with_none
    assert recorded("## [Unreleased]\n\n#{RELEASED}").to_s.end_with?("#{RELEASED}\n#{RELEASE_LINK}\n")
  end

  def test_adds_no_unreleased_link_above_the_first_release_link
    footer = "[0.3.2]: https://github.com/acme/invoice/releases/tag/v0.3.2\n"

    assert recorded("## [Unreleased]\n\n#{RELEASED}\n#{footer}").to_s.end_with?(
      "#{RELEASED}\n#{RELEASE_LINK}\n#{footer}"
    )
  end

  def test_keeps_the_unreleased_link_as_it_is
    footer = "#{LATER}[0.3.2]: https://github.com/acme/invoice/releases/tag/v0.3.2\n"

    assert recorded("## [Unreleased]\n\n#{RELEASED}\n#{footer}").to_s.end_with?(
      "#{RELEASED}\n#{LATER}#{RELEASE_LINK}\n[0.3.2]: https://github.com/acme/invoice/releases/tag/v0.3.2\n"
    )
  end

  private

  def recorded(markdown)
    copied = Cutter::CopiedRecord.new(tag: Cutter::Tag.new("v0.4.0"), date: Time.utc(2026, 11, 27), news: listed(""),
                                      repository_url: "https://github.com/acme/invoice")
    Cutter::RecordedChangelog.new(markdown, copied, ListedRelease::TIP)
  end
end
