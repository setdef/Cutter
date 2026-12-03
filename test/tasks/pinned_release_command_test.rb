# frozen_string_literal: true

require "test_helper"
require "support/pin_text"
require "tasks/pinned_release"

class PinnedReleaseCommandTest < Minitest::Test
  include PinText

  def initialize(name)
    super
    @release = PinnedRelease.new("0.3.0", NEW_COMMIT)
  end

  def test_raises_the_version_in_the_commands_that_find_a_release
    text = "run `git rev-parse 'v0.2.0^{commit}'`; `git rev-parse v0.2.0` prints the tag.\n"

    assert_equal "run `git rev-parse 'v0.3.0^{commit}'`; `git rev-parse v0.3.0` prints the tag.\n",
                 @release.raise_in(text)
  end

  def test_never_lowers_the_version_in_a_command
    assert_equal "`git rev-parse v0.10.0`\n", @release.raise_in("`git rev-parse v0.10.0`\n")
  end

  def test_leaves_the_lines_that_name_a_release_without_a_part_alone
    line = "Not in v0.2.0 or earlier: [setdef/Cutter#59](https://github.com/setdef/Cutter/issues/59).\n"

    assert_equal line + raised, @release.raise_in(line + pin)
  end
end
