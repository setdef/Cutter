# frozen_string_literal: true

require_relative "issues/concern"
require_relative "issues/literal"

module Cutter
  module ReleaseConcerns
    REFERENCE = "https://github.com/setdef/Cutter/blob/trunk/docs/reference"

    def self.key(tag) = "release #{tag}"

    def self.branch_key(branch) = "release branch #{branch}"

    def self.branch(name, message)
      shown = Issues::Literal.new(name).span
      Issues::Concern.new(
        key: branch_key(name), title: "Cutter can't release from #{shown}", happened: [message],
        tried: "Cutter tried to make the commit that a run for #{shown} releases, as " \
               "[Prepare](#{REFERENCE}/prepare.md) says. It committed and released nothing.",
        todo: "Put right what the lines under What happened say, and push. When GitHub refused the push, " \
              "[let Cutter push](#{REFERENCE}/README.md#let-cutter-push-to-trunk). When your `record-command` " \
              "failed, the run's log has its words. The next run for #{shown} releases what waits, and closes this " \
              "issue."
      )
    end

    def self.release(tag, message)
      shown = Issues::Literal.new(tag.to_s).span
      Issues::Concern.new(
        key: key(tag), title: "Cutter can't finish the release of #{shown}", happened: [message],
        tried: "Cutter tried to tag and publish #{shown}, as [What a run does]" \
               "(#{REFERENCE}/release.md#what-a-run-does) says, and got as far as the lines under What happened say.",
        todo: "Put right what they say, then run the `release` job of the run named below again. It skips what is " \
              "done. When GitHub refused the tag because of a workflow file, [a GitHub App]" \
              "(#{REFERENCE}/github-app.md) gets past that. When you pushed the tag yourself, delete it, put its " \
              "commit right, and push it again. Cutter closes this issue once #{shown} is out."
      )
    end
  end
end
