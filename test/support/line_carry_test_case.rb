# frozen_string_literal: true

require "support/line_clone_test_case"

class LineCarryTestCase < LineCloneTestCase
  BOT = "github-actions[bot] <41898282+github-actions[bot]@users.noreply.github.com>"

  def setup
    super
    trunk.push({ "CHANGELOG.md" => changelog(EXPORTS, RELEASED) }, "feat: export CSV")
  end

  private

  def push_fix
    trunk.push({ "CHANGELOG.md" => changelog(EXPORTS, ROUNDS, RELEASED), "lib/total.rb" => "round = :even\n" },
               "fix: round half to even")
    tip
  end

  def picked
    line = clone
    line.fixes(release("1.1.0")).map { line.carry(it) }.tap { line.push }
  end
end
