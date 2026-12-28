# frozen_string_literal: true

require "test_helper"
require "support/command_test_case"

class VersionFilesTagPathsTest < CommandTestCase
  SETTINGS = "version-files:\n  - {paths: docs/*.md, before: 'tag: \"v', after: '\"'}\n"
  PAGE = %(tag: "v0.4.0"\ntag: "v0.1.0"\n)

  def test_releases_a_tag_whose_pages_state_its_version_or_one_a_person_set
    show(PAGE)

    assert_equal [0, ["v0.4.0"]], [run_with, github.published.map(&:tag)]
  end

  def test_stops_a_tag_whose_page_still_states_the_release_before_and_names_the_line
    show(%(#{PAGE}tag: "v0.3.2"\n))

    assert_equal [1, "the version files at 4f2a9c1 don't all state 0.4.0: docs/a.md states 0.3.2 on line 3; tag the " \
                     "next version on a commit whose version files state it\n"], [run_with, summary]
  end

  private

  def show(page)
    files = InvoiceRepository::HELD.fetch(:files).merge([".config/cutter.yml", SHA] => SETTINGS,
                                                        [
                                                          "docs/a.md", SHA
                                                        ] => page)
    @github = FakeGitHub.new(**InvoiceRepository::HELD, files:, jobs: PASSED)
  end
end
