# frozen_string_literal: true

require "test_helper"
require "cutter/build_cop/concerns"
require "cutter/build_cop/watch_concerns"

class BuildCopConcernsTest < Minitest::Test
  # What stands for one problem across the runs that meet it: the key and the
  # title of its issue.
  ISSUE = ->(concern) { [concern.marker.to_s, concern.title] }
  Concerns = Cutter::BuildCop::Concerns
  WatchConcerns = Cutter::BuildCop::WatchConcerns

  def test_shows_a_branchs_name_as_code_in_the_title_so_that_it_mentions_nobody_and_links_nothing
    concern = Concerns.branch("fix/@kerrick-#12", ["fix/@kerrick-#12: CI run 2 failed."])

    assert_equal "The build cop can't put `fix/@kerrick-#12` right", concern.title
  end

  def test_gives_a_stop_in_the_setup_the_issue_of_a_refusal_so_that_one_issue_stands_for_both
    assert_equal ISSUE.call(Concerns.refused("GitHub answered 404 to GET x")),
                 ISSUE.call(Concerns.stopped("the days input is many"))
  end

  def test_gives_a_stop_of_the_watch_the_issue_of_its_refusal
    assert_equal ISSUE.call(WatchConcerns.refused("GitHub answered 422 to POST x")),
                 ISSUE.call(WatchConcerns.stopped("the days input is many"))
  end
end
