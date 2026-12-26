# frozen_string_literal: true

require "cutter/file_settings"
require "cutter/tag"
require "support/found_files_test_case"

class PathsEntryTestCase < FoundFilesTestCase
  # A project of its own gem and of pages that show its version.
  GEM = { "path" => "lib/invoice/version.rb", "kind" => "version.rb" }.freeze
  DOCS = { "paths" => "docs/**/*.md", "before" => 'tag: "v', "after" => '"' }.freeze
  NOTES = DOCS.merge("paths" => "notes/*.md").freeze
  NEXT = Cutter::TargetVersions.new(Cutter::Version.parse("0.4.0"))

  private

  def stated(*entries, before: RELEASED, tag: NEXT)
    settings = Cutter::FileSettings.new("version-files" => entries)
    settings.packages.to_a.fetch(0).files_at(github, before, tag)
  end

  def behind(*entries, tag: NEXT) = stated(*entries, tag:).other_than(tag.version).map(&:to_s)

  def pages(folder, count)
    text = page("0.3.2")
    (1..count).to_h { ["#{folder}/#{it}.md", text] }
  end

  def page(*versions) = versions.map { %(gem "invoice", tag: "v#{it}"\n) }.join
end
