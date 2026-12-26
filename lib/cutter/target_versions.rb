# frozen_string_literal: true

require_relative "exact_versions"

module Cutter
  class TargetVersions
    def initialize(version, also = ExactVersions::NONE)
      @version = version
      @also = also
    end

    # @dynamic version, also
    attr_reader :version, :also
  end
end
