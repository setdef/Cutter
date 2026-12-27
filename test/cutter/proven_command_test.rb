# frozen_string_literal: true

require "test_helper"
require "support/proven_test_case"

class ProvenCommandTest < ProvenTestCase
  def test_proves_a_version_commit_that_writes_only_the_version_after_a_passing_run
    written("0.3.2", "0.4.0")

    assert_proven("it writes v0.4.0 into the version files and changes nothing else", "version")
  end

  def test_annotates_the_proof
    written("0.3.2", "0.4.0")

    assert_equal "::notice::4f2a9c1 proves nothing new: it writes v0.4.0 into the version files and changes " \
                 "nothing else, and every job of its parent's run [5](#{URL}/5) passed.\n", ran.last
  end

  def test_proves_nothing_on_a_bisect_branch_and_asks_and_waits_for_nothing
    written("0.3.2", "0.4.0")

    told = ran("GITHUB_REF" => "refs/heads/bisect/4f2a9c1")

    assert_equal ["proven=false\nrun-id=\nkind=\n",
                  "4f2a9c1 may prove something new: the run is for a bisect/ branch, where the build cop tries a " \
                  "commit to see its jobs do their work.\n", ""], told
    assert_empty github.requests
  end

  def test_waits_for_the_newest_run_of_the_callers_workflow_at_the_parent
    written("0.3.2", "0.4.0")
    ran

    assert_includes github.requests, [:runs_of, "ci.yml", PARENT]
  end

  def test_says_in_the_summary_alone_that_a_commit_cutter_doesnt_write_may_prove_something_new
    hold("fix: read CSV", {})

    assert_equal ["proven=false\nrun-id=\nkind=\n", "4f2a9c1 may prove something new: it is no commit Cutter writes.\n",
                  ""], ran
  end

  def test_asks_nothing_more_of_a_commit_cutter_doesnt_write
    hold("fix: read CSV", {})
    ran

    assert_equal [:commit], github.requests
  end

  def test_doubts_a_commit_with_two_parents
    written("0.3.2", "0.4.0", parents: [PARENT, TAGGED])

    assert_doubted("it has 2 parents, where a commit Cutter writes has one")
  end

  def test_doubts_a_commit_whose_settings_cutter_cant_use
    written("0.3.2", "0.4.0", settings: "title: [1]\n")

    assert_doubted("Cutter can't use .config/cutter.yml at 4f2a9c1: title is not a string")
  end

  def test_doubts_a_version_commit_that_changes_another_file
    written("0.3.2", "0.4.0", added: { "README.md" => "Invoice 0.4.0\n" })

    assert_doubted("it changes README.md, where a commit that writes versions changes only the version files' " \
                   "lines that state them, from lower ones")
  end

  def test_doubts_a_commit_whose_tree_github_cut_short
    written("0.3.2", "0.4.0", entries: { SHA => nil })

    assert_doubted("GitHub cut short its listing of the tree of 4f2a9c1 or of its parent")
  end

  def test_doubts_a_commit_whose_parents_run_failed
    written("0.3.2", "0.4.0", jobs: { 5 => [Cutter::Job.new(1, "test", "failure")] })

    assert_doubted("test did not pass in run [5](#{URL}/5) of ci.yml at the parent, 3e1d2c4")
  end

  def test_doubts_a_commit_when_github_fails
    written("0.3.2", "0.4.0", error: Cutter::GitHub::Error.new("GitHub answered 502 to GET /jobs"))

    assert_doubted("Cutter can't tell, since GitHub answered 502 to GET /jobs")
  end
end
