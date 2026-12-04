# frozen_string_literal: true

module SymbolicLinks
  def self.make(root, links)
    # Each link is a name and the path it points at, both from `root`.
    links.each { |name, target| File.symlink(File.join(root, target), File.join(root, name)) }
  end
end
