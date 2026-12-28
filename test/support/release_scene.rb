# frozen_string_literal: true

require "stringio"
require "cutter/prepared_note"
require "cutter/release_command"
require "support/step_run"

# What the release job of a run finds: GitHub, a checkout of trunk, and the
# repository's issues.
ReleaseScene = Struct.new(:github, :trunk, :tracker)

class ReleaseScene
  def run(variables, note)
    # `note` is what the prepare job left, or nil for nothing.
    StepRun.of(variables) do |env|
      Cutter::PreparedNote.new(note).write(env.fetch("CUTTER_PREPARED")) if note
      Cutter::ReleaseCommand.new(env, StringIO.new, StringIO.new, tracker).run(github, checkouts.method(:fetch))
    end
  end

  def checkouts = { "trunk" => trunk }
end
