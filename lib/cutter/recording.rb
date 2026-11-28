# frozen_string_literal: true

require_relative "push_answer"
require_relative "record_again"
require_relative "recorded_changelog"

module Cutter
  class Recording
    TRIES = 3
    WORKFLOWS = ".github/workflows/"

    def initialize(checkout:, path:, record:, command:)
      @checkout = checkout
      @path = path
      @record = record
      @command = command
    end

    def problem
      TRIES.times do
        found = attempt
        return found unless found.is_a?(Symbol)
      end
      RecordAgain.to("trunk moved under every try to record #{@record.tag}")
    end

    private

    def attempt
      # Each try starts from trunk as it stands then, so a try after a lost
      # race writes the changelog and runs the command again on the new tip.
      @checkout.fetch
      write_changelog || @command.problem(@checkout.folder) || commit_and_push
    end

    def write_changelog
      text = @checkout.read(@path)
      text ? write_text(text) : "#{changelog} is not a file"
    end

    def write_text(text)
      # Writing the changelog back would turn each byte that isn't UTF-8 into
      # another, so the record leaves the file alone.
      return "#{changelog} is not UTF-8; save it as UTF-8" unless text.valid_encoding?

      write_record(RecordedChangelog.new(text, @record))
    end

    def write_record(recorded)
      problem = recorded.problem
      return "#{changelog} #{problem}" if problem

      @checkout.write(@path, recorded.to_s)
      nil
    end

    def commit_and_push
      workflow = @checkout.stage.find { it.start_with?(WORKFLOWS) }
      return "the record-command changed #{workflow}, which the run's token can't push" if workflow

      @checkout.commit("chore: record #{@record.tag} in the changelog")
      @checkout.push.problem
    end

    def changelog = "#{@path} at #{@checkout.tip[0, 7]} on trunk"
  end
end
