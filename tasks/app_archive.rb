# frozen_string_literal: true

class AppArchive
  def initialize(platform, extension: "tar.gz", program: "cutter")
    @platform = platform
    @extension = extension
    @program = program
  end

  def runs_on?(computer) = computer.start_with?(@platform)

  def build(source, folder) = ["fledge", "build", source, "--target", @platform, "--out", File.join(folder, @platform)]

  def path(folder) = "#{unpacked(folder)}.#{@extension}"

  def program(folder) = File.join(unpacked(folder), @program)

  private

  def unpacked(folder) = File.join(folder, @platform, "cutter-#{@platform}")
end
