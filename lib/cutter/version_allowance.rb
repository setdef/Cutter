# frozen_string_literal: true

require_relative "new_changes"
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

    def first = @tags.fetch(0)

    def problem = @tags.lazy.filter_map { |_, tag| tag.problem }.first

    def for(_change) = self

    def allows?(change, path) = change.rewritten_to?(path, lines.sha(path))

    def strayed(change)
      path = change.beyond(self)
      return "it changes #{path}, where #{limit}" if path

      missed = lines.paths.find { !allows?(change, it) }
      "it leaves #{missed} at a lower version" if missed
    end

    def kind = "version"

    def said = "it writes #{@tags.map(&:last).join(', ')} into the version files and changes nothing else"

    def limit = "a commit that writes versions changes only the version files' lines that state them, from lower ones"

    private

    def lines = @lines ||= VersionLines.new(@github, @parent, @tags.flat_map { |project, tag| written(project, tag) })

    def written(project, tag)
      # The files a version commit on the parent writes: those declared, or
      # those found at the parent, which state the release before it.
      news = NewChanges.at(@github, project, @parent)
      project.files_at(@github, news, tag).files.map { WrittenLine.new(it, tag.version.to_s) }
    end
  end
end
