# frozen_string_literal: true

require "test_helper"
require "cutter/build_cop/concerns"

class BuildCopConcernsTest < Minitest::Test
  def test_shows_a_branchs_name_as_code_in_the_title_so_that_it_mentions_nobody_and_links_nothing
    concern = Cutter::BuildCop::Concerns.branch("fix/@kerrick-#12", ["fix/@kerrick-#12: CI run 2 failed."])

    assert_equal "The build cop can't put `fix/@kerrick-#12` right", concern.title
  end
end
