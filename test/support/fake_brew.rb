# frozen_string_literal: true

class FakeBrew
  # What Homebrew's audit writes before the faults.
  HEAD = "Error: some problems in 1 formula detected.\nacme/tools/invoice\n"

  def initialize(folder, &faults)
    # The folder with the taps, where Homebrew finds a formula by its name.
    # The block gives what is wrong with a formula's text.
    @folder = folder
    @faults = faults
  end

  def run(*words)
    # Homebrew takes a tap's name to trust it, and a formula's to check it.
    name = words.last
    name.count("/") > 1 ? audited(name) : ["", true]
  end

  private

  def audited(name)
    found = @faults.call(File.read(place(*name.split("/"))))
    found.empty? ? ["", true] : ["#{HEAD}#{found.map { "  * line 3, col 2: #{it}\n" }.join}", false]
  end

  def place(owner, tap, name) = Dir[File.join(@folder, owner, "homebrew-#{tap}", "**", "#{name}.rb")].fetch(0)
end
