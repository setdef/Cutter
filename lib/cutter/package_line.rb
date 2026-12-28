# frozen_string_literal: true

require_relative "package"
require_relative "project_files"
require_relative "tag_form"

module Cutter
  class PackageLine
    def initialize(prefix, changelog, version_files = ProjectFiles.new, form = TagForm.new)
      @prefix = prefix
      @changelog = changelog
      @version_files = version_files
      @form = form
    end

    # @dynamic prefix
    attr_reader :prefix

    def package = Package.new(@prefix, @changelog, @version_files, @form)
  end
end
