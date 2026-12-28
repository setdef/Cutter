# frozen_string_literal: true

require "test_helper"
require "support/cut_run_test_case"

class CutAgainAfterTagTest < CutRunTestCase
  # An earlier try of the run tagged its commit v0.4.0, and failed before
  # GitHub published the release. Then somebody turned the branch's releases
  # off, and ran all the jobs again.
  TIP = "d" * 40

  def test_gives_the_tagged_commit_to_the_build_again
    turned_off("v0.4.0" => CUT)
    cut

    assert_equal [CUT, []], [ran.commit, written]
  end

  def test_gives_the_runs_commit_again_when_the_tag_is_on_it
    turned_off({ "v0.4.0" => SHA }, GEM => ruby("0.4.0"))
    cut

    assert_equal [SHA, []], [ran.commit, written]
  end

  private

  def turned_off(tags, texts = {})
    files = { [".config/cutter.yml", SHA] => SETTINGS, [GEM, SHA] => texts.fetch(GEM, ruby("0.3.2")),
              [".config/cutter.yml", TIP] => "release-without-tag: false\n" }
    @github = FakeGitHub.new(**HELD, tags: { **HELD.fetch(:tags), **tags }, beside: { CUT => SHA },
                                     trunk: [*HELD.fetch(:trunk), TIP], files: HELD.fetch(:files).merge(files))
  end
end
