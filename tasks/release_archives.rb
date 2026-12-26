# frozen_string_literal: true

require "fileutils"
require "tmpdir"
require_relative "app_archive"

class ReleaseArchives
  APPS = [AppArchive.new("x86_64-linux"), AppArchive.new("aarch64-linux"), AppArchive.new("arm64-darwin"),
          AppArchive.new("x64-mingw-ucrt", extension: "zip", program: "cutter.exe")].freeze

  def initialize(build, shell, folder)
    @build = build
    @shell = shell
    @folder = folder
  end

  def write(computer)
    app = APPS.find { it.runs_on?(computer) } or raise "no archive of cutter is for #{computer}, so none can be tried"

    Dir.mktmpdir { |work| keep(tried(app, work)) }
  end

  private

  def tried(app, work)
    build_apps(@build.copy(work), work)
    @build.try(app.program(work))
    [@build.archive(work), *APPS.map { it.path(work) }]
  end

  def build_apps(copy, work) = @shell.run_at_once(APPS.map { it.build(copy, work) })

  def keep(files)
    # Kept together, once the app has passed, so that a folder never holds some
    # of the archives alone.
    FileUtils.mkdir_p(@folder)
    FileUtils.mv(files, @folder)
  end
end
