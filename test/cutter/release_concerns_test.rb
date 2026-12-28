# frozen_string_literal: true

require "test_helper"
require "cutter/release_concerns"

class ReleaseConcernsTest < Minitest::Test
  def test_shows_a_tags_name_as_code_in_the_title_so_that_it_mentions_nobody_and_links_nothing
    concern = Cutter::ReleaseConcerns.release("v1-@kerrick-#12", "a check stopped the run")

    assert_equal "Cutter can't finish the release of `v1-@kerrick-#12`", concern.title
  end
end
