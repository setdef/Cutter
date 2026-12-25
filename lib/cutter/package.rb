# frozen_string_literal: true

require_relative "package_tag"
require_relative "project"
require_relative "tag_form"
require_relative "tag_prefix"
require_relative "undeclared_files"
require_relative "version"

module Cutter
  class Package < Project
    def initialize(prefix, changelog, version_files = UndeclaredFiles.new, form = TagForm.new)
      super(changelog, version_files, form)
      @prefix = prefix
    end

    # @dynamic prefix
    attr_reader :prefix

    def claims?(name) = name.start_with?(@prefix)

    def releases_from?(branch) = claims?(branch) && Version::RELEASE_BRANCH.match?(branch.delete_prefix(@prefix))

    def tag(name) = PackageTag.new(name, @prefix, form)

    def name = TagPrefix.new(@prefix).title

    def version_files_steps(index) = ["packages", index, "version-files"]

    def variables = super.merge("CUTTER_TAG_PREFIX" => @prefix)

    private

    def folder
      # A package's files are found under its changelog's folder alone, so
      # that no package takes another's.
      parent = File.dirname(changelog)
      parent == "." ? "" : parent
    end
  end
end
