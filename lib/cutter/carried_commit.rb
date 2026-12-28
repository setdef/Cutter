# frozen_string_literal: true

require_relative "carried_changelog"
require_relative "had_already"
require_relative "pick_message"

module Cutter
  class CarriedCommit
    def initialize(git, checkout, changelog)
      @git = git
      @checkout = checkout
      @changelog = changelog
    end

    def problem(fix)
      # The line's changelog, with the fix's entries in it, takes the place
      # of trunk's, which the line doesn't share.
      return "#{@changelog} is not a file on #{branch}" unless @git.try(["checkout", "HEAD", "--", @changelog])[1]
      return HadAlready.new(branch) if @git.try(%w[diff --cached --quiet])[1]

      carry_into(@checkout.read(@changelog).to_s, fix)
    end

    private

    def branch = @checkout.branch

    def carry_into(text, fix)
      return "#{@changelog} on #{branch} is not UTF-8" unless text.valid_encoding?

      carried = CarriedChangelog.new(text, fix.changes)
      carried.problem&.then { "#{@changelog} on #{branch} #{it}" } || commit(fix, carried)
    end

    def commit(fix, carried)
      @checkout.write(@changelog, carried.to_s)
      @git.run(["add", "--", @changelog])
      PickMessage.new(@git, @checkout.folder).commit(fix)
    end
  end
end
