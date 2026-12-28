# frozen_string_literal: true

require "test_helper"
require "cutter/git"
require "support/prepare_test_case"

class PrepareCommandPushTest < PrepareTestCase
  REFUSED = "!\tHEAD:refs/heads/trunk\t[remote rejected] (protected branch hook declined)\n"

  def test_leaves_the_release_to_a_later_run_when_others_push_first_each_time
    scene.checkout = FakeCheckout.new(FILES, answers: [FakeCheckout::LOST] * 3)

    assert_equal 0, prepare
    assert_left_alone("trunk moved under every try to push to it, so this run releases nothing. A later run does.")
    assert_empty tracker.changes
  end

  def test_leaves_the_release_to_a_later_run_when_the_push_fails
    scene.checkout = FakeCheckout.new(FILES, answers: [""])

    assert_equal 0, prepare
    assert_left_alone("git push failed, so this run releases nothing. A later run does.")
  end

  def test_files_an_issue_when_github_refuses_the_push
    scene.checkout = FakeCheckout.new(FILES, answers: [REFUSED])
    prepare

    assert_left_alone("GitHub refused the push to trunk")
    assert_equal 1, tracker.changes.size
  end
end
