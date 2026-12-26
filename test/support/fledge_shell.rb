# frozen_string_literal: true

require "fileutils"

class FledgeShell
  COMMIT = "0123456789abcdef0123456789abcdef01234567"

  def self.touch(path)
    FileUtils.mkdir_p(File.dirname(path))
    FileUtils.touch(path)
    ""
  end

  # @dynamic commands
  attr_reader :commands

  def initialize(shown: "cutter 1.2.0", unbuilt: nil, lint: "")
    @shown = shown
    @unbuilt = unbuilt
    @lint = lint
    @commands = []
  end

  def read(*command)
    @commands << command
    case command
    in ["git", *, "rev-parse", "HEAD"] then "#{COMMIT}\n"
    in ["git", *, /\A--output=/ => output, _] then FledgeShell.touch(output.delete_prefix("--output="))
    in [_, "--version"] then "#{@shown}\n"
    else @lint || raise("cutter lint failed")
    end
  end

  def run_at_once(commands) = commands.each { build(*it.values_at(-3, -1)) }

  private

  def build(platform, out)
    raise "#{platform} failed" if platform == @unbuilt

    FledgeShell.touch(File.join(out, "cutter-#{platform}.#{platform.include?('mingw') ? 'zip' : 'tar.gz'}"))
  end
end
