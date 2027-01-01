# frozen_string_literal: true

require "json"
require "rbconfig"
require "stringio"
require "cutter/github/published_files"
require "cutter/step"
require "cutter/winget/check"
require "cutter/winget/enrollment"
require "cutter/winget/preview"
require "cutter/winget/proposals"
require "cutter/github/listed_releases"
require "cutter/winget/releases"
require "cutter/winget/source"
require "cutter/winget/token"
require "cutter/winget_step"
require "support/recording_desk"
require "support/step_environment"
require "support/winget_files"

# What a run of the step that proposes releases did.
WinGetStepRun = Data.define(:status, :out, :summary, :concerns, :cleared)

class WinGetStepRun
  ENROLLMENT = Cutter::WinGet::Enrollment.read({ "winget" => { "package" => "Acme.Invoice", "account" => "acme-bot" } })
  LISTED = ->(tag) { { "tag_name" => tag, "published_at" => "2026-12-26T10:00:00Z" } }
  CHECK = Cutter::WinGet::Check.new([RbConfig.ruby, "-e", "exit"], StringIO.new)

  def self.of(tags, connection, **)
    proposals = proposals(connection, **)
    StepEnvironment.open { |env| Execution.new(env, connection).result(tags, proposals) }
  end

  def self.proposals(connection, enrollment: ENROLLMENT, token: "secret")
    account = Cutter::WinGet::Token.new(connection, !token.empty?)
    Cutter::WinGet::Proposals.new(-> { enrollment }, connection, account, CHECK)
  end

  def told = concerns.fetch(0).body("Run 7")

  def ended = [out, concerns, cleared]

  class Execution
    def initialize(env, connection)
      @env = env
      @connection = connection
      @out = StringIO.new
      @desk = RecordingDesk.new
    end

    def result(tags, proposals)
      step = Cutter::Step.new(@env, @out)
      releases = JSON.generate(tags.transform_values { { tag: it } })
      status = Cutter::WinGetStep.new(releases, step, @desk).run(proposals, source, listed)
      WinGetStepRun.new(status, @out.string, File.read(@env.fetch("GITHUB_STEP_SUMMARY")), @desk.concerns,
                        @desk.cleared)
    end

    private

    def listed = Cutter::WinGet::Releases.new(Cutter::GitHub::ListedReleases.new(@connection, "acme/invoice"))

    def source
      files = Cutter::GitHub::PublishedFiles.new(@connection, "acme/invoice")
      Cutter::WinGet::Source.new(@connection, "acme/invoice", files, WinGetFiles::TAR)
    end
  end
end
