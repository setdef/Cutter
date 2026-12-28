# frozen_string_literal: true

require "support/step_environment"

# A commit on a BareTrunk that the run's commit contains, and its revert, with
# what GitHub's API answers about them.
RevertedPair = Data.define(:bad, :revert) do
  def self.on(trunk)
    trunk.push({ "a.rb" => "2\n" })
    trunk.revert("HEAD")
    revert, bad = trunk.shas
    new(bad, revert)
  end

  def answers
    run = StepEnvironment::SHA
    { "compare/#{bad}...#{run}?per_page=1" => { status: "ahead" },
      "compare/#{run}...#{revert}?per_page=100" => { commits: [listed] },
      "commits/#{bad}?per_page=100" => { files: [{ filename: "a.rb" }] } }
  end

  def listed
    { sha: revert, commit: { message: "Revert it\n\nThis reverts commit #{bad}.\n" }, parents: [{ sha: bad }] }
  end
end
