# frozen_string_literal: true

require "open3"

module GitItself
  def self.first_in(path)
    # A script named git that an earlier folder of PATH holds may set the
    # author and committer itself, which would make a commit's identity the
    # script's and not the one Cutter sets.
    exec_path = Open3.capture2("git", "--exec-path").first.strip
    [exec_path, path].join(File::PATH_SEPARATOR)
  end
end
