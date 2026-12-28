# frozen_string_literal: true

require "fileutils"
require "json"

module Cutter
  class PreparedNote
    def self.read(path)
      # The prepare job leaves none in a run with nothing to release.
      new(File.file?(path) ? JSON.parse(File.read(path), symbolize_names: true) : {})
    end

    def initialize(values)
      @values = values
    end

    def write(path)
      FileUtils.mkdir_p(File.dirname(path))
      File.write(path, JSON.generate(@values))
      path
    end

    def commit = @values[:commit].to_s

    def tags = @values[:tags].to_a

    def red? = @values.key?(:red)
  end
end
