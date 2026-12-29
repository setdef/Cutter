# frozen_string_literal: true

require_relative "issues/concern"
require_relative "issues/literal"

module Cutter
  module ReleaseConcerns
    REFERENCE = "https://github.com/setdef/Cutter/blob/trunk/docs/reference"

    # What a person does about a version that is stuck, with its tag at `%1$s`.
    FINISH = "Put right what they say. When %1$s is among your tags, run the `release` job of the run named below " \
             "again: it skips what is done. When it isn't, the build cop takes Cutter's commit back, and your " \
             "next push releases the changes, if no run has by then. When GitHub refused the tag because of a " \
             "workflow file, [a GitHub App](#{REFERENCE}/github-app.md) gets past that. Cutter closes this issue " \
             "once %1$s is out.".freeze

    # What a person does about a 1.0.0 that is stuck, with its tag at `%1$s`.
    RETRY = "When the commit is fit to release as it is, as after a failure of GitHub's, run the `release` job of " \
            "the run named below again. Otherwise, delete the tag, revert the commit, and start again: " \
            "[If 1.0.0 doesn't come out](https://github.com/setdef/Cutter/blob/trunk/docs/how-to/release-1.0.md" \
            "#if-100-doesnt-come-out). Cutter closes this issue once %1$s is out."

    # What a person does about a job that was skipped or still ran, with the
    # branch at `%1$s`.
    PASS = "When the job was skipped, look at its `if:`, and at those of the jobs it needs. If the job should have " \
           "done its work, correct the condition. If it had nothing to do, put the `if:` on the job's steps instead. " \
           "The job then runs, skips its steps, and passes: [Skip the steps, not the job]" \
           "(https://github.com/setdef/Cutter/blob/trunk/docs/how-to/leave-out-work.md#skip-the-steps-not-the-job). " \
           "When the job still ran, list it in the `needs:` of the `release` job. Then push. Cutter closes this " \
           "issue with the next release from %1$s."

    def self.key(tag) = "release #{tag}"

    def self.branch_key(branch) = "release branch #{branch}"

    def self.unpassed_key(branch) = "release jobs #{branch}"

    def self.unpassed(name, message)
      shown = Issues::Literal.new(name).span
      Issues::Concern.new(
        key: unpassed_key(name), title: "A job keeps Cutter from releasing from #{shown}", happened: [message],
        tried: "Cutter releases a version once every other job of its run has passed, as [What a run does]" \
               "(#{REFERENCE}/release.md#what-a-run-does) says. GitHub skipped a job, or one still ran, so Cutter " \
               "released nothing. The build cop takes Cutter's commit back, and the changes wait for a run in which " \
               "every job passes.",
        todo: format(PASS, shown)
      )
    end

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
        tried: "Cutter tried to release #{shown}, as [What a run does](#{REFERENCE}/release.md#what-a-run-does) " \
               "says, and got as far as the lines under What happened say.#{waiting(tag)}",
        todo: format(tag.first_stable? ? RETRY : FINISH, shown)
      )
    end

    def self.waiting(tag)
      return unless tag.first_stable?

      rest = tag.prefix.empty? ? "nothing else" : "nothing else of that package"
      " While the tag's commit is on #{Issues::Literal.new(tag.branches.trunk).span}, Cutter releases #{rest} from " \
        "there until 1.0.0 is out, or until you delete the tag and revert the commit."
    end

    private_class_method :waiting
  end
end
