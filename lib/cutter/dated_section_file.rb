# frozen_string_literal: true

module Cutter
  class DatedSectionFile
    def initialize(changelog, version)
      @changelog = changelog
      @version = version
    end

    def at(commit) = DatedSectionFile.new(@changelog.at(commit), @version)

    def changes = @changelog.dated(@version)
  end
end
