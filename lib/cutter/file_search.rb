# frozen_string_literal: true

module Cutter
  class FileSearch
    def initialize(folder, also)
      @folder = folder
      @also = also
    end

    # @dynamic folder, also
    attr_reader :folder, :also
  end
end
