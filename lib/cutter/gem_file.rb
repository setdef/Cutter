# frozen_string_literal: true

require "English"
require_relative "github/error"
require_relative "rubygems/refusal"
require_relative "waiting_file"

module Cutter
  class GemFile
    def self.had(name) = "RubyGems.org has the version of #{name} already, so Cutter published nothing of it"

    def initialize(file, version, step)
      @file = file
      @version = version
      @step = step
    end

    def push(files, registry)
      return "#{name} is named for no gem of #{@version}" unless named?
      return waiting if registry.reached?

      held(files.bytes(@file)) { answered(registry.push(it)) }
    rescue GitHub::Error, RubyGems::Refusal
      $ERROR_INFO.to_s
    end

    private

    def name = @file.name

    def waiting = WaitingFile.new(name)

    def named?
      # `gem build` names a file for the gem's name, its version, and, for a
      # gem of one platform, the platform.
      name.end_with?("-#{@version}.gem") || name.include?("-#{@version}-")
    end

    def held(bytes)
      return yield(bytes) if @file.holds?(bytes)

      "GitHub sent bytes of #{name} whose SHA-256 is not the digest it gives for the file"
    end

    def answered(answer)
      if answer.pushed?
        @step.summarize("Published #{name} to RubyGems.org.")
      elsif answer.taken?
        @step.notice(GemFile.had(name))
      elsif answer.limited?
        return waiting
      else
        return answer.refusal.message
      end
      nil
    end
  end
end
