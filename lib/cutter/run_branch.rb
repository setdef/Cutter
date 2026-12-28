# frozen_string_literal: true

module Cutter
  class RunBranch
    def self.from(env) = new(env.fetch("GITHUB_REF_NAME"), env.fetch("CUTTER_DEFAULT_BRANCH"))

    # @dynamic name
    attr_reader :name

    def initialize(name, default_name)
      @name = name
      @default_name = default_name
    end

    def default? = @name == @default_name
  end
end
