# frozen_string_literal: true

require "support/fake_ci_attempts"

class SettingsCI < FakeCIAttempts
  # FakeCIAttempts that also holds the text of the settings file, or the
  # error that reading it raises, and records each read of it apart from
  # the requests, since no question of the build cop's own is a read.
  attr_reader :read

  def initialize(settings: nil, **held)
    super(**held)
    @settings = settings
    @read = []
  end

  def file(path, commit)
    read << [path, commit]
    raise @settings if @settings.is_a?(Exception)

    @settings
  end
end
