# frozen_string_literal: true

require "test_helper"
require "cutter/push_answer"

class LostRaceTest < Minitest::Test
  # git's line, with --porcelain, for a push that the server refused.
  LINE = "To https://github.com/acme/invoice.git\n!\tHEAD:refs/heads/trunk\t[remote rejected] (%s)\nDone\n"

  # The first reason is GitHub's for a branch that changed while a push ran.
  # git 2.54.0 gives the second for that, and the third when the other push
  # creates the branch or holds its lock. The last two are reasons of git's ref
  # store, as GitHub words one.
  MET = ["cannot lock ref 'refs/heads/trunk': is at 5197eb8cdb8bec5e8b4fa0768e6b720afa01cc46 " \
         "but expected e0018098089da796c11fbb816171d576fec352b4",
         "incorrect old value provided", "reference already exists",
         "cannot lock ref 'refs/heads/trunk': reference already exists",
         "cannot lock ref 'refs/heads/trunk': Unable to create './refs/heads/trunk.lock': File exists."].freeze

  # Names that no push can give a branch beside the branches there are, which
  # every run meets.
  TAKEN = ["refname conflict",
           "cannot lock ref 'refs/heads/trunk/a': 'refs/heads/trunk' exists; cannot create 'refs/heads/trunk/a'"].freeze

  def test_reads_each_way_a_server_says_that_another_push_came_first_as_a_lost_race_and_no_other_refusal
    races = (MET + TAKEN).select { Cutter::PushAnswer.new(format(LINE, it), false, "trunk").raced? }

    assert_equal MET, races
  end
end
