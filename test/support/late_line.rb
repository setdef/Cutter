# frozen_string_literal: true

require "support/step_environment"

# release/0.11 after v0.10.3, where a commit of code added a breaking entry
# under `## [0.10.3]`, as git can, and the run's commit adds a fix after it.
# Each of RELEASED, BEFORE, and LAST is a commit of the line, and `earlier`
# the changelog at the first two.
LateLine = Data.define(:tags, :earlier) do
  def initialize(tags:, earlier: "## [Unreleased]\n\n## [0.10.3] - 2026-11-01\n\n### Added\n\n- `invoice export`.\n")
    super
  end

  def held
    # The state of a FakeGitHub where v0.10.3 has the line's one release, and
    # `tags` are those after it.
    commits = changelogs.keys
    { trunk: commits.take(1), branches: { "release/0.11" => commits },
      tags: { "v0.10.3" => commits.first, **tags }, releases: ["v0.10.3"],
      files: changelogs.transform_keys { ["CHANGELOG.md", it] },
      changed: commits.to_h { [it, ["CHANGELOG.md", "lib/invoice.rb"]] } }
  end

  private

  def changelogs
    # The commit between BEFORE and LAST adds the entry.
    late = "#{earlier}\n### Removed\n\n- `invoice void`.\n"
    fixed = late.sub("## [Unreleased]\n", "## [Unreleased]\n\n### Fixed\n\n- A crash.\n")
    { LateLine::RELEASED => earlier, LateLine::BEFORE => earlier, "c".ljust(40, "a") => late,
      LateLine::LAST => late, StepEnvironment::SHA => fixed }
  end
end

LateLine::RELEASED = "a".ljust(40, "a").freeze
LateLine::BEFORE = "b".ljust(40, "a").freeze
LateLine::LAST = "d".ljust(40, "a").freeze
