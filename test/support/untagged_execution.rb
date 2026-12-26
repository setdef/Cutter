# frozen_string_literal: true

require "json"
require "tmpdir"
require "support/app_key"
require "support/canned_untagged"
require "support/child_ruby"
require "support/github_stand_in"
require "support/release_run"
require "support/untagged_record"
require "support/untagged_release_run"

module UntaggedExecution
  # The run of exe/release is for a push to trunk, whose commit no tag is on
  # and whose changelog calls for v0.4.0, with the key of a GitHub App on
  # standard input after the token. The workflow folder at the commit has
  # the tree SAME as the default branch's, or OTHER, where GitHub refuses the
  # run's token the tag.
  TOKEN = "secret-token"
  SAME = "a"
  OTHER = "b"
  # A run gives the same result each time, so each kind of run happens once
  # for all the tests that read it.
  RUNS = Hash.new { |runs, tree| runs[tree] = GitHubStandIn.open { run(tree, it) } }

  def self.of(tree) = RUNS[tree]

  def self.run(tree, stand_in)
    CannedUntagged.new(stand_in).answer(tree)
    stand_in.refuse("POST #{CannedRelease::REPO}/git/refs", TOKEN) if tree == OTHER
    Dir.mktmpdir { |folder| executed(stand_in, File.join(folder, "version.json")) }
  end

  def self.executed(stand_in, record)
    File.write(record, JSON.generate(UntaggedRecord::RECORD))
    out, err, status, *files = execute(stand_in.url, record)
    UntaggedReleaseRun.new(status.exitstatus, out, err, *files, stand_in.requests)
  end

  def self.execute(url, record)
    StepEnvironment.open(UntaggedRecord.variables(url, record)) do |env|
      out, err, status = ChildRuby.capture(env, ReleaseRun::EXE, stdin_data: "#{TOKEN}\n#{AppKey::PEM}")
      [out, err, status, *env.values_at("GITHUB_STEP_SUMMARY", "GITHUB_OUTPUT").map { File.read(it) }]
    end
  end
end
