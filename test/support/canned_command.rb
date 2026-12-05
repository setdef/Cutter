# frozen_string_literal: true

require "cutter/command_line/guide"
require "cutter/command_line/topic"

class CannedCommand < Cutter::CommandLine::Topic
  def initialize(&answer)
    # A command of cutter's that answers what a test gives it, and records
    # the operands it ran with.
    guide = Cutter::CommandLine::Guide.new("Answer what the test gives", "cutter boom answers what the test gives.\n",
                                           { "cutter boom" => "Answer what the test gives" })
    super("boom [THING...]", guide)
    @answer = answer
    @operands = []
  end

  attr_reader :operands

  def run(operands, _options, _console)
    @operands << operands
    @answer.call
  end
end
