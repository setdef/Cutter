# frozen_string_literal: true

require_relative "issues/concern"
require_relative "unread_releases"

module Cutter
  module UnpublishedGems
    REFERENCE = "https://github.com/setdef/Cutter/blob/trunk/docs/reference/rubygems.md"
    GUIDE = "https://github.com/setdef/Cutter/blob/trunk/docs/how-to/push-gems.md"
    AGAIN = "Put right what the lines under What happened say. [Push your gem to RubyGems.org](#{GUIDE}) has the " \
            "steps that set a gem up there. Then run the `rubygems` job of the run named below again.".freeze
    SETUP = <<~TEXT.chomp
      When RubyGems.org answered 404 to `POST /api/v1/oidc/trusted_publisher/exchange_token`, or 403 to `POST /api/v1/gems`, nobody has set the workflow up for that gem. In a clone of the repository, run this first:

      ```sh
      cutter connect rubygems
      ```

      `cutter` can't read a private repository's releases, so set such a gem up on the website, as the guide shows.
    TEXT

    LATER = "RubyGems.org counts pushes over 5 minutes, over an hour, and over 25 hours, and this run reached one " \
            "of its limits. For 2 days after the release, the build cop runs the `rubygems` job again. After that, " \
            "or without the build cop, run the `rubygems` job of the run named below again."

    def self.unread = UnreadReleases.new("rubygems", "RubyGems.org", REFERENCE)

    def self.failure(release) = "Cutter can't publish #{release} to RubyGems.org"

    def self.waiting(shortfalls)
      waiting = shortfalls.map(&:waiting).reject(&:empty?)
      return if waiting.empty?

      files = waiting.sum(&:size)
      "RubyGems.org's limit on pushes stopped this run: #{counted(files, 'file')} of " \
        "#{counted(waiting.size, 'release')} #{files == 1 ? 'waits' : 'wait'}. For 2 days after a release, the " \
        "build cop runs the rubygems job again; after that, or without it, run the job again."
    end

    def self.counted(number, noun) = "#{number} #{noun}#{'s' unless number == 1}"
    private_class_method :counted

    def self.todo(shortfall)
      refused = shortfall.refused
      steps = { AGAIN => refused, SETUP => refused, LATER => shortfall.waiting }
      steps.reject { |_step, of| of.empty? }.keys
    end
    private_class_method :todo

    def self.concern(release, shortfall)
      Issues::Concern.new(
        key: release.key, title: "Cutter can't publish `#{release}` to RubyGems.org", happened: shortfall.lines,
        tried: "Cutter tried to publish each gem of the release #{release} on GitHub to RubyGems.org, " \
               "with trusted publishing, as [the RubyGems.org workflow](#{REFERENCE}) says.",
        todo: [*todo(shortfall),
               "RubyGems.org keeps each version it has, so a run again publishes only what it lacks. " \
               "Cutter closes this issue once RubyGems.org has every gem of #{release}."].join("\n\n")
      )
    end
  end
end
