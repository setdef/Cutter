# frozen_string_literal: true

require_relative "new_changes"
require_relative "target_versions"
require_relative "version_lines"
require_relative "written_line"

module Cutter
  class VersionAllowance
    def initialize(github, parent, packages, names)
      @github = github
      @parent = parent
      @tags = names.map { |name| packages.of_tag(name).then { [it, it.tag(name)] } }
      @lines = nil
    end

    def problem = @tags.lazy.filter_map { |_, tag| tag.problem }.first

    def allows?(change, path) = change.rewritten_to?(path, lines.sha(path))

    def kind = "version"

    def said = "it writes #{@tags.map(&:last).join(', ')} into the version files and changes nothing else"

    def limit = "a commit that writes versions changes only the version files' lines that state them, from lower ones"

    private

    def lines = @lines ||= VersionLines.new(@github, @parent, @tags.flat_map { |project, tag| written(project, tag) })

    def written(project, tag)
      # The files a version commit on the parent writes: those declared, or
      # those found at the parent, which state the release before it.
      news = NewChanges.at(@github, project, @parent)
      version = tag.version
      project.files_at(@github, news, TargetVersions.new(version)).files.map { WrittenLine.new(it, version.to_s) }
    end
  end
end
