# frozen_string_literal: true

require "open3"

class Shell
  def read(*command)
    output, status = Open3.capture2(*command)
    status.success? ? output : raise("#{command.join(' ')} failed\n#{output}")
  end

  def run_at_once(commands)
    started = commands.to_h { |command| [spawn(*command), command.join(" ")] }
    # Every command ends before any failure is raised, so that none still
    # writes into a folder that its caller deletes.
    failed = started.reject { |pid, _| Process.wait2(pid).last.success? }.values
    raise "#{failed.join(', and ')} failed" unless failed.empty?
  end
end
