# frozen_string_literal: true

class WinGetScripts
  # Stand-ins for WinGet, which keeps the text of the manifests that it checks,
  # and for Windows' tar, whose "archives" are lists of names.
  WINGET = "#!/bin/sh\ncat \"$3\"/*.yaml > \"$(dirname \"$0\")/checked\"\n"
  TAR = "#!/bin/sh\ncat \"$2\"\n"

  def initialize(folder, windows: Gem.win_platform?)
    @folder = folder
    @windows = windows
    { "winget" => WINGET, "zipped" => TAR }.each do |name, text|
      write(name, text)
      # Windows runs no file without an extension.
      write("#{name}.cmd", "@sh \"%~dp0#{name}\" %*\r\n")
    end
  end

  def variables
    { "PATH" => [@folder, ENV.fetch("PATH")].join(File::PATH_SEPARATOR),
      "CUTTER_TAR" => path(@windows ? "zipped.cmd" : "zipped") }
  end

  def checked = File.read(path("checked"))

  private

  def path(name) = File.join(@folder, name)

  def write(name, text) = File.write(path(name), text, perm: 0o755)
end
