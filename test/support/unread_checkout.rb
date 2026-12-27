# frozen_string_literal: true

require "support/artifact_folder"

# A checkout that lists a file and reads none, as Cutter's does a symbolic
# link. git makes a plain file of a link where a Windows account may make none,
# so a test with a link reaches this on some computers alone.
UnreadCheckout = Data.define(:folder) do
  def self.open(name)
    ArtifactFolder.open({ name => "" }) { yield new(it) }
  end

  def read(_path) = nil
end
