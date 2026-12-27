# frozen_string_literal: true

require "test_helper"
require "cutter/github/error"
require "support/watcher_test_case"

class BuildCopWatcherTrunkTest < WatcherTestCase
  class Unsteady < FakeWatch
    # Each branch's first answer is a 5xx.
    Late = Struct.new(:asked) do
      def commit
        self.asked += 1
        raise Cutter::GitHub::Error.new("GitHub answered 503 to GET x", status: 503) if asked == 1

        "a" * 40
      end
    end

    def branch(name)
      super
      Late.new(0)
    end
  end

  def test_asks_again_for_the_mainline_branch_after_a_5xx_answer
    github = Unsteady.following("main", "trunk: main\n")

    assert_equal [0, AGAIN, ["main"]], [watch(github, "CUTTER_BRANCHES" => ""), github.starts, github.looked]
  end
end
