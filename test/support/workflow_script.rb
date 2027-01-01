# frozen_string_literal: true

require "open3"

class WorkflowScript
  def initialize(step)
    @script = step.fetch("run")
  end

  def run(variables)
    # On standard input, which Windows passes to bash as it is.
    output, status = Open3.capture2e(variables, "bash", "-e", stdin_data: @script)
    [output.delete("\r"), status.exitstatus]
  end
end
