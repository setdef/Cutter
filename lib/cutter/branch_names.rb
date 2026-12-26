# frozen_string_literal: true

module Cutter
  class BranchNames
    # The keys of the settings file that give the names.
    KEYS = %w[trunk stable].freeze

    def self.read(values) = new(**values.slice(*KEYS).transform_keys(&:to_sym))

    def initialize(trunk: "trunk", stable: "stable")
      @trunk = trunk
      @stable = stable
    end

    # @dynamic trunk, stable
    attr_reader :trunk, :stable

    def to_h = { "trunk" => @trunk, "stable" => @stable }
  end
end
