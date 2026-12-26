# frozen_string_literal: true

require "test_helper"
require "support/version_commit_test_case"

class VersionCommitAheadFilesTest < VersionCommitTestCase
  PLAIN_FILE = "VERSION"
  TWO_FILES = <<~YAML
    version-files:
      - path: lib/invoice/version.rb
        kind: version.rb
      - path: VERSION
        before: ""
        after: ""
  YAML

  def test_writes_nothing_when_one_file_is_higher_and_another_is_lower
    stating(GEM => version("0.3.2"), PLAIN_FILE => "1.0.0\n")
    run_untagged

    assert_equal [[], 0, true], [written, checkout.fetches, annotations.include?("VERSION states 1.0.0, higher")]
  end

  def test_names_every_file_that_is_higher
    stating(GEM => version("1.0.0"), PLAIN_FILE => "0.5.0\n")
    run_untagged

    assert_includes annotations, "::notice::lib/invoice/version.rb states 1.0.0, VERSION states 0.5.0, higher than " \
                                 "0.4.0, which this run previews as v0.4.0, so Cutter writes nothing into the " \
                                 "version files at 4f2a9c1 and releases nothing from 4f2a9c1 as v0.4.0: it lowers " \
                                 "only a version that it wrote, and never below one that a person wrote. To release " \
                                 "v0.4.0, write 0.4.0 there\n"
  end

  private

  def stating(stated)
    files = HELD.fetch(:files).merge([".config/cutter.yml", SHA] => TWO_FILES, **stated.transform_keys { [it, SHA] })
    held(files:)
    tip(stated)
  end
end
