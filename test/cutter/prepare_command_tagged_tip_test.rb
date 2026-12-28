# frozen_string_literal: true

require "test_helper"
require "support/prepare_test_case"

class PrepareCommandTaggedTipTest < PrepareTestCase
  def test_counts_on_from_a_tag_on_the_newest_commit
    # Whose changelog has a breaking entry since v0.3.2.
    held(tags: { "v0.3.2" => RELEASED, "v0.5.0" => TIP })
    prepare

    assert_equal "0.6.0", outputs.fetch("version")
  end

  def test_releases_nothing_again_that_a_release_of_the_newest_commit_has
    held(tags: { "v0.3.2" => RELEASED, "v0.5.0" => TIP }, releases: %w[v0.3.2 v0.5.0])
    prepare

    assert_left_alone("CHANGELOG.md at c0ffee0 lists nothing new since v0.5.0")
  end

  def test_waits_for_a_stable_tag_that_is_there_and_isnt_out
    held(trunk: [RELEASED, TIP], tags: { "v0.3.2" => RELEASED, "v1.0.0" => RELEASED })
    prepare

    assert_left_alone("v1.0.0 isn't out yet, so this run releases nothing. Cutter starts a run for what waits once " \
                      "it is out.")
  end

  def test_waits_for_a_stable_tag_on_the_newest_commit_that_isnt_out
    held(tags: { "v0.3.2" => RELEASED, "v1.0.0" => TIP })
    prepare

    assert_left_alone("v1.0.0 isn't out yet")
  end
end
