# frozen_string_literal: true

require "tasks/ruby_critic_report"

class RecordedCriticRun < RubyCriticReport
  attr_reader :command, :listed

  def initialize(paths)
    super
    @command = []
    @listed = []
  end

  def command_length = command.sum(&:length)

  private

  def system(*arguments, **options)
    @command = arguments
    @listed = File.read(options.fetch(:in, File::NULL)).split("\0")
    File.write(File.join(directory, "report.json"), '{"analysed_modules":[]}')
  end

  def directory = command.fetch(command.index("--path") + 1)
end
